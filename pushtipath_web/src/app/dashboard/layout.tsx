import { redirect } from 'next/navigation'
import { requireAuth } from '@/lib/auth/middleware'
import { FEATURE_ACCESS } from '@/lib/auth/permissions'
import Sidebar from '@/components/layout/sidebar'
import TopBar from '@/components/layout/topbar'

export default async function DashboardLayout({ children }: { children: React.ReactNode }) {
  // requireAuth() calls redirect('/login') internally if unauthenticated.
  // Do NOT wrap in try/catch — that swallows the NEXT_REDIRECT signal.
  const user = await requireAuth()

  // Derive allowed roles from the single source of truth in permissions.ts
  // so this check never drifts when new roles are added.
  if (!FEATURE_ACCESS.dashboard.includes(user.role)) {
    redirect('/unauthorized')
  }

  return (
    <div className="flex h-screen bg-gray-50">
      <Sidebar role={user.role} />
      <div className="flex-1 flex flex-col overflow-hidden">
        <TopBar user={user} />
        <main className="flex-1 overflow-y-auto p-6">
          {children}
        </main>
      </div>
    </div>
  )
}
