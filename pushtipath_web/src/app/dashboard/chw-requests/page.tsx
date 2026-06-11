import { requireFeatureAccess } from '@/lib/auth/middleware'
import { adminDb } from '@/lib/firebase/admin'
import ChwRequestsTable, { type ChwRequest } from '@/components/chw-requests/chw-requests-table'

function tsToIso(val: unknown): string | undefined {
  if (!val) return undefined
  if (typeof (val as { toDate?: unknown }).toDate === 'function') {
    return (val as { toDate: () => Date }).toDate().toISOString()
  }
  return val as string
}

const STATUS_ORDER: Record<ChwRequest['status'], number> = {
  pending: 0,
  rejected: 1,
  verified: 2,
}

export default async function ChwRequestsPage() {
  await requireFeatureAccess('chw_approvals')
  const db = adminDb()

  // No orderBy → avoids a composite index; we sort client-side below.
  const snap = await db.collection('users').where('role', '==', 'chw').get()

  const chws: ChwRequest[] = snap.docs.map(d => {
    const data = d.data()
    const status = (data.verification_status ?? 'pending') as ChwRequest['status']
    return {
      id: d.id,
      full_name: (data.fullName ?? data.full_name ?? '') as string,
      phone_number: (data.phoneNumber ?? data.phone_number) as string | undefined,
      email: data.email as string | undefined,
      division: (data.division ?? data.divisionId) as string | undefined,
      district: (data.district ?? data.districtId) as string | undefined,
      upazila: (data.upazila ?? data.upazilaId) as string | undefined,
      nid_number: (data.nid_number ?? data.nidNumber) as string | undefined,
      status: ['pending', 'verified', 'rejected'].includes(status) ? status : 'pending',
      rejection_reason: data.rejection_reason as string | undefined,
      created_at: tsToIso(data.created_at),
      verified_at: tsToIso(data.verified_at),
    }
  })

  chws.sort((a, b) => {
    const byStatus = STATUS_ORDER[a.status] - STATUS_ORDER[b.status]
    if (byStatus !== 0) return byStatus
    return (b.created_at ?? '').localeCompare(a.created_at ?? '')
  })

  const pendingCount = chws.filter(c => c.status === 'pending').length
  const verifiedCount = chws.filter(c => c.status === 'verified').length
  const rejectedCount = chws.filter(c => c.status === 'rejected').length

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-text-primary">CHW Registration Requests</h1>
        <p className="text-sm text-text-secondary mt-1">
          Review and approve Community Health Workers who signed up from the mobile app.
          Only approved CHWs can be assigned to areas.
        </p>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
        <div className="card p-4">
          <div className="text-sm text-text-secondary">Pending Approval</div>
          <div className="text-2xl font-bold text-amber-600 mt-1">{pendingCount}</div>
        </div>
        <div className="card p-4">
          <div className="text-sm text-text-secondary">Approved</div>
          <div className="text-2xl font-bold text-green-600 mt-1">{verifiedCount}</div>
        </div>
        <div className="card p-4">
          <div className="text-sm text-text-secondary">Rejected</div>
          <div className="text-2xl font-bold text-red-600 mt-1">{rejectedCount}</div>
        </div>
      </div>

      <ChwRequestsTable chws={chws} />
    </div>
  )
}
