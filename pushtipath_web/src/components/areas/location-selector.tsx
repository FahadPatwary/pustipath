'use client'

import { useState, useEffect, useCallback } from 'react'
import {
  getDivisions,
  getDistrictsByDivision,
  getUpazilasByDistrict,
  getUnionsByUpazila,
  type Division,
  type District,
  type Upazila,
  type Union,
} from '@/lib/api/bangladesh-locations'

interface LocationSelectorProps {
  onLocationChange: (location: {
    division?: string
    district?: string
    upazila?: string
    union?: string
  }) => void
  initialValues?: {
    division?: string
    district?: string
    upazila?: string
    union?: string
  }
  required?: boolean
}

export default function LocationSelector({
  onLocationChange,
  initialValues,
  required = false,
}: LocationSelectorProps) {
  const [divisions, setDivisions] = useState<Division[]>([])
  const [districts, setDistricts] = useState<District[]>([])
  const [upazilas, setUpazilas] = useState<Upazila[]>([])
  const [unions, setUnions] = useState<Union[]>([])

  const [selectedDivision, setSelectedDivision] = useState(initialValues?.division || '')
  const [selectedDistrict, setSelectedDistrict] = useState(initialValues?.district || '')
  const [selectedUpazila, setSelectedUpazila] = useState(initialValues?.upazila || '')
  const [selectedUnion, setSelectedUnion] = useState(initialValues?.union || '')

  const [loading, setLoading] = useState({
    divisions: false,
    districts: false,
    upazilas: false,
    unions: false,
  })

  // Load divisions on mount
  useEffect(() => {
    const loadDivisions = async () => {
      setLoading(prev => ({ ...prev, divisions: true }))
      const data = await getDivisions()
      setDivisions(data)
      setLoading(prev => ({ ...prev, divisions: false }))
    }
    loadDivisions()
  }, [])

  // Load districts when division changes
  useEffect(() => {
    if (selectedDivision) {
      const loadDistricts = async () => {
        setLoading(prev => ({ ...prev, districts: true }))
        const data = await getDistrictsByDivision(selectedDivision)
        setDistricts(data)
        setLoading(prev => ({ ...prev, districts: false }))
      }
      loadDistricts()
    } else {
      setDistricts([])
      setSelectedDistrict('')
    }
  }, [selectedDivision])

  // Load upazilas when district changes
  useEffect(() => {
    if (selectedDistrict) {
      const loadUpazilas = async () => {
        setLoading(prev => ({ ...prev, upazilas: true }))
        const data = await getUpazilasByDistrict(selectedDistrict)
        setUpazilas(data)
        setLoading(prev => ({ ...prev, upazilas: false }))
      }
      loadUpazilas()
    } else {
      setUpazilas([])
      setSelectedUpazila('')
    }
  }, [selectedDistrict])

  // Load unions when upazila changes
  useEffect(() => {
    if (selectedUpazila) {
      const loadUnions = async () => {
        setLoading(prev => ({ ...prev, unions: true }))
        const data = await getUnionsByUpazila(selectedUpazila)
        setUnions(data)
        setLoading(prev => ({ ...prev, unions: false }))
      }
      loadUnions()
    } else {
      setUnions([])
      setSelectedUnion('')
    }
  }, [selectedUpazila])

  // Notify parent of changes
  useEffect(() => {
    onLocationChange({
      division: selectedDivision || undefined,
      district: selectedDistrict || undefined,
      upazila: selectedUpazila || undefined,
      union: selectedUnion || undefined,
    })
  }, [selectedDivision, selectedDistrict, selectedUpazila, selectedUnion, onLocationChange])

  const handleDivisionChange = useCallback((value: string) => {
    setSelectedDivision(value)
    setSelectedDistrict('')
    setSelectedUpazila('')
    setSelectedUnion('')
    setDistricts([])
    setUpazilas([])
    setUnions([])
  }, [])

  const handleDistrictChange = useCallback((value: string) => {
    setSelectedDistrict(value)
    setSelectedUpazila('')
    setSelectedUnion('')
    setUpazilas([])
    setUnions([])
  }, [])

  const handleUpazilaChange = useCallback((value: string) => {
    setSelectedUpazila(value)
    setSelectedUnion('')
    setUnions([])
  }, [])

  return (
    <div className="space-y-4">
      {/* Division */}
      <div>
        <label className="block text-sm font-medium text-text-primary mb-2">
          Division {required && <span className="text-risk-red">*</span>}
        </label>
        <select
          value={selectedDivision}
          onChange={(e) => handleDivisionChange(e.target.value)}
          disabled={loading.divisions}
          required={required}
          className="input-field w-full"
        >
          <option value="">
            {loading.divisions ? 'Loading divisions...' : 'Select Division'}
          </option>
          {divisions.map((division) => (
            <option key={division.id} value={division.id}>
              {division.name} ({division.bn_name})
            </option>
          ))}
        </select>
      </div>

      {/* District */}
      <div>
        <label className="block text-sm font-medium text-text-primary mb-2">
          District {required && <span className="text-risk-red">*</span>}
        </label>
        <select
          value={selectedDistrict}
          onChange={(e) => handleDistrictChange(e.target.value)}
          disabled={!selectedDivision || loading.districts}
          required={required}
          className="input-field w-full"
        >
          <option value="">
            {loading.districts ? 'Loading districts...' : 'Select District'}
          </option>
          {districts.map((district) => (
            <option key={district.id} value={district.id}>
              {district.name} ({district.bn_name})
            </option>
          ))}
        </select>
      </div>

      {/* Upazila */}
      <div>
        <label className="block text-sm font-medium text-text-primary mb-2">
          Upazila/Thana
        </label>
        <select
          value={selectedUpazila}
          onChange={(e) => handleUpazilaChange(e.target.value)}
          disabled={!selectedDistrict || loading.upazilas}
          className="input-field w-full"
        >
          <option value="">
            {loading.upazilas ? 'Loading upazilas...' : 'Select Upazila (Optional)'}
          </option>
          {upazilas.map((upazila) => (
            <option key={upazila.id} value={upazila.id}>
              {upazila.name} ({upazila.bn_name})
            </option>
          ))}
        </select>
      </div>

      {/* Union */}
      <div>
        <label className="block text-sm font-medium text-text-primary mb-2">
          Union/Ward
        </label>
        <select
          value={selectedUnion}
          onChange={(e) => setSelectedUnion(e.target.value)}
          disabled={!selectedUpazila || loading.unions}
          className="input-field w-full"
        >
          <option value="">
            {loading.unions ? 'Loading unions...' : 'Select Union (Optional)'}
          </option>
          {unions.map((union) => (
            <option key={union.id} value={union.id}>
              {union.name} ({union.bn_name})
            </option>
          ))}
        </select>
      </div>
    </div>
  )
}
