import { requireAuth } from '@/lib/auth/middleware'
import { adminDb } from '@/lib/firebase/admin'
import ScansTable from '@/components/scans/scans-table'

function tsToIso(val: unknown): string | undefined {
  if (!val) return undefined
  if (typeof (val as { toDate?: unknown }).toDate === 'function') {
    return (val as { toDate: () => Date }).toDate().toISOString()
  }
  return val as string
}

function deepConvert(val: unknown): unknown {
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

type ScanRow = {
  id: string
  child_id: string
  malnutrition_risk_score?: number
  predicted_class?: string
  chw_override?: boolean
  chw_override_status?: string
  created_at?: string
  child: { name: string; date_of_birth: string; gender: string } | null
}

async function loadScans(): Promise<ScanRow[]> {
  const db = adminDb()
  try {
    // Bare collection group query (no orderBy) — sort/limit in memory so no
    // collection-group index is required.
    const scansSnapRaw = await db.collectionGroup('scans').get()

    const scanMs = (val: unknown): number => {
      if (val && typeof (val as { toDate?: unknown }).toDate === 'function') {
        return (val as { toDate: () => Date }).toDate().getTime()
      }
      if (typeof val === 'string') return new Date(val).getTime()
      return 0
    }

    const scanDocs = scansSnapRaw.docs
      .sort((a, b) => scanMs(b.data().created_at) - scanMs(a.data().created_at))
      .slice(0, 500)

    const childIds = [...new Set(
      scanDocs.map(d => d.ref.parent.parent?.id).filter(Boolean) as string[]
    )]

    const childMap = new Map<string, { name: string; date_of_birth: string; gender: string }>()
    if (childIds.length > 0) {
      const childRefs = childIds.map(id => db.collection('children').doc(id))
      const childSnaps = await db.getAll(...childRefs)
      for (const snap of childSnaps) {
        if (snap.exists) {
          const data = snap.data()!
          childMap.set(snap.id, {
            name: data.name as string,
            date_of_birth: tsToIso(data.date_of_birth) ?? '',
            gender: data.gender as string,
          })
        }
      }
    }

    return scanDocs.map(d => {
      const childId = d.ref.parent.parent?.id ?? ''
      const data = deepConvert(d.data()) as Record<string, unknown>
      return {
        id: d.id,
        child_id: childId,
        malnutrition_risk_score: data.malnutrition_risk_score as number | undefined,
        predicted_class: data.predicted_class as string | undefined,
        chw_override: data.chw_override as boolean | undefined,
        chw_override_status: data.chw_override_status as string | undefined,
        created_at: data.created_at as string | undefined,
        child: childMap.get(childId) ?? null,
      }
    })
  } catch (err) {
    console.error('[ScansPage] failed to load scans:', err)
    return []
  }
}

export default async function ScansPage() {
  const user = await requireAuth()
  const scans = await loadScans()

  return (
    <div className="space-y-4">
      <div>
        <h1 className="text-2xl font-bold text-gray-900">AI Scan Results</h1>
        <p className="text-sm text-gray-500 mt-1">Review malnutrition assessments from the mobile app</p>
      </div>
      <ScansTable data={scans} canOverride={user.role === 'chw' || user.role === 'health_admin' || user.role === 'super_admin'} />
    </div>
  )
}
