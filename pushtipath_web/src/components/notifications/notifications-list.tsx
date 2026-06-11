'use client'

import { useState } from 'react'
import { useRouter } from 'next/navigation'
import { Bell, CheckCheck, Trash2, AlertTriangle, Info, CheckCircle, AlertCircle } from 'lucide-react'
import { markNotificationRead, markAllRead, deleteNotification } from '@/app/dashboard/notifications/actions'
import { formatDate } from '@/lib/utils'

interface Notification {
  id: string
  title: string
  message: string
  type: string
  is_read: boolean
  created_at: string
}

const TYPE_ICON = {
  alert: AlertTriangle,
  warning: AlertCircle,
  success: CheckCircle,
  info: Info,
} as const

const TYPE_COLOR: Record<string, string> = {
  alert: 'text-red-500 bg-red-50',
  warning: 'text-amber-500 bg-amber-50',
  success: 'text-green-500 bg-green-50',
  info: 'text-blue-500 bg-blue-50',
}

export default function NotificationsList({ notifications }: { notifications: Notification[] }) {
  const router = useRouter()
  const [filter, setFilter] = useState<'all' | 'unread'>('all')
  const [loadingId, setLoadingId] = useState<string | null>(null)
  const [markingAll, setMarkingAll] = useState(false)

  const displayed = filter === 'unread' ? notifications.filter(n => !n.is_read) : notifications
  const unreadCount = notifications.filter(n => !n.is_read).length

  const handleMarkRead = async (id: string) => {
    setLoadingId(id)
    await markNotificationRead(id)
    setLoadingId(null)
    router.refresh()
  }

  const handleDelete = async (id: string) => {
    setLoadingId(id)
    await deleteNotification(id)
    setLoadingId(null)
    router.refresh()
  }

  const handleMarkAll = async () => {
    setMarkingAll(true)
    await markAllRead()
    setMarkingAll(false)
    router.refresh()
  }

  return (
    <div className="bg-white rounded-xl border border-gray-200 overflow-hidden">
      {/* Toolbar */}
      <div className="flex items-center justify-between px-4 py-3 border-b border-gray-100 bg-gray-50">
        <div className="flex gap-2">
          {(['all', 'unread'] as const).map(f => (
            <button key={f} onClick={() => setFilter(f)}
              className={`px-3 py-1.5 text-sm rounded-lg font-medium transition-colors ${
                filter === f ? 'bg-primary text-white' : 'text-gray-600 hover:bg-gray-100'
              }`}>
              {f === 'all' ? `All (${notifications.length})` : `Unread (${unreadCount})`}
            </button>
          ))}
        </div>
        {unreadCount > 0 && (
          <button onClick={handleMarkAll} disabled={markingAll}
            className="flex items-center gap-1.5 text-sm text-primary hover:text-primary-dark font-medium disabled:opacity-50">
            <CheckCheck className="w-4 h-4" />
            {markingAll ? 'Marking...' : 'Mark all read'}
          </button>
        )}
      </div>

      {/* List */}
      <div className="divide-y divide-gray-50">
        {displayed.length === 0 ? (
          <div className="flex flex-col items-center justify-center py-16 text-center">
            <Bell className="w-12 h-12 text-gray-200 mb-3" />
            <p className="text-gray-400 text-sm">
              {filter === 'unread' ? 'No unread notifications.' : 'No notifications yet.'}
            </p>
          </div>
        ) : (
          displayed.map(n => {
            const Icon = TYPE_ICON[n.type as keyof typeof TYPE_ICON] ?? Info
            const colorClass = TYPE_COLOR[n.type] ?? TYPE_COLOR.info
            const isLoading = loadingId === n.id
            return (
              <div key={n.id}
                className={`flex items-start gap-4 px-5 py-4 transition-colors ${n.is_read ? 'bg-white' : 'bg-blue-50/40'}`}>
                <div className={`w-9 h-9 rounded-full flex items-center justify-center flex-shrink-0 mt-0.5 ${colorClass}`}>
                  <Icon className="w-4 h-4" />
                </div>
                <div className="flex-1 min-w-0">
                  <div className="flex items-start justify-between gap-2">
                    <p className={`text-sm font-medium ${n.is_read ? 'text-gray-700' : 'text-gray-900'}`}>
                      {n.title || '(No title)'}
                      {!n.is_read && (
                        <span className="ml-2 inline-block w-2 h-2 bg-primary rounded-full align-middle" />
                      )}
                    </p>
                    <span className="text-xs text-gray-400 whitespace-nowrap flex-shrink-0">
                      {n.created_at ? formatDate(n.created_at) : '—'}
                    </span>
                  </div>
                  {n.message && <p className="text-sm text-gray-500 mt-0.5 line-clamp-2">{n.message}</p>}
                  <div className="flex items-center gap-3 mt-2">
                    {!n.is_read && (
                      <button onClick={() => handleMarkRead(n.id)} disabled={isLoading}
                        className="text-xs text-primary hover:text-primary-dark font-medium disabled:opacity-50">
                        {isLoading ? '...' : 'Mark read'}
                      </button>
                    )}
                    <button onClick={() => handleDelete(n.id)} disabled={isLoading}
                      className="flex items-center gap-1 text-xs text-gray-400 hover:text-red-500 disabled:opacity-50">
                      <Trash2 className="w-3 h-3" />
                      Delete
                    </button>
                  </div>
                </div>
              </div>
            )
          })
        )}
      </div>
    </div>
  )
}
