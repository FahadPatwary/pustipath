import Link from 'next/link'
import { notFound } from 'next/navigation'
import { ArrowLeft, User } from 'lucide-react'
import { requireFeatureAccess } from '@/lib/auth/middleware'
import { adminDb } from '@/lib/firebase/admin'
import AssignTaskButton from '@/components/volunteers/assign-task-button'

function toDate(val: unknown): Date | null {
  if (!val) return null
  if (typeof (val as { toDate?: unknown }).toDate === 'function') {
    return (val as { toDate: () => Date }).toDate()
  }
  const d = new Date(val as string)
  return Number.isNaN(d.getTime()) ? null : d
}

function fmt(d: Date | null): string {
  return d ? d.toLocaleDateString() : '—'
}

type TaskStatus = 'pending' | 'in_progress' | 'completed'

function StatusBadge({ status }: { status: string }) {
  const map: Record<TaskStatus, { label: string; cls: string }> = {
    pending: { label: 'Pending', cls: 'bg-amber-100 text-amber-800' },
    in_progress: { label: 'In progress', cls: 'bg-blue-100 text-blue-800' },
    completed: { label: 'Completed', cls: 'bg-green-100 text-green-800' },
  }
  const s = (['pending', 'in_progress', 'completed'].includes(status) ? status : 'pending') as TaskStatus
  const { label, cls } = map[s]
  return <span className={`inline-flex px-2.5 py-1 rounded-full text-xs font-medium ${cls}`}>{label}</span>
}

export default async function VolunteerDetailPage({
  params,
}: {
  params: Promise<{ id: string }>
}) {
  await requireFeatureAccess('volunteers')
  const { id } = await params
  const db = adminDb()

  const snap = await db.collection('users').doc(id).get()
  const data = snap.exists ? snap.data()! : null
  const role = (data?.role ?? data?.role_id)?.toString()
  if (!data || role !== 'volunteer') notFound()

  const volunteer = {
    id,
    full_name: (data.fullName ?? data.full_name ?? 'Unknown') as string,
    phone: (data.phoneNumber ?? data.phone_number) as string | undefined,
    email: data.email as string | undefined,
    location: [
      data.upazila,
      data.district ?? data.districtId,
      data.division ?? data.divisionId,
    ].filter(Boolean).join(', '),
    is_active: (data.isActive ?? data.is_active ?? true) !== false,
  }

  // Tasks assigned to this volunteer (array-contains, no orderBy → no index).
  const tasksSnap = await db
    .collection('tasks')
    .where('assignedVolunteers', 'array-contains', id)
    .get()

  const tasks = tasksSnap.docs
    .map(d => {
      const t = d.data()
      return {
        id: d.id,
        title: (t.title ?? 'Task') as string,
        description: (t.description ?? '') as string,
        status: (t.status ?? 'pending') as string,
        dueDate: toDate(t.dueDate),
        createdByName: (t.createdByName ?? t.createdBy ?? '—') as string,
        completedAt: toDate(t.completedAt),
        createdAt: toDate(t.createdAt),
      }
    })
    .sort((a, b) => {
      // Open tasks first, then by soonest due date.
      const aDone = a.status === 'completed' ? 1 : 0
      const bDone = b.status === 'completed' ? 1 : 0
      if (aDone !== bDone) return aDone - bDone
      const at = a.dueDate?.getTime() ?? Number.MAX_SAFE_INTEGER
      const bt = b.dueDate?.getTime() ?? Number.MAX_SAFE_INTEGER
      return at - bt
    })

  const openCount = tasks.filter(t => t.status !== 'completed').length
  const doneCount = tasks.filter(t => t.status === 'completed').length

  return (
    <div className="space-y-6">
      <Link
        href="/dashboard/volunteers"
        className="inline-flex items-center gap-1 text-sm text-text-secondary hover:text-text-primary"
      >
        <ArrowLeft className="w-4 h-4" /> Back to Volunteers
      </Link>

      {/* Volunteer header */}
      <div className="card p-6 flex items-start justify-between gap-4 flex-wrap">
        <div className="flex items-center gap-4">
          <div className="w-12 h-12 rounded-full bg-primary-100 flex items-center justify-center">
            <User className="w-6 h-6 text-primary" />
          </div>
          <div>
            <h1 className="text-xl font-bold text-text-primary">{volunteer.full_name}</h1>
            <div className="text-sm text-text-secondary mt-0.5">
              {[volunteer.phone, volunteer.email, volunteer.location].filter(Boolean).join(' · ') || '—'}
            </div>
            <span className={`inline-flex mt-2 px-2.5 py-1 rounded-full text-xs font-medium ${
              volunteer.is_active ? 'bg-green-100 text-green-800' : 'bg-gray-100 text-gray-600'
            }`}>
              {volunteer.is_active ? 'Active' : 'Inactive'}
            </span>
          </div>
        </div>
        <AssignTaskButton
          volunteerId={volunteer.id}
          volunteerName={volunteer.full_name}
          variant="block"
          disabled={!volunteer.is_active}
        />
      </div>

      {/* Stats */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
        <div className="card p-4">
          <div className="text-sm text-text-secondary">Total Tasks</div>
          <div className="text-2xl font-bold text-text-primary mt-1">{tasks.length}</div>
        </div>
        <div className="card p-4">
          <div className="text-sm text-text-secondary">Open</div>
          <div className="text-2xl font-bold text-amber-600 mt-1">{openCount}</div>
        </div>
        <div className="card p-4">
          <div className="text-sm text-text-secondary">Completed</div>
          <div className="text-2xl font-bold text-green-600 mt-1">{doneCount}</div>
        </div>
      </div>

      {/* Tasks */}
      <div>
        <h2 className="text-lg font-bold text-text-primary mb-3">Assigned Tasks</h2>
        {tasks.length === 0 ? (
          <div className="card p-10 text-center text-text-secondary">
            No tasks assigned to this volunteer yet.
          </div>
        ) : (
          <div className="card overflow-x-auto">
            <table className="w-full text-sm">
              <thead>
                <tr className="border-b border-[var(--border-light)] text-left text-text-secondary">
                  <th className="px-4 py-3 font-medium">Task</th>
                  <th className="px-4 py-3 font-medium">Status</th>
                  <th className="px-4 py-3 font-medium">Due</th>
                  <th className="px-4 py-3 font-medium">Assigned by</th>
                  <th className="px-4 py-3 font-medium">Completed</th>
                </tr>
              </thead>
              <tbody>
                {tasks.map(t => (
                  <tr key={t.id} className="border-b border-[var(--border-light)] last:border-0 align-top">
                    <td className="px-4 py-3">
                      <div className="font-medium text-text-primary">{t.title}</div>
                      {t.description && (
                        <div className="text-xs text-text-muted mt-0.5 max-w-md">{t.description}</div>
                      )}
                    </td>
                    <td className="px-4 py-3"><StatusBadge status={t.status} /></td>
                    <td className="px-4 py-3 text-text-secondary">{fmt(t.dueDate)}</td>
                    <td className="px-4 py-3 text-text-secondary">{t.createdByName}</td>
                    <td className="px-4 py-3 text-text-secondary">{fmt(t.completedAt)}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  )
}
