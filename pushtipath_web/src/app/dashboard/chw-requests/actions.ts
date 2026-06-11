'use server'

import { revalidatePath } from 'next/cache'
import { adminDb, adminMessaging } from '@/lib/firebase/admin'
import { getCurrentUser } from '@/lib/auth/middleware'
import { canAccessFeature } from '@/lib/auth/permissions'

/**
 * Writes the in-app notification in the exact shape the Flutter
 * `NotificationModel.fromJson` expects (title_bn/title_en/body_bn/body_en,
 * snake_case, ISO string created_at) and best-effort sends an FCM push.
 */
async function notifyChw(
  chwId: string,
  type: 'info' | 'alert',
  titleBn: string,
  bodyBn: string,
) {
  const db = adminDb()

  await db.collection('notifications').add({
    user_id: chwId,
    type,
    title_bn: titleBn,
    title_en: titleBn,
    body_bn: bodyBn,
    body_en: bodyBn,
    is_read: false,
    is_delivered: false,
    created_at: new Date().toISOString(),
  })

  // Best-effort push — never let a missing/expired token fail the approval.
  try {
    const userDoc = await db.collection('users').doc(chwId).get()
    const token = userDoc.data()?.fcm_token as string | undefined
    if (token) {
      await adminMessaging().send({
        token,
        notification: { title: titleBn, body: bodyBn },
        android: {
          priority: 'high',
          notification: { channelId: 'pushtipath_reminders', sound: 'default' },
        },
      })
    }
  } catch (err) {
    console.error('[chw-requests] FCM push failed (non-fatal):', err)
  }
}

export async function approveCHW(chwId: string) {
  try {
    const currentUser = await getCurrentUser()
    if (!currentUser) return { error: 'Unauthorized' }
    if (!canAccessFeature(currentUser.role, 'chw_approvals')) {
      return { error: 'You do not have permission to approve CHWs' }
    }
    if (!chwId) return { error: 'CHW id is required' }

    const db = adminDb()
    const ref = db.collection('users').doc(chwId)
    const snap = await ref.get()
    if (!snap.exists) return { error: 'CHW not found' }
    if (snap.data()?.role !== 'chw') return { error: 'User is not a CHW' }

    await ref.update({
      verification_status: 'verified',
      verified_by: currentUser.id,
      verified_at: new Date().toISOString(),
      // Ensure both casings are truthy so the account is fully active and
      // shows up regardless of which field a reader checks.
      isActive: true,
      is_active: true,
      rejection_reason: null,
      updated_at: new Date().toISOString(),
    })

    await notifyChw(
      chwId,
      'info',
      '✅ আপনার অ্যাকাউন্ট যাচাই হয়েছে!',
      'অভিনন্দন! আপনি এখন PustiPath স্বাস্থ্যকর্মী হিসেবে কাজ শুরু করতে পারবেন।',
    )

    await db.collection('activity_logs').add({
      user_id: currentUser.id,
      action: 'APPROVE',
      entity_type: 'chw_verification',
      entity_id: chwId,
      new_values: { verification_status: 'verified' },
      created_at: new Date().toISOString(),
    })

    revalidatePath('/dashboard/chw-requests')
    revalidatePath('/dashboard/users')
    return { success: true }
  } catch (error) {
    console.error('Error approving CHW:', error)
    return { error: 'An unexpected error occurred' }
  }
}

export async function rejectCHW(chwId: string, reason: string) {
  try {
    const currentUser = await getCurrentUser()
    if (!currentUser) return { error: 'Unauthorized' }
    if (!canAccessFeature(currentUser.role, 'chw_approvals')) {
      return { error: 'You do not have permission to reject CHWs' }
    }
    if (!chwId) return { error: 'CHW id is required' }

    const db = adminDb()
    const ref = db.collection('users').doc(chwId)
    const snap = await ref.get()
    if (!snap.exists) return { error: 'CHW not found' }
    if (snap.data()?.role !== 'chw') return { error: 'User is not a CHW' }

    const trimmedReason = (reason ?? '').trim()

    await ref.update({
      verification_status: 'rejected',
      verified_by: currentUser.id,
      verified_at: new Date().toISOString(),
      rejection_reason: trimmedReason || null,
      // A rejected CHW cannot operate, so deactivate the account.
      isActive: false,
      is_active: false,
      updated_at: new Date().toISOString(),
    })

    await notifyChw(
      chwId,
      'alert',
      '❌ অ্যাকাউন্ট যাচাই প্রত্যাখ্যাত',
      trimmedReason
        ? `দুঃখিত, আপনার অ্যাকাউন্ট যাচাই হয়নি। কারণ: ${trimmedReason}`
        : 'দুঃখিত, আপনার অ্যাকাউন্ট যাচাই হয়নি। বিস্তারিত জানতে যোগাযোগ করুন।',
    )

    await db.collection('activity_logs').add({
      user_id: currentUser.id,
      action: 'REJECT',
      entity_type: 'chw_verification',
      entity_id: chwId,
      new_values: { verification_status: 'rejected', reason: trimmedReason || null },
      created_at: new Date().toISOString(),
    })

    revalidatePath('/dashboard/chw-requests')
    revalidatePath('/dashboard/users')
    return { success: true }
  } catch (error) {
    console.error('Error rejecting CHW:', error)
    return { error: 'An unexpected error occurred' }
  }
}
