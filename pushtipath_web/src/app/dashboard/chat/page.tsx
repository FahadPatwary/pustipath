import { requireAuth } from '@/lib/auth/middleware'
import { adminDb } from '@/lib/firebase/admin'
import { redirect } from 'next/navigation'
import ChatInterface from '@/components/chat/chat-interface'

type Db = FirebaseFirestore.Firestore

function isMother(data: FirebaseFirestore.DocumentData): boolean {
  const role = (data.role ?? data.role_id)?.toString()
  return role === 'mother' || role === 'guardian'
}

/**
 * Resolve the set of mother ids a CHW can chat with — kept in parity with the
 * Flutter app's `ChatService.fetchContacts` so both sides show the same people:
 *   1. Direct assignments (`chw_assignments`).
 *   2. Zone: mothers living in the areas assigned to this CHW
 *      (`chw_area_assignments` → `areas.locations` district/upazila, plus any
 *      mother already backfilled with the area's id).
 *   3. Existing conversations — a safety net so anyone who has already messaged
 *      the CHW always appears, even if zone matching is imperfect.
 */
async function resolveMotherIds(db: Db, chwId: string): Promise<Set<string>> {
  const ids = new Set<string>()

  // 1. Direct assignments
  const direct = await db
    .collection('chw_assignments')
    .where('chw_id', '==', chwId)
    .where('is_active', '==', true)
    .get()
  direct.docs.forEach(d => {
    const m = d.data().mother_id as string | undefined
    if (m) ids.add(m)
  })

  // 2. Zone via assigned areas
  const areaAssign = await db
    .collection('chw_area_assignments')
    .where('chw_id', '==', chwId)
    .get()
  const areaIds = areaAssign.docs
    .filter(d => d.data().is_active !== false)
    .map(d => d.data().area_id as string)
    .filter(Boolean)

  for (const areaId of areaIds) {
    // 2a. Mothers backfilled with this area's id.
    const byArea = await db.collection('users').where('area_id', '==', areaId).get()
    byArea.docs.forEach(s => {
      if (isMother(s.data())) ids.add(s.id)
    })

    // 2b. Mothers matched by the area's location district (+ optional upazila).
    const areaDoc = await db.collection('areas').doc(areaId).get()
    const locs = (areaDoc.data()?.locations ?? []) as {
      district?: string
      upazila?: string
    }[]
    for (const loc of locs) {
      const district = (loc.district ?? '').trim()
      if (!district) continue
      const upazila = (loc.upazila ?? '').toLowerCase().trim()
      const byDistrict = await db
        .collection('users')
        .where('district', '==', district)
        .get()
      byDistrict.docs.forEach(s => {
        const d = s.data()
        if (!isMother(d)) return
        const uUpa = ((d.upazila ?? '') as string).toLowerCase().trim()
        if (!upazila || uUpa === upazila) ids.add(s.id)
      })
    }
  }

  // 3. Existing conversations (safety net).
  const convs = await db
    .collection('conversations')
    .where('participants', 'array-contains', chwId)
    .get()
  convs.docs.forEach(c => {
    const parts = (c.data().participants ?? []) as string[]
    parts.forEach(p => {
      if (p !== chwId) ids.add(p)
    })
  })

  ids.delete(chwId)
  return ids
}

export default async function ChatPage() {
  const user = await requireAuth()

  if (user.role !== 'chw') redirect('/unauthorized')

  const db = adminDb()
  const motherIds = [...(await resolveMotherIds(db, user.id))]

  let mothers: {
    id: string
    name: string
    phone?: string
    district?: string
    upazila?: string
  }[] = []

  if (motherIds.length > 0) {
    const motherRefs = motherIds.map(id => db.collection('users').doc(id))
    const motherSnaps = await db.getAll(...motherRefs)
    mothers = motherSnaps
      .filter(s => s.exists && isMother(s.data()!))
      .map(s => {
        const d = s.data()!
        return {
          id: s.id,
          name: (d.fullName ?? d.full_name ?? 'Unknown') as string,
          phone: (d.phoneNumber ?? d.phone_number) as string | undefined,
          district: (d.district ?? d.districtId) as string | undefined,
          upazila: d.upazila as string | undefined,
        }
      })
      .sort((a, b) => a.name.localeCompare(b.name))
  }

  return (
    <ChatInterface
      currentUserId={user.id}
      currentUserName={user.fullName}
      mothers={mothers}
    />
  )
}
