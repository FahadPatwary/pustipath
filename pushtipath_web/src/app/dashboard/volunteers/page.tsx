import { requireFeatureAccess } from '@/lib/auth/middleware'
import { adminDb } from '@/lib/firebase/admin'
import VolunteerList, { type Volunteer } from '@/components/volunteers/volunteer-list'

export default async function VolunteersPage() {
  await requireFeatureAccess('volunteers')
  const db = adminDb()

  // No orderBy → no composite index; sort client-side below.
  const snap = await db.collection('users').where('role', '==', 'volunteer').get()

  const volunteers: Volunteer[] = snap.docs
    .map(d => {
      const data = d.data()
      const isActive = (data.isActive ?? data.is_active ?? true) !== false
      return {
        id: d.id,
        full_name: (data.fullName ?? data.full_name ?? '') as string,
        phone_number: (data.phoneNumber ?? data.phone_number) as string | undefined,
        email: data.email as string | undefined,
        division: (data.division ?? data.divisionId) as string | undefined,
        district: (data.district ?? data.districtId) as string | undefined,
        upazila: (data.upazila ?? data.upazilaId) as string | undefined,
        is_active: isActive,
      }
    })
    .sort((a, b) => a.full_name.localeCompare(b.full_name))

  const activeCount = volunteers.filter(v => v.is_active).length

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-text-primary">Volunteers</h1>
        <p className="text-sm text-text-secondary mt-1">
          Volunteers who registered from the mobile app. Assign a task and the
          volunteer is notified and sees it in their app task list.
        </p>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
        <div className="card p-4">
          <div className="text-sm text-text-secondary">Total Volunteers</div>
          <div className="text-2xl font-bold text-text-primary mt-1">{volunteers.length}</div>
        </div>
        <div className="card p-4">
          <div className="text-sm text-text-secondary">Active</div>
          <div className="text-2xl font-bold text-green-600 mt-1">{activeCount}</div>
        </div>
      </div>

      <VolunteerList volunteers={volunteers} />
    </div>
  )
}
