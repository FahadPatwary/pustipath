'use client'

import { useState } from 'react'
import { useRouter } from 'next/navigation'
import { Badge } from '@/components/ui'
import { getRoleLabel, type UserRole } from '@/lib/auth/permissions'
import type { UserProfile } from '@/lib/types'
import EditUserDialog from './edit-user-dialog'
import { Search, MoreVertical, Edit, Ban, CheckCircle, Trash2 } from 'lucide-react'
import { bulkDeleteUsers } from '@/app/dashboard/users/actions'

interface UserTableProps {
  users: UserProfile[]
  currentUserRole: UserRole
  currentUserId: string
}

export default function UserTable({ users, currentUserRole, currentUserId }: UserTableProps) {
  const [searchTerm, setSearchTerm] = useState('')
  const [selectedRole, setSelectedRole] = useState<string>('all')
  const [selectedStatus, setSelectedStatus] = useState<string>('all')
  const [editingUser, setEditingUser] = useState<UserProfile | null>(null)
  const [selected, setSelected] = useState<Set<string>>(new Set())
  const [bulkLoading, setBulkLoading] = useState(false)
  const router = useRouter()

  const toggleOne = (id: string) => setSelected(prev => { const n = new Set(prev); n.has(id) ? n.delete(id) : n.add(id); return n })

  // Filter users
  const filteredUsers = users.filter(user => {
    const matchesSearch =
      user.full_name.toLowerCase().includes(searchTerm.toLowerCase()) ||
      user.email?.toLowerCase().includes(searchTerm.toLowerCase()) ||
      user.phone_number?.includes(searchTerm)

    const matchesRole = selectedRole === 'all' || user.role === selectedRole
    const matchesStatus = selectedStatus === 'all' ||
      (selectedStatus === 'active' && user.is_active) ||
      (selectedStatus === 'inactive' && !user.is_active)

    return matchesSearch && matchesRole && matchesStatus
  })

  const allSelected = filteredUsers.length > 0 && filteredUsers.every(u => selected.has(u.id))
  const toggleAll = () => {
    if (allSelected) setSelected(new Set())
    else setSelected(new Set(filteredUsers.map(u => u.id)))
  }
  const handleBulkDelete = async () => {
    if (selected.size === 0) return
    const ids = [...selected]
    if (ids.includes(currentUserId)) { alert('You cannot delete your own account.'); return }
    if (!confirm(`Permanently delete ${selected.size} user(s)?`)) return
    setBulkLoading(true)
    const result = await bulkDeleteUsers(ids)
    setBulkLoading(false)
    if (result.error) { alert(result.error); return }
    setSelected(new Set())
    router.refresh()
  }

  // Get unique roles from users
  const roles = Array.from(new Set(users.map(u => u.role)))

  return (
    <div className="card p-0">
      {/* Filters */}
      <div className="p-4 border-b border-[var(--border-light)]">
        <div className="flex flex-col md:flex-row gap-4">
          {/* Search */}
          <div className="flex-1 relative">
            <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-text-muted" />
            <input
              type="text"
              placeholder="Search by name, email, or phone..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="w-full pl-10 pr-4 py-2 border border-[var(--border-light)] rounded-lg focus:outline-none focus:ring-2 focus:ring-primary"
            />
          </div>

          {/* Role Filter */}
          <select
            value={selectedRole}
            onChange={(e) => setSelectedRole(e.target.value)}
            className="px-4 py-2 border border-[var(--border-light)] rounded-lg focus:outline-none focus:ring-2 focus:ring-primary"
          >
            <option value="all">All Roles</option>
            {roles.map(role => (
              <option key={role} value={role}>
                {getRoleLabel(role as UserRole)}
              </option>
            ))}
          </select>

          {/* Status Filter */}
          <select
            value={selectedStatus}
            onChange={(e) => setSelectedStatus(e.target.value)}
            className="px-4 py-2 border border-[var(--border-light)] rounded-lg focus:outline-none focus:ring-2 focus:ring-primary"
          >
            <option value="all">All Status</option>
            <option value="active">Active</option>
            <option value="inactive">Inactive</option>
          </select>
        </div>

        {/* Results count */}
        <div className="mt-2 text-sm text-text-secondary">
          Showing {filteredUsers.length} of {users.length} users
        </div>
      </div>

      {/* Table */}
      {selected.size > 0 && (
        <div className="px-4 py-2 bg-primary-50 border-b border-primary-100 flex items-center gap-3">
          <span className="text-sm text-primary font-medium">{selected.size} selected</span>
          <button onClick={handleBulkDelete} disabled={bulkLoading}
            className="flex items-center gap-1.5 px-3 py-1.5 bg-red-50 text-red-600 border border-red-200 rounded-lg text-sm font-medium hover:bg-red-100 disabled:opacity-50">
            <Trash2 className="w-3.5 h-3.5" />
            {bulkLoading ? 'Deleting...' : 'Delete Selected'}
          </button>
          <button onClick={() => setSelected(new Set())} className="text-sm text-gray-500 hover:text-gray-700 ml-auto">
            Clear selection
          </button>
        </div>
      )}

      <div className="overflow-x-auto">
        <table className="w-full">
          <thead className="bg-gray-50">
            <tr>
              <th className="px-4 py-3 w-10">
                <input type="checkbox" checked={allSelected} onChange={toggleAll}
                  className="rounded border-gray-300 text-primary focus:ring-primary" />
              </th>
              <th className="text-left px-4 py-3 text-sm font-semibold text-text-primary">Name</th>
              <th className="text-left px-4 py-3 text-sm font-semibold text-text-primary">Contact</th>
              <th className="text-left px-4 py-3 text-sm font-semibold text-text-primary">Role</th>
              <th className="text-left px-4 py-3 text-sm font-semibold text-text-primary">Location</th>
              <th className="text-left px-4 py-3 text-sm font-semibold text-text-primary">Status</th>
              <th className="text-left px-4 py-3 text-sm font-semibold text-text-primary">Last Login</th>
              <th className="text-right px-4 py-3 text-sm font-semibold text-text-primary">Actions</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-[var(--border-light)]">
            {filteredUsers.length === 0 ? (
              <tr>
                <td colSpan={7} className="px-4 py-8 text-center text-text-secondary">
                  No users found
                </td>
              </tr>
            ) : (
              filteredUsers.map((user) => (
                <tr key={user.id} className={`hover:bg-gray-50 ${selected.has(user.id) ? 'bg-primary-50' : ''}`}>
                  <td className="px-4 py-3 w-10">
                    <input type="checkbox" checked={selected.has(user.id)} onChange={() => toggleOne(user.id)}
                      className="rounded border-gray-300 text-primary focus:ring-primary" />
                  </td>
                  <td className="px-4 py-3">
                    <div className="font-medium text-text-primary">{user.full_name}</div>
                    {user.id === currentUserId && (
                      <span className="text-xs text-primary">(You)</span>
                    )}
                  </td>
                  <td className="px-4 py-3">
                    <div className="text-sm text-text-secondary">
                      {user.email && <div>{user.email}</div>}
                      {user.phone_number && <div>{user.phone_number}</div>}
                    </div>
                  </td>
                  <td className="px-4 py-3">
                    <Badge variant="primary" size="sm">
                      {getRoleLabel(user.role as UserRole)}
                    </Badge>
                  </td>
                  <td className="px-4 py-3">
                    <div className="text-sm text-text-secondary">
                      {user.division && <div>{user.division}</div>}
                      {user.district && <div className="text-xs">{user.district}</div>}
                    </div>
                  </td>
                  <td className="px-4 py-3">
                    <Badge 
                      variant={user.is_active ? 'green' : 'gray'}
                      size="sm"
                    >
                      {user.is_active ? 'Active' : 'Inactive'}
                    </Badge>
                  </td>
                  <td className="px-4 py-3 text-sm text-text-secondary">
                    {user.last_login ? new Date(user.last_login).toLocaleDateString() : 'Never'}
                  </td>
                  <td className="px-4 py-3 text-right">
                    <button
                      onClick={() => setEditingUser(user)}
                      className="text-primary hover:text-primary-dark text-sm font-medium"
                    >
                      Edit
                    </button>
                  </td>
                </tr>
              ))
            )}
          </tbody>
        </table>
      </div>

      {/* Edit User Dialog */}
      {editingUser && (
        <EditUserDialog
          user={editingUser}
          currentUserRole={currentUserRole}
          onClose={() => setEditingUser(null)}
        />
      )}
    </div>
  )
}
