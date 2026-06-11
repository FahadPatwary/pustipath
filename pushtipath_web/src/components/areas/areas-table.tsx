'use client'

import { useState } from 'react'
import { Badge } from '@/components/ui'
import type { UserRole } from '@/lib/auth/permissions'
import { Search, MapPin, Users, Edit, Eye } from 'lucide-react'
import EditAreaDialog from './edit-area-dialog'
import ViewAreaDialog from './view-area-dialog'
import AssignCHWDialog from './assign-chw-dialog'

interface Area {
  id: string
  name: string
  description?: string
  locations?: any[]
  population?: number
  is_active: boolean
  created_at: string
  chw_area_assignments?: any[]
}

interface AreasTableProps {
  areas: Area[]
  currentUserRole: UserRole
}

export default function AreasTable({ areas, currentUserRole }: AreasTableProps) {
  const [searchTerm, setSearchTerm] = useState('')
  const [editingArea, setEditingArea] = useState<Area | null>(null)
  const [viewingArea, setViewingArea] = useState<Area | null>(null)
  const [assigningCHW, setAssigningCHW] = useState<Area | null>(null)

  // Filter areas
  const filteredAreas = areas.filter(area => {
    const matchesSearch = 
      area.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
      area.description?.toLowerCase().includes(searchTerm.toLowerCase())

    return matchesSearch
  })

  return (
    <div className="card p-0">
      {/* Search */}
      <div className="p-4 border-b border-[var(--border-light)]">
        <div className="relative">
          <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-text-muted" />
          <input
            type="text"
            placeholder="Search areas by name or description..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="w-full pl-10 pr-4 py-2 border border-[var(--border-light)] rounded-lg focus:outline-none focus:ring-2 focus:ring-primary"
          />
        </div>
        <div className="mt-2 text-sm text-text-secondary">
          Showing {filteredAreas.length} of {areas.length} areas
        </div>
      </div>

      {/* Table */}
      <div className="overflow-x-auto">
        <table className="w-full">
          <thead className="bg-gray-50">
            <tr>
              <th className="text-left px-4 py-3 text-sm font-semibold text-text-primary">Area Name</th>
              <th className="text-left px-4 py-3 text-sm font-semibold text-text-primary">Locations</th>
              <th className="text-left px-4 py-3 text-sm font-semibold text-text-primary">Population</th>
              <th className="text-left px-4 py-3 text-sm font-semibold text-text-primary">Assigned CHWs</th>
              <th className="text-left px-4 py-3 text-sm font-semibold text-text-primary">Status</th>
              <th className="text-right px-4 py-3 text-sm font-semibold text-text-primary">Actions</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-[var(--border-light)]">
            {filteredAreas.length === 0 ? (
              <tr>
                <td colSpan={6} className="px-4 py-8 text-center text-text-secondary">
                  No areas found
                </td>
              </tr>
            ) : (
              filteredAreas.map((area) => {
                const locations = area.locations || []
                const activeAssignments = area.chw_area_assignments?.filter((a: any) => a.is_active) || []
                
                return (
                  <tr key={area.id} className="hover:bg-gray-50">
                    <td className="px-4 py-3">
                      <div className="font-medium text-text-primary">{area.name}</div>
                      {area.description && (
                        <div className="text-sm text-text-secondary mt-1">{area.description}</div>
                      )}
                    </td>
                    <td className="px-4 py-3">
                      <div className="flex items-center gap-2">
                        <MapPin className="w-4 h-4 text-text-muted" />
                        <span className="text-sm text-text-primary">
                          {locations.length} {locations.length === 1 ? 'location' : 'locations'}
                        </span>
                      </div>
                      {locations.length > 0 && (
                        <div className="text-xs text-text-secondary mt-1">
                          {locations[0].division}, {locations[0].district}
                        </div>
                      )}
                    </td>
                    <td className="px-4 py-3">
                      <span className="text-sm text-text-primary">
                        {area.population ? area.population.toLocaleString() : 'N/A'}
                      </span>
                    </td>
                    <td className="px-4 py-3">
                      <div className="flex items-center gap-2">
                        <Users className="w-4 h-4 text-text-muted" />
                        <span className="text-sm text-text-primary">
                          {activeAssignments.length} CHW{activeAssignments.length !== 1 ? 's' : ''}
                        </span>
                      </div>
                      {activeAssignments.length === 0 && (
                        <Badge variant="yellow" size="sm" className="mt-1">
                          No CHW assigned
                        </Badge>
                      )}
                    </td>
                    <td className="px-4 py-3">
                      <Badge 
                        variant={area.is_active ? 'green' : 'gray'}
                        size="sm"
                      >
                        {area.is_active ? 'Active' : 'Inactive'}
                      </Badge>
                    </td>
                    <td className="px-4 py-3">
                      <div className="flex items-center justify-end gap-2">
                        <button
                          onClick={() => setViewingArea(area)}
                          className="p-2 text-text-secondary hover:text-primary hover:bg-primary-50 rounded-lg transition-colors"
                          title="View Details"
                        >
                          <Eye className="w-4 h-4" />
                        </button>
                        <button
                          onClick={() => setAssigningCHW(area)}
                          className="p-2 text-text-secondary hover:text-green-600 hover:bg-green-50 rounded-lg transition-colors"
                          title="Assign CHWs"
                        >
                          <Users className="w-4 h-4" />
                        </button>
                        <button
                          onClick={() => setEditingArea(area)}
                          className="p-2 text-text-secondary hover:text-blue-600 hover:bg-blue-50 rounded-lg transition-colors"
                          title="Edit Area"
                        >
                          <Edit className="w-4 h-4" />
                        </button>
                      </div>
                    </td>
                  </tr>
                )
              })
            )}
          </tbody>
        </table>
      </div>

      {/* Dialogs */}
      {viewingArea && (
        <ViewAreaDialog
          area={viewingArea}
          onClose={() => setViewingArea(null)}
        />
      )}

      {editingArea && (
        <EditAreaDialog
          area={editingArea}
          currentUserRole={currentUserRole}
          onClose={() => setEditingArea(null)}
        />
      )}

      {assigningCHW && (
        <AssignCHWDialog
          area={assigningCHW}
          onClose={() => setAssigningCHW(null)}
        />
      )}
    </div>
  )
}
