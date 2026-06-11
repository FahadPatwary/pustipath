'use client'

import { useState } from 'react'
import { useRouter } from 'next/navigation'
import { X } from 'lucide-react'
import { getRoleLabel, getRoleDescription, type UserRole } from '@/lib/auth/permissions'
import { createUser } from '@/app/dashboard/users/actions'

interface AddUserDialogProps {
  currentUserRole: UserRole
  creatableRoles: string[]
  onClose: () => void
}

export default function AddUserDialog({ currentUserRole, creatableRoles, onClose }: AddUserDialogProps) {
  const router = useRouter()
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [success, setSuccess] = useState(false)

  const handleSubmit = async (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault()
    setLoading(true)
    setError(null)

    const formData = new FormData(e.currentTarget)
    
    try {
      const result = await createUser(formData)
      
      if (result.error) {
        setError(result.error)
      } else {
        setSuccess(true)
        setTimeout(() => { router.refresh(); onClose() }, 1000)
      }
    } catch (err) {
      setError('Failed to create user. Please try again.')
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
            <h2 className="text-xl font-bold text-text-primary">Add New User</h2>
            <p className="text-sm text-text-secondary mt-1">
              Create a new user account with specific role and permissions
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
              ✅ User created successfully! Redirecting...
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
                className="input w-full"
                placeholder="Enter full name"
              />
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-medium text-text-primary mb-1">
                  Email *
                </label>
                <input
                  type="email"
                  name="email"
                  required
                  className="input w-full"
                  placeholder="user@example.com"
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-text-primary mb-1">
                  Phone Number
                </label>
                <input
                  type="tel"
                  name="phone_number"
                  className="input w-full"
                  placeholder="+880 1XXX-XXXXXX"
                />
              </div>
            </div>

            <div>
              <label className="block text-sm font-medium text-text-primary mb-1">
                Password *
              </label>
              <input
                type="password"
                name="password"
                required
                minLength={8}
                className="input w-full"
                placeholder="Minimum 8 characters"
              />
              <p className="text-xs text-text-secondary mt-1">
                User will be able to change this after first login
              </p>
            </div>
          </div>

          {/* Role Selection */}
          <div className="space-y-4">
            <h3 className="font-semibold text-text-primary">Role & Permissions</h3>
            
            <div>
              <label className="block text-sm font-medium text-text-primary mb-1">
                User Role *
              </label>
              <select
                name="role"
                required
                className="input w-full"
              >
                <option value="">Select a role</option>
                {creatableRoles.map(role => (
                  <option key={role} value={role}>
                    {getRoleLabel(role as UserRole)}
                  </option>
                ))}
              </select>
              <p className="text-xs text-text-secondary mt-1">
                Role determines what the user can access and do in the system
              </p>
            </div>
          </div>

          {/* Location Information */}
          <div className="space-y-4">
            <h3 className="font-semibold text-text-primary">Location (Optional)</h3>
            
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-medium text-text-primary mb-1">
                  Division
                </label>
                <input
                  type="text"
                  name="division"
                  className="input w-full"
                  placeholder="e.g., Dhaka"
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-text-primary mb-1">
                  District
                </label>
                <input
                  type="text"
                  name="district"
                  className="input w-full"
                  placeholder="e.g., Dhaka"
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-text-primary mb-1">
                  Upazila
                </label>
                <input
                  type="text"
                  name="upazila"
                  className="input w-full"
                  placeholder="e.g., Dhamrai"
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-text-primary mb-1">
                  Village
                </label>
                <input
                  type="text"
                  name="village"
                  className="input w-full"
                  placeholder="e.g., Sutipara"
                />
              </div>
            </div>
          </div>

          {/* Organization (for NGO partners) */}
          <div>
            <label className="block text-sm font-medium text-text-primary mb-1">
              Organization (Optional)
            </label>
            <input
              type="text"
              name="organization"
              className="input w-full"
              placeholder="For NGO partners"
            />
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
              {loading ? 'Creating...' : 'Create User'}
            </button>
          </div>
        </form>
      </div>
    </div>
  )
}
