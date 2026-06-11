'use server'

import { revalidatePath } from 'next/cache'
import { adminAuth, adminDb } from '@/lib/firebase/admin'
import { getCurrentUser } from '@/lib/auth/middleware'
import { canCreateRole, hasPermission } from '@/lib/auth/permissions'
import type { UserRole } from '@/lib/auth/permissions'

export async function createUser(formData: FormData) {
  try {
    const currentUser = await getCurrentUser()
    if (!currentUser) return { error: 'Unauthorized' }
    if (!hasPermission(currentUser.role, 'users:create')) {
      return { error: 'You do not have permission to create users' }
    }

    const email = formData.get('email') as string
    const password = formData.get('password') as string
    const full_name = formData.get('full_name') as string
    const phone_number = formData.get('phone_number') as string
    const role = formData.get('role') as UserRole
    const division = formData.get('division') as string
    const district = formData.get('district') as string
    const upazila = formData.get('upazila') as string
    const village = formData.get('village') as string
    const organization = formData.get('organization') as string

    if (!canCreateRole(currentUser.role, role)) {
      return { error: `You cannot create users with role: ${role}` }
    }

    let uid: string
    try {
      const record = await adminAuth().createUser({
        email,
        password,
        emailVerified: true,
        displayName: full_name,
      })
      uid = record.uid
    } catch (err: unknown) {
      return { error: (err as Error).message || 'Failed to create auth user' }
    }

    try {
      // Set custom claims so Firestore rules can use request.auth.token.role
      // without an extra Firestore read per rule evaluation.
      await adminAuth().setCustomUserClaims(uid, { role })

      await adminDb().collection('users').doc(uid).set({
        email,
        fullName: full_name,
        phoneNumber: phone_number || null,
        role,
        divisionId: division || null,
        districtId: district || null,
        upazila: upazila || null,
        village: village || null,
        organization: organization || null,
        isActive: true,
        status: 'active',
        // CHWs created directly by an admin are implicitly trusted, so they
        // skip the registration-approval queue (which only gates self-signups
        // from the mobile app). Other roles don't use verification_status.
        ...(role === 'chw'
          ? {
              verification_status: 'verified',
              verified_by: currentUser.id,
              verified_at: new Date().toISOString(),
            }
          : {}),
        createdBy: currentUser.id,
        created_at: new Date().toISOString(),
      })
    } catch (err) {
      await adminAuth().deleteUser(uid)
      return { error: (err as Error).message || 'Failed to save user profile' }
    }

    await adminDb().collection('activity_logs').add({
      user_id: currentUser.id,
      action: 'CREATE',
      entity_type: 'users',
      entity_id: uid,
      new_values: { email, full_name, role },
      created_at: new Date().toISOString(),
    })

    revalidatePath('/dashboard/users')
    return { success: true }
  } catch (error) {
    console.error('Error creating user:', error)
    return { error: 'An unexpected error occurred' }
  }
}

export async function updateUser(formData: FormData) {
  try {
    const currentUser = await getCurrentUser()
    if (!currentUser) return { error: 'Unauthorized' }
    if (!hasPermission(currentUser.role, 'users:update')) {
      return { error: 'You do not have permission to update users' }
    }

    const user_id = formData.get('user_id') as string
    const full_name = formData.get('full_name') as string
    const email = formData.get('email') as string
    const phone_number = formData.get('phone_number') as string
    const is_active = formData.get('is_active') === 'true'
    const role = formData.get('role') as UserRole | null
    const division = formData.get('division') as string
    const district = formData.get('district') as string
    const upazila = formData.get('upazila') as string
    const village = formData.get('village') as string
    const organization = formData.get('organization') as string

    const db = adminDb()
    const oldSnap = await db.collection('users').doc(user_id).get()

    const updates: Record<string, unknown> = {
      fullName: full_name,
      email: email || null,
      phoneNumber: phone_number || null,
      isActive: is_active,
      divisionId: division || null,
      districtId: district || null,
      upazila: upazila || null,
      village: village || null,
      organization: organization || null,
      updated_at: new Date().toISOString(),
    }

    if (role && currentUser.role === 'super_admin') {
      updates.role = role
      // Keep custom claims in sync with role changes
      await adminAuth().setCustomUserClaims(user_id, { role }).catch(() => {})
    }

    await db.collection('users').doc(user_id).update(updates)

    await db.collection('activity_logs').add({
      user_id: currentUser.id,
      action: 'UPDATE',
      entity_type: 'users',
      entity_id: user_id,
      old_values: oldSnap.data() ?? null,
      new_values: updates,
      created_at: new Date().toISOString(),
    })

    revalidatePath('/dashboard/users')
    return { success: true }
  } catch (error) {
    console.error('Error updating user:', error)
    return { error: 'An unexpected error occurred' }
  }
}

