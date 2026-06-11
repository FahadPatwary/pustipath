'use client'

import { useState } from 'react'
import { useRouter } from 'next/navigation'
import { ClipboardList, X } from 'lucide-react'
import { assignVolunteerTask } from '@/app/dashboard/volunteers/actions'

function todayPlus(days: number): string {
  const d = new Date()
  d.setDate(d.getDate() + days)
  return d.toISOString().slice(0, 10)
}

interface Props {
  volunteerId: string
  volunteerName: string
  /** Visual style: compact table button or full-width block. */
  variant?: 'compact' | 'block'
  disabled?: boolean
}

export default function AssignTaskButton({
  volunteerId,
  volunteerName,
  variant = 'compact',
  disabled = false,
}: Props) {
  const router = useRouter()
  const [open, setOpen] = useState(false)
  const [title, setTitle] = useState('')
  const [description, setDescription] = useState('')
  const [dueDate, setDueDate] = useState(todayPlus(3))
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState<string | null>(null)

  const reset = () => {
    setTitle('')
    setDescription('')
    setDueDate(todayPlus(3))
    setError(null)
  }

  const submit = async () => {
    if (!title.trim()) { setError('Task title is required'); return }
    setBusy(true)
    setError(null)
    try {
      const res = await assignVolunteerTask({ volunteerId, title, description, dueDate })
      if (res.error) {
        setError(res.error)
      } else {
        setOpen(false)
        reset()
        router.refresh()
      }
    } catch {
      setError('Failed to assign task. Please try again.')
    } finally {
      setBusy(false)
    }
  }

  return (
    <>
      <button
        onClick={() => { reset(); setOpen(true) }}
        disabled={disabled}
        className={
          variant === 'block'
            ? 'inline-flex items-center gap-2 px-4 py-2 rounded-lg bg-primary text-white text-sm font-medium hover:bg-primary-dark disabled:opacity-50'
            : 'inline-flex items-center gap-1 px-3 py-1.5 rounded-lg bg-primary text-white text-xs font-medium hover:bg-primary-dark disabled:opacity-50'
        }
      >
        <ClipboardList className={variant === 'block' ? 'w-4 h-4' : 'w-3.5 h-3.5'} />
        Assign Task
      </button>

      {open && (
        <div className="fixed inset-0 bg-black/50 flex items-center justify-center z-50 p-4">
          <div className="bg-white rounded-lg shadow-xl max-w-md w-full">
            <div className="flex items-center justify-between p-6 border-b border-[var(--border-light)]">
              <div>
                <h2 className="text-lg font-bold text-text-primary">Assign Task</h2>
                <p className="text-sm text-text-secondary mt-1">to {volunteerName}</p>
              </div>
              <button onClick={() => setOpen(false)} className="text-text-muted hover:text-text-primary">
                <X className="w-5 h-5" />
              </button>
            </div>

            <div className="p-6 space-y-4">
              {error && (
                <div className="p-3 bg-red-50 border border-red-200 rounded-lg text-red-800 text-sm">
                  {error}
                </div>
              )}
              <div>
                <label className="block text-sm font-medium text-text-primary mb-1">Title</label>
                <input
                  type="text"
                  value={title}
                  onChange={e => setTitle(e.target.value)}
                  placeholder="e.g. Deliver RUTF to Rahim's family"
                  className="input w-full"
                />
              </div>
              <div>
                <label className="block text-sm font-medium text-text-primary mb-1">Description</label>
                <textarea
                  value={description}
                  onChange={e => setDescription(e.target.value)}
                  placeholder="Details, location, instructions…"
                  rows={3}
                  className="input w-full resize-none"
                />
              </div>
              <div>
                <label className="block text-sm font-medium text-text-primary mb-1">Due date</label>
                <input
                  type="date"
                  value={dueDate}
                  onChange={e => setDueDate(e.target.value)}
                  className="input w-full"
                />
              </div>
            </div>

            <div className="flex items-center justify-end gap-3 p-6 pt-0">
              <button onClick={() => setOpen(false)} className="btn-secondary" disabled={busy}>
                Cancel
              </button>
              <button onClick={submit} className="btn-primary" disabled={busy}>
                {busy ? 'Assigning…' : 'Assign Task'}
              </button>
            </div>
          </div>
        </div>
      )}
    </>
  )
}
