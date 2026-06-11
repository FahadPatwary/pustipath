'use server'

import { revalidatePath } from 'next/cache'
import { adminDb } from '@/lib/firebase/admin'
import { getCurrentUser } from '@/lib/auth/middleware'
import { hasPermission } from '@/lib/auth/permissions'

export async function createArea(formData: FormData) {
  try {
    const currentUser = await getCurrentUser()
    if (!currentUser) return { error: 'Unauthorized' }
    if (!hasPermission(currentUser.role, 'areas:create')) {
      return { error: 'You do not have permission to create areas' }
    }

    const name = formData.get('name') as string
    const description = formData.get('description') as string
    const population = formData.get('population') as string
    const locationsJson = formData.get('locations') as string

    if (!name) return { error: 'Area name is required' }
    if (!locationsJson) return { error: 'At least one location is required' }

    const locations = JSON.parse(locationsJson)
    if (!Array.isArray(locations) || locations.length === 0) {
      return { error: 'At least one location is required' }
    }

    const db = adminDb()
    const ref = await db.collection('areas').add({
      name,
      description: description || null,
      population: population ? parseInt(population) : null,
      locations,
      is_active: true,
      created_by: currentUser.id,
      created_at: new Date().toISOString(),
    })

    await db.collection('activity_logs').add({
      user_id: currentUser.id,
      action: 'CREATE',
      entity_type: 'areas',
      entity_id: ref.id,
      new_values: { name, locations: locations.length },
      created_at: new Date().toISOString(),
    })

    revalidatePath('/dashboard/areas')
    return { success: true, areaId: ref.id }
  } catch (error) {
    console.error('Error creating area:', error)
    return { error: 'An unexpected error occurred' }
  }
}

export async function updateArea(formData: FormData) {
  try {
    const currentUser = await getCurrentUser()
    if (!currentUser) return { error: 'Unauthorized' }
    if (!hasPermission(currentUser.role, 'areas:update')) {
      return { error: 'You do not have permission to update areas' }
    }

    const area_id = formData.get('area_id') as string
    const name = formData.get('name') as string
    const description = formData.get('description') as string
    const population = formData.get('population') as string
    const locationsJson = formData.get('locations') as string
    const is_active = formData.get('is_active') === 'true'

    if (!area_id) return { error: 'Area ID is required' }

    const db = adminDb()
    const oldSnap = await db.collection('areas').doc(area_id).get()

    const updates: Record<string, unknown> = {
      name,
      description: description || null,
      population: population ? parseInt(population) : null,
      is_active,
      updated_at: new Date().toISOString(),
    }

    if (locationsJson) {
      updates.locations = JSON.parse(locationsJson)
    }

    await db.collection('areas').doc(area_id).update(updates)

    await db.collection('activity_logs').add({
      user_id: currentUser.id,
      action: 'UPDATE',
      entity_type: 'areas',
      entity_id: area_id,
      old_values: oldSnap.data() ?? null,
      new_values: updates,
      created_at: new Date().toISOString(),
    })

    revalidatePath('/dashboard/areas')
    return { success: true }
  } catch (error) {
    console.error('Error updating area:', error)
    return { error: 'An unexpected error occurred' }
  }
}

