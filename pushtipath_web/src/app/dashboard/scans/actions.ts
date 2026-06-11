'use server'

import { revalidatePath } from 'next/cache'
import { adminDb } from '@/lib/firebase/admin'
import { getCurrentUser } from '@/lib/auth/middleware'
import { hasPermission } from '@/lib/auth/permissions'

export async function applyCHWOverride(
  childId: string,
  scanId: string,
  overrideStatus: 'green' | 'yellow' | 'red',
  reason: string
) {
  try {
    const currentUser = await getCurrentUser()
    if (!currentUser) return { error: 'Unauthorized' }
    if (!hasPermission(currentUser.role, 'scans:update')) {
      return { error: 'You do not have permission to override scan results' }
    }
    if (!reason.trim()) return { error: 'A reason is required for overriding a scan result' }

    const db = adminDb()

    await db
      .collection('children').doc(childId)
      .collection('scans').doc(scanId)
      .update({
        chw_override: true,
        chw_override_status: overrideStatus,
        chw_override_reason: reason.trim(),
        chw_override_by: currentUser.id,
        chw_override_at: new Date().toISOString(),
      })

    // Also update the child's current_risk_status
    await db.collection('children').doc(childId).update({
      current_risk_status: overrideStatus,
      last_assessment_date: new Date().toISOString(),
      updated_at: new Date().toISOString(),
    })

    await db.collection('activity_logs').add({
      user_id: currentUser.id,
      action: 'CHW_OVERRIDE',
      entity_type: 'scans',
      entity_id: scanId,
      new_values: { overrideStatus, reason, childId },
      created_at: new Date().toISOString(),
    })

    revalidatePath('/dashboard/scans')
    revalidatePath('/dashboard/children')
    return { success: true }
  } catch (error) {
    console.error('applyCHWOverride error:', error)
    return { error: 'Failed to apply override' }
  }
}
