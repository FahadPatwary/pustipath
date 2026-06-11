'use server'

import { revalidatePath } from 'next/cache'
import { adminDb } from '@/lib/firebase/admin'
import { getCurrentUser } from '@/lib/auth/middleware'

export async function markNotificationRead(notificationId: string) {
  const user = await getCurrentUser()
  if (!user) return { error: 'Unauthorized' }

  try {
    await adminDb().collection('notifications').doc(notificationId).update({
      is_read: true,
      read_at: new Date().toISOString(),
    })
    revalidatePath('/dashboard/notifications')
    return { success: true }
  } catch {
    return { error: 'Failed to mark as read' }
  }
}

export async function markAllRead() {
  const user = await getCurrentUser()
  if (!user) return { error: 'Unauthorized' }

  try {
    const snap = await adminDb()
      .collection('notifications')
      .where('user_id', '==', user.id)
      .where('is_read', '==', false)
      .get()

    if (snap.empty) return { success: true }

    const batch = adminDb().batch()
    snap.docs.forEach(doc => {
      batch.update(doc.ref, { is_read: true, read_at: new Date().toISOString() })
    })
    await batch.commit()
    revalidatePath('/dashboard/notifications')
    return { success: true }
  } catch {
    return { error: 'Failed to mark all as read' }
  }
}

export async function deleteNotification(notificationId: string) {
  const user = await getCurrentUser()
  if (!user) return { error: 'Unauthorized' }

  try {
    await adminDb().collection('notifications').doc(notificationId).delete()
    revalidatePath('/dashboard/notifications')
    return { success: true }
  } catch {
    return { error: 'Failed to delete notification' }
  }
}