export async function assignCHWsToArea(areaId: string, chwIds: string[]) {
  try {
    const currentUser = await getCurrentUser()
    if (!currentUser) return { error: 'Unauthorized' }
    if (!hasPermission(currentUser.role, 'areas:assign_chw')) {
      return { error: 'You do not have permission to assign CHWs' }
    }

    const db = adminDb()

    const existingSnap = await db
      .collection('chw_area_assignments')
      .where('area_id', '==', areaId)
      .get()

    const existingMap = new Map(
      existingSnap.docs.map(d => [d.data().chw_id as string, d.id])
    )
    const existingCHWIds = [...existingMap.keys()]

    const toDeactivate = existingCHWIds.filter(id => !chwIds.includes(id))
    const toActivate = chwIds.filter(id => existingCHWIds.includes(id))
    const toInsert = chwIds.filter(id => !existingCHWIds.includes(id))

    const batch = db.batch()

    for (const chwId of toDeactivate) {
      const docId = existingMap.get(chwId)!
      batch.update(db.collection('chw_area_assignments').doc(docId), { is_active: false })
    }

    for (const chwId of toActivate) {
      const docId = existingMap.get(chwId)!
      batch.update(db.collection('chw_area_assignments').doc(docId), {
        is_active: true,
        assigned_at: new Date().toISOString(),
        assigned_by: currentUser.id,
      })
    }

    for (const chwId of toInsert) {
      const ref = db.collection('chw_area_assignments').doc()
      batch.set(ref, {
        chw_id: chwId,
        area_id: areaId,
        assigned_by: currentUser.id,
        assigned_at: new Date().toISOString(),
        is_active: true,
      })
    }

    await batch.commit()

    // Auto-create chw_assignments for mothers matching this area's locations.
    // We match by district+upazila — covers users who registered before area_id
    // was backfilled, as well as users who already have area_id stored.
    if (chwIds.length > 0) {
      const areaDoc = await db.collection('areas').doc(areaId).get()
      const locations = (areaDoc.data()?.locations ?? []) as {
        division?: string; district?: string; upazila?: string
      }[]

      // Collect unique districts from this area's locations
      const districts = [...new Set(
        locations.map(l => (l.district ?? '').toLowerCase().trim()).filter(Boolean)
      )]

      const chwId = chwIds[0]
      const matchedMotherIds = new Set<string>()

      for (const district of districts) {
        // Firestore can't do case-insensitive search, so query exact stored value.
        // We'll check both camelCase district field (from web) and snake_case (from Flutter).
        const snaps = await Promise.all([
          db.collection('users').where('role', '==', 'mother').where('district', '==', district).get(),
          db.collection('users').where('role', '==', 'mother').where('district', '==',
            district.charAt(0).toUpperCase() + district.slice(1)).get(),
          // Also match by stored area_id
          db.collection('users').where('role', '==', 'mother').where('area_id', '==', areaId).get(),
        ])

        const upazilas = locations
          .filter(l => (l.district ?? '').toLowerCase().trim() === district)
          .map(l => (l.upazila ?? '').toLowerCase().trim())
          .filter(Boolean)

        for (const snap of snaps) {
          for (const doc of snap.docs) {
            const data = doc.data()
            const userUpazila = ((data.upazila ?? '') as string).toLowerCase().trim()
            const isActiveUser = data.isActive !== false

            // Match if upazila also matches (or no upazila constraint in area)
            const upazilaMatch = upazilas.length === 0 ||
              upazilas.some(u => u === userUpazila)

            if (isActiveUser && upazilaMatch) {
              matchedMotherIds.add(doc.id)
              // Backfill area_id if missing
              if (!data.area_id) {
                doc.ref.update({ area_id: areaId }).catch(() => {})
              }
            }
          }
        }
      }

      if (matchedMotherIds.size > 0) {
        const assignBatch = db.batch()
        for (const motherId of matchedMotherIds) {
          const existingSnap = await db
            .collection('chw_assignments')
            .where('mother_id', '==', motherId)
            .where('chw_id', '==', chwId)
            .limit(1)
            .get()
          if (existingSnap.empty) {
            const ref = db.collection('chw_assignments').doc()
            assignBatch.set(ref, {
              mother_id: motherId,
              chw_id: chwId,
              area_id: areaId,
              is_active: true,
              assignment_date: new Date().toISOString(),
              created_at: new Date().toISOString(),
            })
          } else {
            assignBatch.update(existingSnap.docs[0].ref, { is_active: true })
          }
        }
        await assignBatch.commit()
      }
    }

    await db.collection('activity_logs').add({
      user_id: currentUser.id,
      action: 'UPDATE',
      entity_type: 'chw_area_assignments',
      entity_id: areaId,
      new_values: { area_id: areaId, chw_count: chwIds.length },
      created_at: new Date().toISOString(),
    })

    revalidatePath('/dashboard/areas')
    return { success: true }
  } catch (error) {
    console.error('Error assigning CHWs:', error)
    return { error: 'An unexpected error occurred' }
  }
}

export async function deleteArea(areaId: string) {
  try {
    const currentUser = await getCurrentUser()
    if (!currentUser) return { error: 'Unauthorized' }
    if (!hasPermission(currentUser.role, 'areas:delete')) {
      return { error: 'You do not have permission to delete areas' }
    }

    const db = adminDb()

    const childrenSnap = await db
      .collection('children')
      .where('area_id', '==', areaId)
      .limit(1)
      .get()

    if (!childrenSnap.empty) {
      return { error: 'Cannot delete area with registered children. Please reassign children first.' }
    }

    const oldSnap = await db.collection('areas').doc(areaId).get()

    await db.collection('areas').doc(areaId).update({ is_active: false })

    await db.collection('activity_logs').add({
      user_id: currentUser.id,
      action: 'DELETE',
      entity_type: 'areas',
      entity_id: areaId,
      old_values: oldSnap.data() ?? null,
      created_at: new Date().toISOString(),
    })

    revalidatePath('/dashboard/areas')
    return { success: true }
  } catch (error) {
    console.error('Error deleting area:', error)
    return { error: 'An unexpected error occurred' }
  }
}
