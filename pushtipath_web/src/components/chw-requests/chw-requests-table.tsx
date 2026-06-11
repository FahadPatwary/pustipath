'use client'

import { useState } from 'react'
import { useRouter } from 'next/navigation'
import { Check, X, Clock, ShieldCheck, ShieldX } from 'lucide-react'
import { approveCHW, rejectCHW } from '@/app/dashboard/chw-requests/actions'

export interface ChwRequest {
  id: string
  full_name: string
  phone_number?: string
  email?: string
  division?: string
  district?: string
  upazila?: string
  nid_number?: string
  status: 'pending' | 'verified' | 'rejected'
  rejection_reason?: string
  created_at?: string
  verified_at?: string
}

function StatusBadge({ status }: { status: ChwRequest['status'] }) {
  const map = {
    pending: { label: 'Pending', cls: 'bg-amber-100 text-amber-800', Icon: Clock },
    verified: { label: 'Approved', cls: 'bg-green-100 text-green-800', Icon: ShieldCheck },
    rejected: { label: 'Rejected', cls: 'bg-red-100 text-red-800', Icon: ShieldX },
  }[status]
  const { label, cls, Icon } = map
  return (
    <span className={`inline-flex items-center gap-1 px-2.5 py-1 rounded-full text-xs font-medium ${cls}`}>
      <Icon className="w-3.5 h-3.5" />
      {label}
    </span>
  )
}

function fmtDate(iso?: string): string {
  if (!iso) return '—'
  const d = new Date(iso)
  return Number.isNaN(d.getTime()) ? '—' : d.toLocaleDateString()
}

