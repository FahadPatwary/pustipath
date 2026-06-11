'use client'

import { useState, useEffect } from 'react'
import { useRouter } from 'next/navigation'
import { X, Plus, Trash2, MapPin } from 'lucide-react'
import type { UserRole } from '@/lib/auth/permissions'
import { getDivisions, getDistricts, type Division, type District } from '@/lib/api/bangladesh-geo'
import { updateArea } from '@/app/dashboard/areas/actions'

interface Location {
  id: string
  division: string
  divisionBn: string
  district: string
  districtBn: string
  upazila: string
}

interface AreaRecord {
  id: string
  name: string
  description?: string
  population?: number
  is_active: boolean
  locations?: { id?: string; division: string; district: string; upazila?: string }[]
}

interface EditAreaDialogProps {
  area: AreaRecord
  currentUserRole: UserRole
  onClose: () => void
}

export default function EditAreaDialog({ area, currentUserRole, onClose }: EditAreaDialogProps) {
  const router = useRouter()
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [success, setSuccess] = useState(false)

  // Form state
  const [name, setName] = useState(area.name || '')
  const [description, setDescription] = useState(area.description || '')
  const [population, setPopulation] = useState(area.population?.toString() || '')
  const [isActive, setIsActive] = useState(area.is_active)
  const [locations, setLocations] = useState<Location[]>(
    (area.locations || []).map((loc: any, index: number) => ({
      ...loc,
      id: loc.id || `existing-${index}`
    }))
  )

  // Location selector state
  const [divisions, setDivisions] = useState<Division[]>([])
  const [selectedDivision, setSelectedDivision] = useState('')
  const [districts, setDistricts] = useState<District[]>([])
  const [selectedDistrict, setSelectedDistrict] = useState('')
  const [upazilas, setUpazilas] = useState<string[]>([])
  const [selectedUpazila, setSelectedUpazila] = useState('')

  // Load divisions on mount
  useEffect(() => {
    loadDivisions()
  }, [])

  const loadDivisions = async () => {
    const data = await getDivisions()
    setDivisions(data)
  }

  const handleDivisionChange = async (divisionName: string) => {
    setSelectedDivision(divisionName)
    setSelectedDistrict('')
    setSelectedUpazila('')
    setDistricts([])
    setUpazilas([])

    if (divisionName) {
      const data = await getDistricts(divisionName)
      setDistricts(data)
    }
  }

  const handleDistrictChange = (districtName: string) => {
    setSelectedDistrict(districtName)
    setSelectedUpazila('')
    setUpazilas([])

    if (districtName) {
      const district = districts.find(d => d.district === districtName)
      if (district) {
        setUpazilas(district.upazilla)
      }
    }
  }

  const addLocation = () => {
    if (!selectedDivision || !selectedDistrict || !selectedUpazila) {
      setError('Please select division, district, and upazila')
      return
    }

    // Check if location already added
    const exists = locations.some(
      loc => loc.division === selectedDivision && 
             loc.district === selectedDistrict && 
             loc.upazila === selectedUpazila
    )

    if (exists) {
      setError('This location is already added')
      return
    }

    const division = divisions.find(d => d.division === selectedDivision)
    const district = districts.find(d => d.district === selectedDistrict)

    const newLocation: Location = {
      id: `${Date.now()}-${Math.random()}`,
      division: selectedDivision,
      divisionBn: division?.divisionbn || '',
      district: selectedDistrict,
      districtBn: district?.districtbn || '',
      upazila: selectedUpazila,
    }

    setLocations([...locations, newLocation])
    setError(null)

    // Reset selectors
    setSelectedDivision('')
    setSelectedDistrict('')
    setSelectedUpazila('')
    setDistricts([])
    setUpazilas([])
  }

  const removeLocation = (id: string) => {
    setLocations(locations.filter(loc => loc.id !== id))
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    setLoading(true)
    setError(null)

    if (locations.length === 0) {
      setError('Please add at least one location')
      setLoading(false)
      return
    }

    try {
      const formData = new FormData()
      formData.append('area_id', area.id)
      formData.append('name', name)
      formData.append('description', description)
      formData.append('population', population)
      formData.append('is_active', isActive.toString())
      formData.append('locations', JSON.stringify(locations))

      const result = await updateArea(formData)

      if (result.error) {
        setError(result.error)
      } else {
        setSuccess(true)
        setTimeout(() => {
          router.refresh(); onClose()
        }, 1500)
      }
    } catch (err) {
      setError('Failed to update area. Please try again.')
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="fixed inset-0 bg-black/50 flex items-center justify-center z-50 p-4">
      <div className="bg-white rounded-lg shadow-xl max-w-4xl w-full max-h-[90vh] overflow-y-auto">
        {/* Header */}
        <div className="flex items-center justify-between p-6 border-b border-[var(--border-light)] sticky top-0 bg-white z-10">
          <div>
            <h2 className="text-xl font-bold text-text-primary">Edit Area</h2>
            <p className="text-sm text-text-secondary mt-1">
              Update area information and locations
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
              ✅ Area updated successfully! Refreshing...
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
                Area Name *
              </label>
              <input
                type="text"
                value={name}
                onChange={(e) => setName(e.target.value)}
                required
                className="input w-full"
              />
            </div>

            <div>
              <label className="block text-sm font-medium text-text-primary mb-1">
                Description
              </label>
              <textarea
                value={description}
                onChange={(e) => setDescription(e.target.value)}
                className="input w-full"
                rows={3}
              />
            </div>

            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-medium text-text-primary mb-1">
                  Estimated Population
                </label>
                <input
                  type="number"
                  value={population}
                  onChange={(e) => setPopulation(e.target.value)}
                  className="input w-full"
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-text-primary mb-1">
                  Status
                </label>
                <select
                  value={isActive.toString()}
                  onChange={(e) => setIsActive(e.target.value === 'true')}
                  className="input w-full"
                >
                  <option value="true">Active</option>
                  <option value="false">Inactive</option>
                </select>
              </div>
            </div>
          </div>

          {/* Location Selector */}
          <div className="space-y-4">
            <h3 className="font-semibold text-text-primary">Add More Locations</h3>

            <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
              <div>
                <select
                  value={selectedDivision}
                  onChange={(e) => handleDivisionChange(e.target.value)}
                  className="input w-full"
                >
                  <option value="">Select Division</option>
                  {divisions.map(div => (
                    <option key={div._id} value={div.division}>
                      {div.division}
                    </option>
                  ))}
                </select>
              </div>

              <div>
                <select
                  value={selectedDistrict}
                  onChange={(e) => handleDistrictChange(e.target.value)}
                  className="input w-full"
                  disabled={!selectedDivision}
                >
                  <option value="">Select District</option>
                  {districts.map(dist => (
                    <option key={dist._id} value={dist.district}>
                      {dist.district}
                    </option>
                  ))}
                </select>
              </div>

              <div>
                <select
                  value={selectedUpazila}
                  onChange={(e) => setSelectedUpazila(e.target.value)}
                  className="input w-full"
                  disabled={!selectedDistrict}
                >
                  <option value="">Select Upazila</option>
                  {upazilas.map(upazila => (
                    <option key={upazila} value={upazila}>
                      {upazila}
                    </option>
                  ))}
                </select>
              </div>

              <div>
                <button
                  type="button"
                  onClick={addLocation}
                  className="btn-primary w-full flex items-center justify-center gap-2"
                  disabled={!selectedDivision || !selectedDistrict || !selectedUpazila}
                >
                  <Plus className="w-4 h-4" />
                  Add
                </button>
              </div>
            </div>
          </div>

          {/* Current Locations */}
          {locations.length > 0 && (
            <div className="space-y-4">
              <h3 className="font-semibold text-text-primary">
                Locations ({locations.length})
              </h3>
              <div className="space-y-2">
                {locations.map(location => (
                  <div
                    key={location.id}
                    className="flex items-center justify-between p-3 bg-gray-50 rounded-lg"
                  >
                    <div className="flex items-center gap-3">
                      <MapPin className="w-4 h-4 text-primary" />
                      <div>
                        <div className="text-sm font-medium text-text-primary">
                          {location.division} → {location.district} → {location.upazila}
                        </div>
                      </div>
                    </div>
                    <button
                      type="button"
                      onClick={() => removeLocation(location.id)}
                      className="p-2 text-red-600 hover:bg-red-50 rounded-lg transition-colors"
                    >
                      <Trash2 className="w-4 h-4" />
                    </button>
                  </div>
                ))}
              </div>
            </div>
          )}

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
              disabled={loading || locations.length === 0}
            >
              {loading ? 'Saving...' : 'Save Changes'}
            </button>
          </div>
        </form>
      </div>
    </div>
  )
}
