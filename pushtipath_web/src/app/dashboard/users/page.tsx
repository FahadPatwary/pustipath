import { requirePermission, getCurrentUser } from '@/lib/auth/middleware'
import { adminDb } from '@/lib/firebase/admin'
import UserTable from '@/components/users/user-table'
import AddUserButton from '@/components/users/add-user-button'
import { canCreateRole } from '@/lib/auth/permissions'

function tsToIso(val: unknown): string | undefined {
  if (!val) return undefined
  if (typeof (val as { toDate?: unknown }).toDate === 'function') {
    return (val as { toDate: () => Date }).toDate().toISOString()
  }
  return val as string
}

export default async function UsersPage() {
  const currentUser = await requirePermission('users:read')
  const db = adminDb()

  let q = db.collection('users').orderBy('created_at', 'desc') as FirebaseFirestore.Query
  if (currentUser.role === 'health_admin') {
    q = q.where('role', '==', 'chw')
  }

  const snap = await q.get()
  const users = snap.docs.map(d => {
    const data = d.data()
    return {
      id: d.id,
      full_name: (data.fullName ?? data.full_name ?? '') as string,
      email: data.email as string | undefined,
      phone_number: (data.phoneNumber ?? data.phone_number) as string | undefined,
      role: data.role as string,
      is_active: (data.isActive ?? true) as boolean,
      created_at: tsToIso(data.created_at),
      division: (data.divisionId ?? data.division) as string | undefined,
      district: (data.districtId ?? data.district) as string | undefined,
    }
  })

  const creatableRoles = [
    'super_admin', 'health_admin', 'chw', 'data_analyst',
    'gov_official', 'ngo_partner', 'program_manager', 'tech_support', 'acm',
  ].filter(role => canCreateRole(currentUser.role, role as never))

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-text-primary">User Management</h1>
          <p className="text-sm text-text-secondary mt-1">
            Manage user accounts and permissions
          </p>
        </div>
        {creatableRoles.length > 0 && (
          <AddUserButton
            currentUserRole={currentUser.role}
            creatableRoles={creatableRoles}
          />
        )}
      </div>

      <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
        <div className="card p-4">
          <div className="text-sm text-text-secondary">Total Users</div>
          <div className="text-2xl font-bold text-text-primary mt-1">{users.length}</div>
        </div>
        <div className="card p-4">
          <div className="text-sm text-text-secondary">Active Users</div>
          <div className="text-2xl font-bold text-green-600 mt-1">
            {users.filter(u => u.is_active).length}
          </div>
        </div>
        <div className="card p-4">
          <div className="text-sm text-text-secondary">CHWs</div>
          <div className="text-2xl font-bold text-primary mt-1">
            {users.filter(u => u.role === 'chw').length}
          </div>
        </div>
        <div className="card p-4">
          <div className="text-sm text-text-secondary">Admins</div>
          <div className="text-2xl font-bold text-text-primary mt-1">
            {users.filter(u => ['super_admin', 'health_admin'].includes(u.role)).length}
          </div>
        </div>
      </div>

      <UserTable
        users={users}
        currentUserRole={currentUser.role}
        currentUserId={currentUser.id}
      />
    </div>
  )
}