export default function ChwRequestsTable({ chws }: { chws: ChwRequest[] }) {
  const router = useRouter()
  const [busyId, setBusyId] = useState<string | null>(null)
  const [error, setError] = useState<string | null>(null)
  const [rejectTarget, setRejectTarget] = useState<ChwRequest | null>(null)
  const [rejectReason, setRejectReason] = useState('')

  const handleApprove = async (chw: ChwRequest) => {
    setError(null)
    setBusyId(chw.id)
    try {
      const res = await approveCHW(chw.id)
      if (res.error) setError(res.error)
      else router.refresh()
    } catch {
      setError('Failed to approve CHW. Please try again.')
    } finally {
      setBusyId(null)
    }
  }

  const handleReject = async () => {
    if (!rejectTarget) return
    setError(null)
    setBusyId(rejectTarget.id)
    try {
      const res = await rejectCHW(rejectTarget.id, rejectReason)
      if (res.error) {
        setError(res.error)
      } else {
        setRejectTarget(null)
        setRejectReason('')
        router.refresh()
      }
    } catch {
      setError('Failed to reject CHW. Please try again.')
    } finally {
      setBusyId(null)
    }
  }

  if (chws.length === 0) {
    return (
      <div className="card p-10 text-center text-text-secondary">
        No CHW registrations yet.
      </div>
    )
  }

  return (
    <>
      {error && (
        <div className="p-4 bg-red-50 border border-red-200 rounded-lg text-red-800">
          {error}
        </div>
      )}

      <div className="card overflow-x-auto">
        <table className="w-full text-sm">
          <thead>
            <tr className="border-b border-[var(--border-light)] text-left text-text-secondary">
              <th className="px-4 py-3 font-medium">Name</th>
              <th className="px-4 py-3 font-medium">Contact</th>
              <th className="px-4 py-3 font-medium">Location</th>
              <th className="px-4 py-3 font-medium">Registered</th>
              <th className="px-4 py-3 font-medium">Status</th>
              <th className="px-4 py-3 font-medium text-right">Actions</th>
            </tr>
          </thead>
          <tbody>
            {chws.map(chw => (
              <tr key={chw.id} className="border-b border-[var(--border-light)] last:border-0">
                <td className="px-4 py-3">
                  <div className="font-medium text-text-primary">{chw.full_name || '—'}</div>
                  {chw.nid_number && (
                    <div className="text-xs text-text-muted mt-0.5">NID: {chw.nid_number}</div>
                  )}
                </td>
                <td className="px-4 py-3 text-text-secondary">
                  {chw.phone_number && <div>{chw.phone_number}</div>}
                  {chw.email && <div className="text-xs text-text-muted">{chw.email}</div>}
                  {!chw.phone_number && !chw.email && '—'}
                </td>
                <td className="px-4 py-3 text-text-secondary">
                  {[chw.upazila, chw.district, chw.division].filter(Boolean).join(', ') || '—'}
                </td>
                <td className="px-4 py-3 text-text-secondary">{fmtDate(chw.created_at)}</td>
                <td className="px-4 py-3">
                  <StatusBadge status={chw.status} />
                  {chw.status === 'rejected' && chw.rejection_reason && (
                    <div className="text-xs text-text-muted mt-1 max-w-48">
                      {chw.rejection_reason}
                    </div>
                  )}
                </td>
                <td className="px-4 py-3">
                  <div className="flex items-center justify-end gap-2">
                    {chw.status === 'pending' ? (
                      <>
                        <button
                          onClick={() => handleApprove(chw)}
                          disabled={busyId === chw.id}
                          className="inline-flex items-center gap-1 px-3 py-1.5 rounded-lg bg-green-600 text-white text-xs font-medium hover:bg-green-700 disabled:opacity-50"
                        >
                          <Check className="w-3.5 h-3.5" />
                          {busyId === chw.id ? 'Approving…' : 'Approve'}
                        </button>
                        <button
                          onClick={() => { setRejectTarget(chw); setRejectReason(''); setError(null) }}
                          disabled={busyId === chw.id}
                          className="inline-flex items-center gap-1 px-3 py-1.5 rounded-lg border border-red-300 text-red-700 text-xs font-medium hover:bg-red-50 disabled:opacity-50"
                        >
                          <X className="w-3.5 h-3.5" />
                          Reject
                        </button>
                      </>
                    ) : chw.status === 'rejected' ? (
                      <button
                        onClick={() => handleApprove(chw)}
                        disabled={busyId === chw.id}
                        className="inline-flex items-center gap-1 px-3 py-1.5 rounded-lg border border-green-300 text-green-700 text-xs font-medium hover:bg-green-50 disabled:opacity-50"
                      >
                        <Check className="w-3.5 h-3.5" />
                        {busyId === chw.id ? 'Approving…' : 'Approve anyway'}
                      </button>
                    ) : (
                      <span className="text-xs text-text-muted">Verified {fmtDate(chw.verified_at)}</span>
                    )}
                  </div>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {rejectTarget && (
        <div className="fixed inset-0 bg-black/50 flex items-center justify-center z-50 p-4">
          <div className="bg-white rounded-lg shadow-xl max-w-md w-full">
            <div className="p-6 border-b border-[var(--border-light)]">
              <h2 className="text-lg font-bold text-text-primary">Reject CHW Registration</h2>
              <p className="text-sm text-text-secondary mt-1">
                Rejecting <span className="font-medium">{rejectTarget.full_name}</span>. They will be
                notified in the app. You can optionally add a reason.
              </p>
            </div>
            <div className="p-6 space-y-4">
              <textarea
                value={rejectReason}
                onChange={e => setRejectReason(e.target.value)}
                placeholder="Reason for rejection (optional)…"
                rows={3}
                className="input w-full resize-none"
              />
            </div>
            <div className="flex items-center justify-end gap-3 p-6 pt-0">
              <button
                onClick={() => { setRejectTarget(null); setRejectReason('') }}
                className="btn-secondary"
                disabled={busyId === rejectTarget.id}
              >
                Cancel
              </button>
              <button
                onClick={handleReject}
                disabled={busyId === rejectTarget.id}
                className="inline-flex items-center gap-1 px-4 py-2 rounded-lg bg-red-600 text-white text-sm font-medium hover:bg-red-700 disabled:opacity-50"
              >
                {busyId === rejectTarget.id ? 'Rejecting…' : 'Confirm Reject'}
              </button>
            </div>
          </div>
        </div>
      )}
    </>
  )
}
