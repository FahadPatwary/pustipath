'use client'

import Link from 'next/link'
import { User } from 'lucide-react'
import AssignTaskButton from './assign-task-button'

export interface Volunteer {
  id: string
  full_name: string
  phone_number?: string
  email?: string
  division?: string
  district?: string
  upazila?: string
  is_active: boolean
}

export default function VolunteerList({ volunteers }: { volunteers: Volunteer[] }) {
  if (volunteers.length === 0) {
    return (
      <div className="card p-10 text-center text-text-secondary">
        No volunteers have registered yet.
      </div>
    )
  }

  return (
    <div className="card overflow-x-auto">
      <table className="w-full text-sm">
        <thead>
          <tr className="border-b border-[var(--border-light)] text-left text-text-secondary">
            <th className="px-4 py-3 font-medium">Name</th>
            <th className="px-4 py-3 font-medium">Contact</th>
            <th className="px-4 py-3 font-medium">Location</th>
            <th className="px-4 py-3 font-medium">Status</th>
            <th className="px-4 py-3 font-medium text-right">Actions</th>
          </tr>
        </thead>
        <tbody>
          {volunteers.map(v => (
            <tr key={v.id} className="border-b border-[var(--border-light)] last:border-0">
              <td className="px-4 py-3">
                <div className="flex items-center gap-3">
                  <div className="w-9 h-9 rounded-full bg-primary-100 flex items-center justify-center flex-shrink-0">
                    <User className="w-4 h-4 text-primary" />
                  </div>
                  <Link
                    href={`/dashboard/volunteers/${v.id}`}
                    className="font-medium text-text-primary hover:text-primary hover:underline"
                  >
                    {v.full_name || '—'}
                  </Link>
                </div>
              </td>
              <td className="px-4 py-3 text-text-secondary">
                {v.phone_number && <div>{v.phone_number}</div>}
                {v.email && <div className="text-xs text-text-muted">{v.email}</div>}
                {!v.phone_number && !v.email && '—'}
              </td>
              <td className="px-4 py-3 text-text-secondary">
                {[v.upazila, v.district, v.division].filter(Boolean).join(', ') || '—'}
              </td>
              <td className="px-4 py-3">
                <span className={`inline-flex px-2.5 py-1 rounded-full text-xs font-medium ${
                  v.is_active ? 'bg-green-100 text-green-800' : 'bg-gray-100 text-gray-600'
                }`}>
                  {v.is_active ? 'Active' : 'Inactive'}
                </span>
              </td>
              <td className="px-4 py-3">
                <div className="flex items-center justify-end gap-2">
                  <Link
                    href={`/dashboard/volunteers/${v.id}`}
                    className="inline-flex items-center px-3 py-1.5 rounded-lg border border-[var(--border-light)] text-text-secondary text-xs font-medium hover:bg-gray-50"
                  >
                    View Tasks
                  </Link>
                  <AssignTaskButton
                    volunteerId={v.id}
                    volunteerName={v.full_name}
                    disabled={!v.is_active}
                  />
                </div>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  )
}
