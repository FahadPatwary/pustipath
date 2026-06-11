'use client'

import { useState } from 'react'
import { useRouter } from 'next/navigation'
import Link from 'next/link'
import { Trash2 } from 'lucide-react'
import { cn, nutritionStatusColor, formatDate } from '@/lib/utils'
import { bulkDeleteChildren } from '@/app/dashboard/users/actions'

interface ChildRow {
  id: string
  name: string
  date_of_birth: string
  gender: string
  village?: string
  area_id?: string
  mother?: { full_name: string; phone?: string } | null
  area?: { name: string } | null
  latest_metric?: { nutrition_status: string; muac_cm?: number; recorded_at: string }[] | null
}

interface AreaOption { id: string; name: string }

const PAGE_SIZE = 25
const SELECT_CLASS = 'border border-gray-300 rounded-lg px-3 py-1.5 text-sm focus:outline-none focus:ring-2 focus:ring-primary bg-white'

export default function ChildrenTable({ data, areas }: { data: ChildRow[]; areas: AreaOption[] }) {
  const router = useRouter()
  const [search, setSearch] = useState('')
  const [statusFilter, setStatusFilter] = useState('')
  const [areaFilter, setAreaFilter] = useState('')
  const [page, setPage] = useState(0)
  const [selected, setSelected] = useState<Set<string>>(new Set())
  const [bulkLoading, setBulkLoading] = useState(false)

  const filtered = data.filter(c => {
    const metric = c.latest_metric?.[0]
    const matchesSearch =
      c.name.toLowerCase().includes(search.toLowerCase()) ||
      (c.mother?.full_name ?? '').toLowerCase().includes(search.toLowerCase())
    const matchesStatus = !statusFilter || metric?.nutrition_status === statusFilter
    const matchesArea = !areaFilter || c.area_id === areaFilter
    return matchesSearch && matchesStatus && matchesArea
  })

  const totalPages = Math.max(1, Math.ceil(filtered.length / PAGE_SIZE))
  const currentPage = Math.min(page, totalPages - 1)
  const pageRows = filtered.slice(currentPage * PAGE_SIZE, (currentPage + 1) * PAGE_SIZE)

  function resetPage() { setPage(0); setSelected(new Set()) }

  const toggleOne = (id: string) => {
    setSelected(prev => {
      const next = new Set(prev)
      next.has(id) ? next.delete(id) : next.add(id)
      return next
    })
  }

  const allPageSelected = pageRows.length > 0 && pageRows.every(r => selected.has(r.id))
  const togglePage = () => {
    if (allPageSelected) {
      setSelected(prev => { const next = new Set(prev); pageRows.forEach(r => next.delete(r.id)); return next })
    } else {
      setSelected(prev => { const next = new Set(prev); pageRows.forEach(r => next.add(r.id)); return next })
    }
  }

  const handleBulkDelete = async () => {
    if (selected.size === 0) return
    if (!confirm(`Deactivate ${selected.size} child record(s)? This action can be reversed.`)) return
    setBulkLoading(true)
    const result = await bulkDeleteChildren([...selected])
    setBulkLoading(false)
    if (result.error) { alert(result.error); return }
    setSelected(new Set())
    router.refresh()
  }

  return (
    <div className="bg-white rounded-xl border border-gray-200 overflow-hidden">
      {/* Filters + bulk action bar */}
      <div className="p-4 border-b border-gray-100 flex flex-wrap items-center gap-3">
        <input type="text" placeholder="Search by child or mother name..."
          value={search} onChange={e => { setSearch(e.target.value); resetPage() }}
          className={cn(SELECT_CLASS, 'w-full max-w-xs')} />
        <select value={statusFilter} onChange={e => { setStatusFilter(e.target.value); resetPage() }} className={SELECT_CLASS}>
          <option value="">All statuses</option>
          <option value="normal">Normal</option>
          <option value="moderate">Moderate</option>
          <option value="severe">Severe</option>
        </select>
        {areas.length > 0 && (
          <select value={areaFilter} onChange={e => { setAreaFilter(e.target.value); resetPage() }} className={SELECT_CLASS}>
            <option value="">All areas</option>
            {areas.map(a => <option key={a.id} value={a.id}>{a.name}</option>)}
          </select>
        )}

        {selected.size > 0 && (
          <div className="ml-auto flex items-center gap-2">
            <span className="text-sm text-gray-600 font-medium">{selected.size} selected</span>
            <button onClick={handleBulkDelete} disabled={bulkLoading}
              className="flex items-center gap-1.5 px-3 py-1.5 bg-red-50 text-red-600 border border-red-200 rounded-lg text-sm font-medium hover:bg-red-100 disabled:opacity-50">
              <Trash2 className="w-3.5 h-3.5" />
              {bulkLoading ? 'Deactivating...' : 'Deactivate Selected'}
            </button>
          </div>
        )}
      </div>

      <div className="overflow-x-auto">
        <table className="w-full text-sm">
          <thead className="bg-gray-50 text-gray-500 text-xs uppercase">
            <tr>
              <th className="px-4 py-3 w-10">
                <input type="checkbox" checked={allPageSelected} onChange={togglePage}
                  className="rounded border-gray-300 text-primary focus:ring-primary" />
              </th>
              <th className="text-left px-4 py-3">Child</th>
              <th className="text-left px-4 py-3">Mother</th>
              <th className="text-left px-4 py-3">Area</th>
              <th className="text-left px-4 py-3">MUAC (cm)</th>
              <th className="text-left px-4 py-3">Status</th>
              <th className="text-left px-4 py-3">Last Scan</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-gray-100">
            {pageRows.map(child => {
              const metric = child.latest_metric?.[0]
              const isSelected = selected.has(child.id)
              return (
                <tr key={child.id} className={cn('hover:bg-gray-50 transition-colors', isSelected && 'bg-primary-50')}>
                  <td className="px-4 py-3">
                    <input type="checkbox" checked={isSelected} onChange={() => toggleOne(child.id)}
                      className="rounded border-gray-300 text-primary focus:ring-primary" />
                  </td>
                  <td className="px-4 py-3 font-medium text-gray-900">
                    <Link href={`/dashboard/children/${child.id}`} className="hover:text-primary hover:underline">
                      {child.name}
                    </Link>
                  </td>
                  <td className="px-4 py-3 text-gray-600">{child.mother?.full_name ?? '—'}</td>
                  <td className="px-4 py-3 text-gray-500">{child.area?.name ?? '—'}</td>
                  <td className="px-4 py-3 text-gray-600">{metric?.muac_cm ?? '—'}</td>
                  <td className="px-4 py-3">
                    {metric ? (
                      <span className={cn('px-2 py-0.5 rounded-full text-xs font-medium',
                        nutritionStatusColor(metric.nutrition_status as 'normal' | 'moderate' | 'severe'))}>
                        {metric.nutrition_status}
                      </span>
                    ) : '—'}
                  </td>
                  <td className="px-4 py-3 text-gray-400">{metric ? formatDate(metric.recorded_at) : '—'}</td>
                </tr>
              )
            })}
            {pageRows.length === 0 && (
              <tr><td colSpan={7} className="px-4 py-8 text-center text-gray-400">No children found.</td></tr>
            )}
          </tbody>
        </table>
      </div>

      <div className="flex items-center justify-between px-4 py-3 border-t border-gray-100 text-sm text-gray-600">
        <span>{filtered.length} results{totalPages > 1 ? ` · page ${currentPage + 1} of ${totalPages}` : ''}</span>
        {totalPages > 1 && (
          <div className="flex gap-2">
            <button onClick={() => setPage(p => Math.max(0, p - 1))} disabled={currentPage === 0}
              className="px-3 py-1 rounded border border-gray-300 disabled:opacity-40 hover:bg-gray-50">Previous</button>
            <button onClick={() => setPage(p => Math.min(totalPages - 1, p + 1))} disabled={currentPage === totalPages - 1}
              className="px-3 py-1 rounded border border-gray-300 disabled:opacity-40 hover:bg-gray-50">Next</button>
          </div>
        )}
      </div>
    </div>
  )
}
