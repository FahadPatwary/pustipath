'use client'

import { useState } from 'react'
import { useRouter } from 'next/navigation'
import { X } from 'lucide-react'
import { getRoleLabel, type UserRole } from '@/lib/auth/permissions'
import type { UserProfile } from '@/lib/types'
import { updateUser, resetUserPassword } from '@/app/dashboard/users/actions'

interface EditUserDialogProps {
  user: UserProfile
  currentUserRole: UserRole
  onClose: () => void
}

export default function EditUserDialog({ user, currentUserRole, onClose }: EditUserDialogProps) {
  const router = useRouter()
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [success, setSuccess] = useState(false)
  const [showReset, setShowReset] = useState(false)
  const [newPassword, setNewPassword] = useState('')
  const [resetLoading, setResetLoading] = useState(false)
  const [resetMsg, setResetMsg] = useState<{ type: 'ok' | 'err'; text: string } | null>(null)

  const handleResetPassword = async () => {
    if (!newPassword || newPassword.length < 6) {
      setResetMsg({ type: 'err', text: 'Password must be at least 6 characters.' })
      return
    }
    setResetLoading(true)
    setResetMsg(null)
    const result = await resetUserPassword(user.id, newPassword)
    setResetLoading(false)
    if (result.error) {
      setResetMsg({ type: 'err', text: result.error })
    } else {
      setResetMsg({ type: 'ok', text: 'Password reset successfully.' })
      setNewPassword('')
      setTimeout(() => setShowReset(false), 2000)
    }
  }

  const handleSubmit = async (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault()
    setLoading(true)
    setError(null)

    const formData = new FormData(e.currentTarget)
    formData.append('user_id', user.id)
    
    try {
      const result = await updateUser(formData)
      
      if (result.error) {
        setError(result.error)
      } else {
        setSuccess(true)
        setTimeout(() => { router.refresh(); onClose() }, 1000)
      }
    } catch (err) {
      setError('Failed to update user. Please try again.')
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="fixed inset-0 bg-black/50 flex items-center justify-center z-50 p-4">
      <div className="bg-white rounded-lg shadow-xl max-w-2xl w-full max-h-[90vh] overflow-y-auto">
        {/* Header */}
        <div className="flex items-center justify-between p-6 border-b border-[var(--border-light)]">
          <div>
            <h2 className="text-xl font-bold text-text-primary">Edit User</h2>
            <p className="text-sm text-text-secondary mt-1">
              Update user information and settings
            </p>
          </div>
          <button
            onClick={onClose}
            className="text-text-muted hover:text-text-primary"
          >
            <X className="w-5 h-5" />
          </button>
        </div>

        {/* Form */}
        <form onSubmit={handleSubmit} className="p-6 space-y-6">
          {/* Success Message */}
          {success && (
            <div className="p-4 bg-green-50 border border-green-200 rounded-lg text-green-800">
              ✅ User updated successfully! Refreshing...
            </div>
          )}

          {/* Error Message */}
          {error && (
            <div className="p-4 bg-red-50 border border-red-200 rounded-lg text-red-800">
              {error}
            </div>
          )}

          {/* Basic Information */}
          <div className="space-y-4">
            <h3 className="font-semibold text-text-primary">Basic Information</h3>
            
            <div>
              <label className="block text-sm font-medium text-text-primary mb-1">
                Full Name *
              </label>
              <input
                type="text"
                name="full_name"
                required
                defaultValue={user.full_name}
                className="input w-full"
              />
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-medium text-text-primary mb-1">
                  Email
                </label>
                <input
                  type="email"
                  name="email"
                  defaultValue={user.email || ''}
                  className="input w-full"
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-text-primary mb-1">
                  Phone Number
                </label>
                <input
                  type="tel"
                  name="phone_number"
                  defaultValue={user.phone_number || ''}
                  className="input w-full"
                />
              </div>
            </div>
          </div>

          {/* Status */}
          <div className="space-y-4">
            <h3 className="font-semibold text-text-primary">Status</h3>
            
            <div>
              <label className="block text-sm font-medium text-text-primary mb-1">
                Account Status
              </label>
              <select
                name="is_active"
                defaultValue={user.is_active ? 'true' : 'false'}
                className="input w-full"
              >
                <option value="true">Active</option>
                <option value="false">Inactive</option>
              </select>
              <p className="text-xs text-text-secondary mt-1">
                Inactive users cannot login to the system
              </p>
            </div>
          </div>

          {/* Role (only super admin can change) */}
          {currentUserRole === 'super_admin' && (
            <div className="space-y-4">
              <h3 className="font-semibold text-text-primary">Role</h3>
              
              <div>
                <label className="block text-sm font-medium text-text-primary mb-1">
                  User Role
                </label>
                <select
                  name="role"
                  defaultValue={user.role}
                  className="input w-full"
                >
                  <option value="mother">Mother</option>
                  <option value="chw">Community Health Worker</option>
                  <option value="volunteer">Volunteer</option>
                  <option value="health_admin">Health Administrator</option>
                  <option value="super_admin">Super Administrator</option>
                  <option value="data_analyst">Data Analyst</option>
                  <option value="gov_official">Government Official</option>
                  <option value="ngo_partner">NGO Partner</option>
                  <option value="program_manager">Program Manager</option>
                  <option value="tech_support">Technical Support</option>
                </select>
                <p className="text-xs text-text-secondary mt-1">
                  Current: {getRoleLabel(user.role as UserRole)}
                </p>
              </div>
            </div>
          )}

          {/* Location Information */}
          <div className="space-y-4">
            <h3 className="font-semibold text-text-primary">Location</h3>
            
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-medium text-text-primary mb-1">
                  Division
                </label>
                <input
                  type="text"
                  name="division"
                  defaultValue={user.division || ''}
                  className="input w-full"
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-text-primary mb-1">
                  District
                </label>
                <input
                  type="text"
                  name="district"
                  defaultValue={user.district || ''}
                  className="input w-full"
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-text-primary mb-1">
                  Upazila
                </label>
                <input
                  type="text"
                  name="upazila"
                  defaultValue={user.upazila || ''}
                  className="input w-full"
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-text-primary mb-1">
                  Village
                </label>
                <input
                  type="text"
                  name="village"
                  defaultValue={user.village || ''}
                  className="input w-full"
                />
              </div>
            </div>
          </div>

          {/* Organization */}
          <div>
            <label className="block text-sm font-medium text-text-primary mb-1">
              Organization
            </label>
            <input
              type="text"
              name="organization"
              defaultValue={user.organization || ''}
              className="input w-full"
              placeholder="For NGO partners"
            />
          </div>

          {/* Reset Password */}
          <div className="pt-2 border-t border-dashed border-gray-200">
            {!showReset ? (
              <button type="button" onClick={() => setShowReset(true)}
                className="text-sm text-amber-600 hover:text-amber-700 font-medium">
                🔑 Reset Password
              </button>
            ) : (
              <div className="space-y-2">
                <label className="block text-sm font-medium text-gray-700">New Password</label>
                <div className="flex gap-2">
                  <input
                    type="password"
                    value={newPassword}
                    onChange={e => setNewPassword(e.target.value)}
                    placeholder="Min 6 characters"
                    className="input flex-1"
                  />
                  <button type="button" onClick={handleResetPassword} disabled={resetLoading}
                    className="px-4 py-2 bg-amber-500 text-white rounded-lg text-sm font-medium hover:bg-amber-600 disabled:opacity-50">
                    {resetLoading ? 'Resetting...' : 'Set'}
                  </button>
                  <button type="button" onClick={() => { setShowReset(false); setResetMsg(null) }}
                    className="px-3 py-2 text-gray-500 hover:text-gray-700 text-sm">
                    Cancel
                  </button>
                </div>
                {resetMsg && (
                  <p className={`text-xs ${resetMsg.type === 'ok' ? 'text-green-600' : 'text-red-600'}`}>
                    {resetMsg.text}
                  </p>
                )}
              </div>
            )}
          </div>

          {/* Actions */}
          <div className="flex items-center justify-end gap-3 pt-4 border-t border-[var(--border-light)]">
            <button
              type="button"
              onClick={onClose}
              className="btn-secondary"
              disabled={loading}
            >
              Cancel
            </button>
            <button
              type="submit"
              className="btn-primary"
              disabled={loading}
            >
              {loading ? 'Saving...' : 'Save Changes'}
            </button>
          </div>
        </form>
      </div>
    </div>
  )
}
