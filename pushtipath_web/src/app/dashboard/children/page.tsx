import { adminDb } from '@/lib/firebase/admin'
import ChildrenTable from '@/components/children/children-table'

function tsToIso(val: unknown): string | undefined {
  if (!val) return undefined
  if (typeof (val as { toDate?: unknown }).toDate === 'function') {
    return (val as { toDate: () => Date }).toDate().toISOString()
  }
  return val as string
}

export default async function ChildrenPage() {
  let children: Record<string, unknown>[] = []
  let areas: { id: string; name: string }[] = []

  try {
  const db = adminDb()

  const [areasSnap, childrenSnap] = await Promise.all([
    db.collection('areas').orderBy('name').get(),
    db.collection('children').orderBy('created_at', 'desc').limit(500).get(),
  ])

  areas = areasSnap.docs.map(d => ({ id: d.id, name: d.data().name as string }))

  // Deep conversion of Timestamps to ISO strings in nested objects
  const deepConvert = (val: unknown): unknown => {
    if (val && typeof (val as { toDate?: unknown }).toDate === 'function') {
      return (val as { toDate: () => Date }).toDate().toISOString()
    }
    if (Array.isArray(val)) return val.map(deepConvert)
    if (val && typeof val === 'object') {
      return Object.entries(val as Record<string, unknown>).reduce(
        (acc, [k, v]) => ({ ...acc, [k]: deepConvert(v) }),
        {}
      )
    }
    return val
  }

  // Batch-fetch mothers and latest metrics for all children
  const childDocs = childrenSnap.docs

  const motherIds = [...new Set(
    childDocs.map(d => d.data().mother_id as string | undefined).filter(Boolean) as string[]
  )]

  const motherMap = new Map<string, { full_name: string; phone?: string }>()
  if (motherIds.length > 0) {
    const motherRefs = motherIds.map(id => db.collection('users').doc(id))
    const motherSnaps = await db.getAll(...motherRefs)
    for (const snap of motherSnaps) {
      if (snap.exists) {
        const data = snap.data()!
        motherMap.set(snap.id, {
          full_name: (data.fullName ?? data.full_name ?? '') as string,
          phone: (data.phoneNumber ?? data.phone_number) as string | undefined,
        })
      }
    }
  }

  // Fetch latest metric per child via subcollection group query.
  // NOTE: no `.orderBy()` — a collection-group orderBy needs a dedicated index
  // (its absence was the server error). Fetch unordered, pick latest in memory.
  const metricMs = (m: Record<string, unknown>): number => {
    const t = m.measured_at ?? m.created_at ?? m.recorded_at
    if (t && typeof (t as { toDate?: unknown }).toDate === 'function') {
      return (t as { toDate: () => Date }).toDate().getTime()
    }
    if (typeof t === 'string') return new Date(t).getTime()
    return 0
  }

  const metricsSnap = await db.collectionGroup('metrics').get()

  const latestMetricMap = new Map<string, Record<string, unknown>>()
  const latestMs = new Map<string, number>()
  for (const doc of metricsSnap.docs) {
    const childId = doc.ref.parent.parent?.id
    if (!childId) continue
    const mData = doc.data()
    const ms = metricMs(mData)
    if (!latestMetricMap.has(childId) || ms > (latestMs.get(childId) ?? 0)) {
      latestMs.set(childId, ms)
      const converted = deepConvert(mData) as Record<string, unknown>
      latestMetricMap.set(childId, {
        id: doc.id,
        ...converted,
        muac_cm: converted.muac_cm,
        nutrition_status: (converted.nutrition_status ?? '') as string,
        recorded_at: tsToIso(mData.measured_at ?? mData.created_at),
        created_at: tsToIso(mData.created_at),
      })
    }
  }

  children = childDocs.map(d => {
    const data = d.data()
    const mother = motherMap.get(data.mother_id as string)
    const metric = latestMetricMap.get(d.id)
    return {
      id: d.id,
      name: data.name as string,
      gender: data.gender as string,
      date_of_birth: tsToIso(data.date_of_birth) ?? '',
      village: data.village as string | undefined,
      area_id: data.area_id as string | undefined,
      created_at: tsToIso(data.created_at),
      mother: mother ?? null,
      area: areas.find(a => a.id === data.area_id) ?? null,
      latest_metric: metric ? [metric] : [],
    }
  })
  } catch (err) {
    console.error('[ChildrenPage] failed to load:', err)
  }

  return (
    <div className="space-y-4">
      <div>
        <h1 className="text-2xl font-bold text-gray-900">Children</h1>
        <p className="text-sm text-gray-500 mt-1">All registered children and their nutrition status</p>
      </div>
      {/* eslint-disable-next-line @typescript-eslint/no-explicit-any */}
      <ChildrenTable data={children as any} areas={areas} />
    </div>
  )
}
