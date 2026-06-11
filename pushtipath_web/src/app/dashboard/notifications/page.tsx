import { requireAuth } from '@/lib/auth/middleware'
import { adminDb } from '@/lib/firebase/admin'
import NotificationsList from '@/components/notifications/notifications-list'
import { Bell } from 'lucide-react'

export default async function NotificationsPage() {
  const user = await requireAuth()
  const db = adminDb()

  const snap = await db
    .collection('notifications')
    .where('user_id', '==', user.id)
    .orderBy('created_at', 'desc')
    .limit(100)
    .get()
    .catch(() => ({ docs: [] as FirebaseFirestore.QueryDocumentSnapshot[] }))

  const notifications = snap.docs.map(d => {
    const data = d.data()
    return {
      id: d.id,
      title: (data.title ?? data.title_en ?? '') as string,
      message: (data.message ?? data.body_en ?? '') as string,
      type: (data.type ?? 'info') as string,
      is_read: (data.is_read ?? false) as boolean,
      created_at: (data.created_at ?? '') as string,
    }
  })

  const unreadCount = notifications.filter(n => !n.is_read).length

  return (
    <div className="space-y-6 max-w-3xl">
      <div className="flex items-center justify-between">
        <div className="flex items-center gap-3">
          <Bell className="w-6 h-6 text-gray-600" />
          <div>
            <h1 className="text-2xl font-bold text-gray-900">Notifications</h1>
            <p className="text-sm text-gray-500 mt-0.5">
              {unreadCount > 0 ? `${unreadCount} unread` : 'All caught up'}
            </p>
          </div>
        </div>
      </div>

      <NotificationsList notifications={notifications} />
    </div>
  )
}
