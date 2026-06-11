'use client'

import { useState } from 'react'
import { useRouter } from 'next/navigation'
import { X, AlertTriangle } from 'lucide-react'
import { applyCHWOverride } from '@/app/dashboard/scans/actions'

interface CHWOverrideDialogProps {
  scanId: string
  childId: string
  childName: string
  currentClass: string
  onClose: () => void
}

const RISK_OPTIONS = [
  { value: 'green', label: 'Normal (Green)', color: 'bg-green-100 text-green-700 border-green-300' },
  { value: 'yellow', label: 'Moderate Risk (Yellow)', color: 'bg-yellow-100 text-yellow-700 border-yellow-300' },
  { value: 'red', label: 'Severe Risk (Red)', color: 'bg-red-100 text-red-700 border-red-300' },
] as const

export default function CHWOverrideDialog({
  scanId, childId, childName, currentClass, onClose
}: CHWOverrideDialogProps) {
  const router = useRouter()
  const [selected, setSelected] = useState<'green' | 'yellow' | 'red'>(
    (currentClass as 'green' | 'yellow' | 'red') || 'green'
  )
  const [reason, setReason] = useState('')
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState<string | null>(null)

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    if (!reason.trim()) { setError('Please provide a reason for the override.'); return }
    setLoading(true)
    setError(null)
    const result = await applyCHWOverride(childId, scanId, selected, reason)
    setLoading(false)
    if (result.error) {
      setError(result.error)
    } else {
      router.refresh()
      onClose()
    }
  }

  return (
    <div className="fixed inset-0 bg-black/50 flex items-center justify-center z-50 p-4">
      <div className="bg-white rounded-xl shadow-xl w-full max-w-md">
        <div className="flex items-center justify-between p-5 border-b border-gray-100">
          <div className="flex items-center gap-2">
            <AlertTriangle className="w-5 h-5 text-amber-500" />
            <h2 className="font-bold text-gray-800">Override AI Result</h2>
          </div>
          <button onClick={onClose} className="text-gray-400 hover:text-gray-600"><X className="w-5 h-5" /></button>
        </div>

        <form onSubmit={handleSubmit} className="p-5 space-y-4">
          <p className="text-sm text-gray-600">
            Correcting the AI assessment for <strong>{childName}</strong>.
            The current AI class is <span className="font-semibold capitalize">{currentClass}</span>.
          </p>

          {error && (
            <div className="p-3 bg-red-50 border border-red-200 rounded-lg text-red-700 text-sm">{error}</div>
          )}

          <div className="space-y-2">
            <label className="block text-sm font-medium text-gray-700">Correct Classification</label>
            <div className="grid grid-cols-3 gap-2">
              {RISK_OPTIONS.map(opt => (
                <button
                  key={opt.value}
                  type="button"
                  onClick={() => setSelected(opt.value)}
                  className={`px-3 py-2 rounded-lg border-2 text-xs font-semibold transition-all ${
                    selected === opt.value ? opt.color + ' border-current' : 'border-gray-200 text-gray-500 hover:border-gray-300'
                  }`}
                >
                  {opt.label}
                </button>
              ))}
            </div>
          </div>

          <div>
            <label className="block text-sm font-medium text-gray-700 mb-1">
              Reason for Override <span className="text-red-500">*</span>
            </label>
            <textarea
              value={reason}
              onChange={e => setReason(e.target.value)}
              rows={3}
              placeholder="Clinical observations, physical examination findings, etc."
              className="w-full border border-gray-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-primary resize-none"
            />
          </div>

          <div className="flex gap-3 pt-2">
            <button type="button" onClick={onClose} className="flex-1 btn-secondary" disabled={loading}>
              Cancel
            </button>
            <button type="submit" className="flex-1 btn-primary" disabled={loading}>
              {loading ? 'Saving...' : 'Apply Override'}
            </button>
          </div>
        </form>
      </div>
    </div>
  )
}
