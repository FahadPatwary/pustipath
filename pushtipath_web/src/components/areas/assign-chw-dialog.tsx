'use client'

import { useState, useEffect } from 'react'
import { useRouter } from 'next/navigation'
import { X, Users, Check } from 'lucide-react'
import { collection, query, where, getDocs } from 'firebase/firestore'
import { clientDb } from '@/lib/firebase/client'
import { assignCHWsToArea } from '@/app/dashboard/areas/actions'

interface CHW {
  id: string
  full_name: string
  phone_number?: string
  email?: string
  division?: string
  district?: string
}

interface AssignCHWDialogProps {
  area: { id: string; name: string }
  onClose: () => void
}

export default function AssignCHWDialog({ area, onClose }: AssignCHWDialogProps) {
  const router = useRouter()
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [success, setSuccess] = useState(false)
  const [chws, setChws] = useState<CHW[]>([])
  const [selectedCHWs, setSelectedCHWs] = useState<string[]>([])
  const [searchTerm, setSearchTerm] = useState('')

  useEffect(() => {
    loadCHWs()
    loadCurrentAssignments()
  }, [])

  const loadCHWs = async () => {
    try {
      // Query by role only (no extra where/orderBy → no composite index).
      // Active + approval filtering is done client-side below because the
      // active flag is written as `isActive` (web) OR `is_active` (Flutter),
      // and only approved CHWs (verification_status === 'verified') may be
      // assigned to an area.
      const q = query(
        collection(clientDb, 'users'),
        where('role', '==', 'chw'),
      )
      const snap = await getDocs(q)
      const list = snap.docs
        .map(d => {
          const data = d.data()
          const isActive = (data.isActive ?? data.is_active ?? true) !== false
          const verified = data.verification_status === 'verified'
          return {
            id: d.id,
            full_name: (data.fullName ?? data.full_name ?? '') as string,
            phone_number: (data.phoneNumber ?? data.phone_number) as string | undefined,
            email: data.email as string | undefined,
            division: (data.division ?? data.divisionId) as string | undefined,
            district: (data.district ?? data.districtId) as string | undefined,
            _isActive: isActive,
            _verified: verified,
          }
        })
        .filter(c => c._isActive && c._verified)
        .map(({ _isActive, _verified, ...chw }) => chw)
      list.sort((a, b) => a.full_name.localeCompare(b.full_name))
      setChws(list)
    } catch (err) {
      console.error('Failed to load CHWs:', err)
      setError('Failed to load CHWs. Please try again.')
    }
  }

  const loadCurrentAssignments = async () => {
    try {
      const q = query(
        collection(clientDb, 'chw_area_assignments'),
        where('area_id', '==', area.id),
        where('is_active', '==', true)
      )
      const snap = await getDocs(q)
      setSelectedCHWs(snap.docs.map(d => d.data().chw_id as string))
    } catch (err) {
      console.error('Failed to load current assignments:', err)
    }
  }

  const toggleCHW = (chwId: string) => {
    setSelectedCHWs(prev =>
      prev.includes(chwId) ? prev.filter(id => id !== chwId) : [...prev, chwId]
    )
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    setLoading(true)
    setError(null)

    try {
      const result = await assignCHWsToArea(area.id, selectedCHWs)
      if (result.error) {
        setError(result.error)
      } else {
        setSuccess(true)
        setTimeout(() => { router.refresh(); onClose() }, 1000)
      }
    } catch {
      setError('Failed to assign CHWs. Please try again.')
    } finally {
      setLoading(false)
    }
  }

  const filteredCHWs = chws.filter(chw =>
    chw.full_name.toLowerCase().includes(searchTerm.toLowerCase()) ||
    chw.phone_number?.includes(searchTerm) ||
    chw.email?.toLowerCase().includes(searchTerm.toLowerCase())
  )

  return (
    <div className="fixed inset-0 bg-black/50 flex items-center justify-center z-50 p-4">
      <div className="bg-white rounded-lg shadow-xl max-w-2xl w-full max-h-[90vh] overflow-y-auto">
        <div className="flex items-center justify-between p-6 border-b border-[var(--border-light)] sticky top-0 bg-white z-10">
          <div>
            <h2 className="text-xl font-bold text-text-primary">Assign CHWs</h2>
            <p className="text-sm text-text-secondary mt-1">
              Assign health workers to {area.name}
            </p>
          </div>
          <button onClick={onClose} className="text-text-muted hover:text-text-primary">
            <X className="w-5 h-5" />
          </button>
        </div>

        <form onSubmit={handleSubmit} className="p-6 space-y-6">
          {success && (
            <div className="p-4 bg-green-50 border border-green-200 rounded-lg text-green-800">
              ✅ CHWs assigned successfully! Refreshing...
            </div>
          )}
          {error && (
            <div className="p-4 bg-red-50 border border-red-200 rounded-lg text-red-800">
              {error}
            </div>
          )}

          <div>
            <input
              type="text"
              placeholder="Search CHWs by name, phone, or email..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="input w-full"
            />
          </div>

          <div className="flex items-center gap-2 text-sm text-text-secondary">
            <Users className="w-4 h-4" />
            <span>{selectedCHWs.length} CHW{selectedCHWs.length !== 1 ? 's' : ''} selected</span>
          </div>

          <div className="space-y-2 max-h-96 overflow-y-auto">
            {filteredCHWs.length === 0 ? (
              <div className="text-center py-8 text-text-secondary">No CHWs found</div>
            ) : (
              filteredCHWs.map(chw => {
                const isSelected = selectedCHWs.includes(chw.id)
                return (
                  <div
                    key={chw.id}
                    onClick={() => toggleCHW(chw.id)}
                    className={`p-4 rounded-lg border-2 cursor-pointer transition-all ${
                      isSelected
                        ? 'border-primary bg-primary-50'
                        : 'border-gray-200 hover:border-gray-300 bg-white'
                    }`}
                  >
                    <div className="flex items-center justify-between">
                      <div className="flex-1">
                        <div className="font-medium text-text-primary">{chw.full_name}</div>
                        <div className="text-sm text-text-secondary mt-1">
                          {chw.phone_number && <div>{chw.phone_number}</div>}
                          {chw.email && <div>{chw.email}</div>}
                          {chw.division && chw.district && (
                            <div className="text-xs mt-1">{chw.division}, {chw.district}</div>
                          )}
                        </div>
                      </div>
                      {isSelected && (
                        <div className="w-6 h-6 bg-primary rounded-full flex items-center justify-center">
                          <Check className="w-4 h-4 text-white" />
                        </div>
                      )}
                    </div>
                  </div>
                )
              })
            )}
          </div>

          <div className="flex items-center justify-end gap-3 pt-4 border-t border-[var(--border-light)]">
            <button type="button" onClick={onClose} className="btn-secondary" disabled={loading}>
              Cancel
            </button>
            <button type="submit" className="btn-primary" disabled={loading}>
              {loading ? 'Assigning...' : `Assign ${selectedCHWs.length} CHW${selectedCHWs.length !== 1 ? 's' : ''}`}
            </button>
          </div>
        </form>
      </div>
    </div>
  )
}
