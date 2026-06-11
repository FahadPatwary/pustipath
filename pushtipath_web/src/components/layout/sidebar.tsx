'use client'

import Link from 'next/link'
import { usePathname } from 'next/navigation'
import { cn } from '@/lib/utils'
import { UserRole } from '@/lib/types'

const NAV = [
  {
    href: '/dashboard',
    label: 'Overview',
    roles: ['chw', 'health_admin', 'super_admin', 'data_analyst', 'gov_official', 'program_manager', 'acm'],
  },
  {
    href: '/dashboard/children',
    label: 'Children',
    roles: ['chw', 'health_admin', 'super_admin', 'data_analyst'],
  },
  {
    href: '/dashboard/scans',
    label: 'Scan Results',
    roles: ['chw', 'health_admin', 'super_admin', 'data_analyst'],
  },
  {
    href: '/dashboard/areas',
    label: 'Areas',
    roles: ['health_admin', 'super_admin'],
  },
  {
    href: '/dashboard/users',
    label: 'Users',
    roles: ['health_admin', 'super_admin', 'tech_support'],
  },
  {
    href: '/dashboard/chw-requests',
    label: 'CHW Requests',
    roles: ['health_admin', 'super_admin'],
  },
  {
    href: '/dashboard/volunteers',
    label: 'Volunteers',
    roles: ['chw', 'health_admin', 'super_admin'],
  },
  {
    href: '/dashboard/chat',
    label: 'Chat',
    roles: ['chw'],
  },
  {
    href: '/dashboard/notifications',
    label: 'Notifications',
    roles: ['chw', 'health_admin', 'super_admin'],
  },
  {
    href: '/dashboard/reports',
    label: 'Reports',
    roles: ['health_admin', 'super_admin', 'data_analyst', 'gov_official', 'program_manager'],
  },
  {
    href: '/dashboard/settings',
    label: 'Settings',
    roles: ['super_admin', 'tech_support'],
  },
]

const CONTENT_NAV = [
  {
    href: '/dashboard/content/recipes',
    label: 'Recipes',
    roles: ['super_admin', 'health_admin', 'acm'],
  },
  {
    href: '/dashboard/content/modules',
    label: 'Edu. Modules',
    roles: ['super_admin', 'health_admin', 'acm'],
  },
]

export default function Sidebar({ role }: { role: UserRole }) {
  const pathname = usePathname()

  const mainItems = NAV.filter(item => item.roles.includes(role))
  const contentItems = CONTENT_NAV.filter(item => item.roles.includes(role))

  return (
    <aside className="w-56 bg-surface-card border-r border-[var(--border-light)] flex flex-col">
      <div className="px-4 py-5 border-b border-[var(--border-light)]">
        <span className="text-lg font-bold text-primary">PustiPath</span>
        <p className="text-xs text-text-muted mt-0.5">Health Dashboard</p>
      </div>

      <nav className="flex-1 px-3 py-4 space-y-1 overflow-y-auto">
        {mainItems.map(item => (
          <Link
            key={item.href}
            href={item.href}
            className={cn(
              'block px-3 py-2 rounded-[var(--radius-lg)] text-sm font-medium transition-colors',
              pathname === item.href
                ? 'bg-primary-50 text-primary'
                : 'text-text-secondary hover:bg-gray-50 hover:text-text-primary'
            )}
          >
            {item.label}
          </Link>
        ))}

        {contentItems.length > 0 && (
          <>
            <div className="pt-4 pb-1 px-3">
              <p className="text-[10px] font-semibold text-text-muted uppercase tracking-wider">
                Content
              </p>
            </div>
            {contentItems.map(item => (
              <Link
                key={item.href}
                href={item.href}
                className={cn(
                  'block px-3 py-2 rounded-[var(--radius-lg)] text-sm font-medium transition-colors',
                  pathname.startsWith(item.href)
                    ? 'bg-primary-50 text-primary'
                    : 'text-text-secondary hover:bg-gray-50 hover:text-text-primary'
                )}
              >
                {item.label}
              </Link>
            ))}
          </>
        )}
      </nav>
    </aside>
  )
}
