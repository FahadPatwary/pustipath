'use client'

import { X, MapPin, Users, Building2, Calendar } from 'lucide-react'
import { Badge } from '@/components/ui'

interface AreaAssignment {
  id: string
  chw_id: string
  is_active: boolean
  chw?: { id: string; full_name: string; phone_number?: string }
}

interface AreaRecord {
  id: string
  name: string
  description?: string
  population?: number
  is_active: boolean
  created_at?: string
  locations?: { division?: string; district?: string; upazila?: string }[]
  chw_area_assignments?: AreaAssignment[]
}

interface ViewAreaDialogProps {
  area: AreaRecord
  onClose: () => void
}

export default function ViewAreaDialog({ area, onClose }: ViewAreaDialogProps) {
  const locations = area.locations || []
  const activeAssignments = area.chw_area_assignments?.filter(a => a.is_active) || []

  return (
    <div className="fixed inset-0 bg-black/50 flex items-center justify-center z-50 p-4">
      <div className="bg-white rounded-lg shadow-xl max-w-3xl w-full max-h-[90vh] overflow-y-auto">
        {/* Header */}
        <div className="flex items-center justify-between p-6 border-b border-[var(--border-light)] sticky top-0 bg-white z-10">
          <div>
            <h2 className="text-xl font-bold text-text-primary">{area.name}</h2>
            <p className="text-sm text-text-secondary mt-1">Area Details</p>
          </div>
          <button
            onClick={onClose}
            className="text-text-muted hover:text-text-primary"
          >
            <X className="w-5 h-5" />
          </button>
        </div>

        {/* Content */}
        <div className="p-6 space-y-6">
          {/* Basic Info */}
          <div className="space-y-4">
            <h3 className="font-semibold text-text-primary flex items-center gap-2">
              <Building2 className="w-5 h-5" />
              Basic Information
            </h3>
            
            <div className="grid grid-cols-2 gap-4">
              <div>
                <div className="text-sm text-text-secondary">Area Name</div>
                <div className="font-medium text-text-primary mt-1">{area.name}</div>
              </div>
              
              <div>
                <div className="text-sm text-text-secondary">Status</div>
                <div className="mt-1">
                  <Badge variant={area.is_active ? 'green' : 'gray'} size="sm">
                    {area.is_active ? 'Active' : 'Inactive'}
                  </Badge>
                </div>
              </div>

              {area.population && (
                <div>
                  <div className="text-sm text-text-secondary">Population</div>
                  <div className="font-medium text-text-primary mt-1">
                    {area.population.toLocaleString()}
                  </div>
                </div>
              )}

              <div>
                <div className="text-sm text-text-secondary">Created</div>
                <div className="font-medium text-text-primary mt-1">
                  {new Date(area.created_at).toLocaleDateString()}
                </div>
              </div>
            </div>

            {area.description && (
              <div>
                <div className="text-sm text-text-secondary">Description</div>
                <div className="text-text-primary mt-1">{area.description}</div>
              </div>
            )}
          </div>

          {/* Locations */}
          <div className="space-y-4">
            <h3 className="font-semibold text-text-primary flex items-center gap-2">
              <MapPin className="w-5 h-5" />
              Locations ({locations.length})
            </h3>
            
            {locations.length === 0 ? (
              <div className="text-center py-4 text-text-secondary">
                No locations added
              </div>
            ) : (
              <div className="space-y-2">
                {locations.map((location: any, index: number) => (
                  <div
                    key={index}
                    className="p-4 bg-gray-50 rounded-lg"
                  >
                    <div className="flex items-start gap-3">
                      <MapPin className="w-4 h-4 text-primary mt-1" />
                      <div className="flex-1">
                        <div className="font-medium text-text-primary">
                          {location.division} → {location.district} → {location.upazila}
                        </div>
                        <div className="text-sm text-text-secondary mt-1">
                          {location.divisionBn} → {location.districtBn}
                        </div>
                      </div>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </div>

          {/* Assigned CHWs */}
          <div className="space-y-4">
            <h3 className="font-semibold text-text-primary flex items-center gap-2">
              <Users className="w-5 h-5" />
              Assigned CHWs ({activeAssignments.length})
            </h3>
            
            {activeAssignments.length === 0 ? (
              <div className="text-center py-4 text-text-secondary">
                No CHWs assigned
              </div>
            ) : (
              <div className="space-y-2">
                {activeAssignments.map((assignment: any) => (
                  <div
                    key={assignment.id}
                    className="p-4 bg-gray-50 rounded-lg"
                  >
                    <div className="flex items-start gap-3">
                      <div className="w-10 h-10 bg-primary-100 rounded-full flex items-center justify-center">
                        <Users className="w-5 h-5 text-primary" />
                      </div>
                      <div className="flex-1">
                        <div className="font-medium text-text-primary">
                          {assignment.chw?.full_name}
                        </div>
                        <div className="text-sm text-text-secondary mt-1">
                          {assignment.chw?.phone_number && (
                            <div>{assignment.chw.phone_number}</div>
                          )}
                          {assignment.chw?.email && (
                            <div>{assignment.chw.email}</div>
                          )}
                        </div>
                        <div className="text-xs text-text-secondary mt-2 flex items-center gap-1">
                          <Calendar className="w-3 h-3" />
                          Assigned {new Date(assignment.assigned_at).toLocaleDateString()}
                        </div>
                      </div>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </div>
        </div>

        {/* Footer */}
        <div className="flex items-center justify-end gap-3 p-6 border-t border-[var(--border-light)]">
          <button
            onClick={onClose}
            className="btn-secondary"
          >
            Close
          </button>
        </div>
      </div>
    </div>
  )
}
