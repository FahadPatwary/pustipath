'use client'

import { useRouter } from 'next/navigation'
import { useState, useRef, useEffect, useCallback } from 'react'
import { signOut } from 'firebase/auth'
import { clientAuth } from '@/lib/firebase/client'
import { getRoleLabel } from '@/lib/auth/permissions'
import type { AuthUser } from '@/lib/auth/middleware'
import { LogOut, User, Search, X } from 'lucide-react'

interface SearchResult { type: string; id: string; label: string; sub: string; href: string }

export default function TopBar({ user }: { user: AuthUser }) {
  const router = useRouter()
  const [query, setQuery] = useState('')
  const [results, setResults] = useState<SearchResult[]>([])
  const [searching, setSearching] = useState(false)
  const [open, setOpen] = useState(false)
  const searchRef = useRef<HTMLDivElement>(null)
  const debounceRef = useRef<ReturnType<typeof setTimeout> | null>(null)

  async function handleSignOut() {
    await signOut(clientAuth)
    await fetch('/api/auth/session', { method: 'DELETE' })
    router.push('/login')
    router.refresh()
  }

  const doSearch = useCallback(async (q: string) => {
    if (q.length < 2) { setResults([]); return }
    setSearching(true)
    try {
      const res = await fetch(`/api/search?q=${encodeURIComponent(q)}`)
      const data = await res.json()
      setResults(data.results ?? [])
      setOpen(true)
    } finally {
      setSearching(false)
    }
  }, [])

  useEffect(() => {
    if (debounceRef.current) clearTimeout(debounceRef.current)
    debounceRef.current = setTimeout(() => doSearch(query), 350)
    return () => { if (debounceRef.current) clearTimeout(debounceRef.current) }
  }, [query, doSearch])

  useEffect(() => {
    function handleClick(e: MouseEvent) {
      if (searchRef.current && !searchRef.current.contains(e.target as Node)) setOpen(false)
    }
    document.addEventListener('mousedown', handleClick)
    return () => document.removeEventListener('mousedown', handleClick)
  }, [])

  const goTo = (href: string) => {
    setOpen(false)
    setQuery('')
    setResults([])
    router.push(href)
  }

  const typeIcon: Record<string, string> = { child: '👶', user: '👤' }

  return (
    <header className="h-16 bg-white border-b border-[var(--border-light)] flex items-center justify-between px-6 gap-4">
      <h2 className="text-lg font-semibold text-text-primary whitespace-nowrap">Dashboard</h2>

      {/* Global search */}
      <div ref={searchRef} className="relative flex-1 max-w-md">
        <div className="relative">
          <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-gray-400" />
          <input
            type="text"
            value={query}
            onChange={e => setQuery(e.target.value)}
            onFocus={() => results.length > 0 && setOpen(true)}
            placeholder="Search children, users…"
            className="w-full pl-9 pr-8 py-2 text-sm border border-gray-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-primary bg-gray-50"
          />
          {query && (
            <button onClick={() => { setQuery(''); setResults([]); setOpen(false) }}
              className="absolute right-2.5 top-1/2 -translate-y-1/2 text-gray-400 hover:text-gray-600">
              <X className="w-3.5 h-3.5" />
            </button>
          )}
        </div>

        {open && (
          <div className="absolute top-full mt-1 left-0 right-0 bg-white border border-gray-200 rounded-xl shadow-lg z-50 overflow-hidden">
            {searching ? (
              <div className="px-4 py-3 text-sm text-gray-400">Searching…</div>
            ) : results.length === 0 ? (
              <div className="px-4 py-3 text-sm text-gray-400">No results for &ldquo;{query}&rdquo;</div>
            ) : (
              results.map(r => (
                <button key={r.id + r.type} onClick={() => goTo(r.href)}
                  className="w-full flex items-center gap-3 px-4 py-2.5 hover:bg-gray-50 text-left transition-colors">
                  <span className="text-base">{typeIcon[r.type] ?? '🔍'}</span>
                  <div>
                    <div className="text-sm font-medium text-gray-800">{r.label}</div>
                    <div className="text-xs text-gray-400 capitalize">{r.sub}</div>
                  </div>
                </button>
              ))
            )}
          </div>
        )}
      </div>

      <div className="flex items-center gap-4 flex-shrink-0">
        <div className="flex items-center gap-3">
          <div className="text-right hidden sm:block">
            <div className="text-sm font-medium text-text-primary">{user.fullName}</div>
            <div className="text-xs text-text-secondary">{user.email || user.phone}</div>
          </div>
          <div className="w-9 h-9 bg-primary-100 rounded-full flex items-center justify-center">
            <User className="w-4 h-4 text-primary" />
          </div>
        </div>

        <div className="px-3 py-1 bg-primary-50 text-primary text-xs font-medium rounded-full hidden sm:block">
          {getRoleLabel(user.role)}
        </div>

        <button onClick={handleSignOut}
          className="flex items-center gap-2 px-3 py-2 text-sm text-text-secondary hover:text-text-primary hover:bg-gray-50 rounded-lg transition-colors"
          title="Sign Out">
          <LogOut className="w-4 h-4" />
          <span className="hidden sm:inline">Sign Out</span>
        </button>
      </div>
    </header>
  )
}
