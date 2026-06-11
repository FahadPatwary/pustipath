import { requirePermission } from '@/lib/auth/middleware'
import { adminDb } from '@/lib/firebase/admin'
import AreasTable from '@/components/areas/areas-table'
import AddAreaButton from '@/components/areas/add-area-button'
import { MapPin, Users, Building2 } from 'lucide-react'

export default async function AreasPage() {
  const currentUser = await requirePermission('areas:read')
  const db = adminDb()

  const areasSnap = await db
    .collection('areas')
    .where('is_active', '==', true)
    .orderBy('created_at', 'desc')
    .get()

  const areas = areasSnap.docs.map(d => ({ id: d.id, ...d.data() }))

  let areasWithAssignments = areas as Record<string, unknown>[]

  if (areas.length > 0) {
    const areaIds = areas.map(a => a.id as string)

    const assignmentsSnap = await db
      .collection('chw_area_assignments')
      .where('area_id', 'in', areaIds)
      .where('is_active', '==', true)
      .get()

    const assignments = assignmentsSnap.docs.map(d => ({ id: d.id, ...d.data() }))

    if (assignments.length > 0) {
      const chwIds = [...new Set(assignments.map(a => a.chw_id as string))]
      const chwRefs = chwIds.map(id => db.collection('users').doc(id))
      const chwSnaps = await db.getAll(...chwRefs)
      const chwMap = new Map(
        chwSnaps
          .filter(s => s.exists)
          .map(s => {
            const data = s.data()!
            return [
              s.id,
              {
                id: s.id,
                full_name: (data.fullName ?? data.full_name ?? '') as string,
                phone_number: (data.phoneNumber ?? data.phone_number) as string | undefined,
                email: data.email as string | undefined,
              },
            ]
          })
      )

      const enrichedAssignments = assignments.map(a => ({
        ...a,
        chw: chwMap.get(a.chw_id as string) ?? null,
      }))

      areasWithAssignments = areas.map(area => ({
        ...area,
        chw_area_assignments: enrichedAssignments.filter(a => a.area_id === area.id),
      }))
    } else {
      areasWithAssignments = areas.map(area => ({ ...area, chw_area_assignments: [] }))
    }
  }

  const totalAreas = areasWithAssignments.length
  const totalLocations = areasWithAssignments.reduce((sum, area) => {
    const locs = (area.locations as unknown[]) ?? []
    return sum + locs.length
  }, 0)
  const totalAssignedCHWs = areasWithAssignments.reduce((sum, area) => {
    const active = ((area.chw_area_assignments as { is_active: boolean }[]) ?? []).filter(a => a.is_active)
    return sum + active.length
  }, 0)
  const areasWithoutCHW = areasWithAssignments.filter(area => {
    const active = ((area.chw_area_assignments as { is_active: boolean }[]) ?? []).filter(a => a.is_active)
    return active.length === 0
  }).length

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-text-primary">Area Management</h1>
          <p className="text-sm text-text-secondary mt-1">
            Manage geographic areas and assign health workers
          </p>
        </div>
        <AddAreaButton currentUserRole={currentUser.role} />
      </div>

      <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
        <div className="card p-4">
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 bg-primary-100 rounded-lg flex items-center justify-center">
              <Building2 className="w-5 h-5 text-primary" />
            </div>
            <div>
              <div className="text-sm text-text-secondary">Total Areas</div>
              <div className="text-2xl font-bold text-text-primary">{totalAreas}</div>
            </div>
          </div>
        </div>

        <div className="card p-4">
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 bg-blue-100 rounded-lg flex items-center justify-center">
              <MapPin className="w-5 h-5 text-blue-600" />
            </div>
            <div>
              <div className="text-sm text-text-secondary">Total Locations</div>
              <div className="text-2xl font-bold text-text-primary">{totalLocations}</div>
            </div>
          </div>
        </div>

        <div className="card p-4">
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 bg-green-100 rounded-lg flex items-center justify-center">
              <Users className="w-5 h-5 text-green-600" />
            </div>
            <div>
              <div className="text-sm text-text-secondary">Assigned CHWs</div>
              <div className="text-2xl font-bold text-text-primary">{totalAssignedCHWs}</div>
            </div>
          </div>
        </div>

        <div className="card p-4">
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 bg-yellow-100 rounded-lg flex items-center justify-center">
              <Building2 className="w-5 h-5 text-yellow-600" />
            </div>
            <div>
              <div className="text-sm text-text-secondary">Without CHW</div>
              <div className="text-2xl font-bold text-yellow-600">{areasWithoutCHW}</div>
            </div>
          </div>
        </div>
      </div>

      <AreasTable areas={areasWithAssignments} currentUserRole={currentUser.role} />
    </div>
  )
}