export async function resetUserPassword(userId: string, newPassword: string) {
  try {
    const currentUser = await getCurrentUser()
    if (!currentUser) return { error: 'Unauthorized' }
    if (!hasPermission(currentUser.role, 'users:update')) {
      return { error: 'You do not have permission to reset passwords' }
    }
    if (newPassword.length < 6) return { error: 'Password must be at least 6 characters' }

    await adminAuth().updateUser(userId, { password: newPassword })

    await adminDb().collection('activity_logs').add({
      user_id: currentUser.id,
      action: 'RESET_PASSWORD',
      entity_type: 'users',
      entity_id: userId,
      created_at: new Date().toISOString(),
    })

    return { success: true }
  } catch (error) {
    console.error('Error resetting password:', error)
    return { error: 'Failed to reset password' }
  }
}

export async function bulkDeleteUsers(userIds: string[]) {
  try {
    const currentUser = await getCurrentUser()
    if (!currentUser) return { error: 'Unauthorized' }
    if (!hasPermission(currentUser.role, 'users:delete')) {
      return { error: 'Permission denied' }
    }
    const ids = userIds.filter(id => id !== currentUser.id)
    const db = adminDb()
    await Promise.all(ids.map(async id => {
      await adminAuth().deleteUser(id).catch(() => {})
      await db.collection('users').doc(id).delete()
    }))
    revalidatePath('/dashboard/users')
    return { success: true, count: ids.length }
  } catch (error) {
    console.error('bulkDeleteUsers error:', error)
    return { error: 'An unexpected error occurred' }
  }
}

export async function bulkDeleteChildren(childIds: string[]) {
  try {
    const currentUser = await getCurrentUser()
    if (!currentUser) return { error: 'Unauthorized' }
    if (!hasPermission(currentUser.role, 'children:delete')) {
      return { error: 'Permission denied' }
    }
    const db = adminDb()
    const batch = db.batch()
    for (const id of childIds) {
      batch.update(db.collection('children').doc(id), {
        is_active: false,
        updated_at: new Date().toISOString(),
      })
    }
    await batch.commit()
    revalidatePath('/dashboard/children')
    return { success: true, count: childIds.length }
  } catch (error) {
    console.error('bulkDeleteChildren error:', error)
    return { error: 'An unexpected error occurred' }
  }
}

export async function deleteUser(userId: string) {
  try {
    const currentUser = await getCurrentUser()
    if (!currentUser) return { error: 'Unauthorized' }
    if (!hasPermission(currentUser.role, 'users:delete')) {
      return { error: 'You do not have permission to delete users' }
    }
    if (userId === currentUser.id) {
      return { error: 'You cannot delete your own account' }
    }

    const db = adminDb()
    const oldSnap = await db.collection('users').doc(userId).get()

    await adminAuth().deleteUser(userId)
    await db.collection('users').doc(userId).delete()

    await db.collection('activity_logs').add({
      user_id: currentUser.id,
      action: 'DELETE',
      entity_type: 'users',
      entity_id: userId,
      old_values: oldSnap.data() ?? null,
      created_at: new Date().toISOString(),
    })

    revalidatePath('/dashboard/users')
    return { success: true }
  } catch (error) {
    console.error('Error deleting user:', error)
    return { error: 'An unexpected error occurred' }
  }
}
