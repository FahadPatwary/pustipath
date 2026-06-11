'use client'

import { useState } from 'react'
import { cn, formatDate } from '@/lib/utils'
import CHWOverrideDialog from './chw-override-dialog'

const PAGE_SIZE = 25
const SELECT_CLASS = 'border border-gray-300 rounded-lg px-3 py-1.5 text-sm focus:outline-none focus:ring-2 focus:ring-primary bg-white'

interface ScanRow {
  id: string
  child_id: string
  malnutrition_risk_score?: number
  predicted_class?: string
  chw_override?: boolean
  chw_override_status?: string
  created_at?: string
  child?: { name: string; gender: string; date_of_birth: string } | null
}

interface ScansTableProps {
  data: ScanRow[]
  canOverride?: boolean
}

export default function ScansTable({ data, canOverride = false }: ScansTableProps) {
  const [riskFilter, setRiskFilter] = useState('')
  const [page, setPage] = useState(0)
  const [overriding, setOverriding] = useState<ScanRow | null>(null)

  const filtered = data.filter(scan => {
    if (!riskFilter) return true
    const cls = scan.chw_override ? scan.chw_override_status : scan.predicted_class
    return cls === riskFilter
  })

  const totalPages = Math.max(1, Math.ceil(filtered.length / PAGE_SIZE))
  const currentPage = Math.min(page, totalPages - 1)
  const pageRows = filtered.slice(currentPage * PAGE_SIZE, (currentPage + 1) * PAGE_SIZE)

  const classColor = (cls?: string) => {
    if (cls === 'red') return 'bg-red-50 text-red-600'
    if (cls === 'yellow') return 'bg-yellow-50 text-yellow-700'
    return 'bg-green-50 text-green-600'
  }

  const classLabel = (cls?: string) => {
    if (cls === 'red') return 'Severe'
    if (cls === 'yellow') return 'Moderate'
    return 'Normal'
  }

  return (
    <>
      <div className="bg-white rounded-xl border border-gray-200 overflow-hidden">
        <div className="p-4 border-b border-gray-100 flex flex-wrap items-center gap-3">
          <select value={riskFilter} onChange={e => { setRiskFilter(e.target.value); setPage(0) }} className={SELECT_CLASS}>
            <option value="">All risk levels</option>
            <option value="red">Severe (Red)</option>
            <option value="yellow">Moderate (Yellow)</option>
            <option value="green">Normal (Green)</option>
          </select>
          <span className="text-sm text-gray-400 ml-auto">{filtered.length} results</span>
        </div>

        <div className="overflow-x-auto">
          <table className="w-full text-sm">
            <thead className="bg-gray-50 text-gray-500 text-xs uppercase">
              <tr>
                <th className="text-left px-4 py-3">Child</th>
                <th className="text-left px-4 py-3">Risk Score</th>
                <th className="text-left px-4 py-3">AI Class</th>
                <th className="text-left px-4 py-3">Final Status</th>
                <th className="text-left px-4 py-3">Date</th>
                {canOverride && <th className="text-left px-4 py-3">Actions</th>}
              </tr>
            </thead>
            <tbody className="divide-y divide-gray-100">
              {pageRows.map(scan => {
                const score = scan.malnutrition_risk_score ?? 0
                const aiClass = scan.predicted_class
                const finalClass = scan.chw_override ? scan.chw_override_status : aiClass
                return (
                  <tr key={scan.id} className="hover:bg-gray-50 transition-colors">
                    <td className="px-4 py-3 font-medium text-gray-900">{scan.child?.name ?? '—'}</td>
                    <td className="px-4 py-3">
                      <div className="flex items-center gap-2">
                        <div className="w-20 bg-gray-200 rounded-full h-1.5">
                          <div className={cn('h-1.5 rounded-full',
                            score > 0.7 ? 'bg-red-500' : score > 0.4 ? 'bg-yellow-400' : 'bg-green-500')}
                            style={{ width: `${Math.min(score * 100, 100)}%` }}
                          />
                        </div>
                        <span className="text-gray-600 text-xs">{(score * 100).toFixed(0)}%</span>
                      </div>
                    </td>
                    <td className="px-4 py-3">
                      <span className={cn('px-2 py-0.5 rounded-full text-xs font-medium', classColor(aiClass))}>
                        {classLabel(aiClass)}
                      </span>
                    </td>
                    <td className="px-4 py-3">
                      <div className="flex items-center gap-1.5">
                        <span className={cn('px-2 py-0.5 rounded-full text-xs font-medium', classColor(finalClass))}>
                          {classLabel(finalClass)}
                        </span>
                        {scan.chw_override && (
                          <span className="px-1.5 py-0.5 bg-blue-50 text-blue-600 text-xs rounded font-medium">
                            CHW override
                          </span>
                        )}
                      </div>
                    </td>
                    <td className="px-4 py-3 text-gray-400 text-xs">{formatDate(scan.created_at ?? '')}</td>
                    {canOverride && (
                      <td className="px-4 py-3">
                        <button
                          onClick={() => setOverriding(scan)}
                          className="text-xs text-amber-600 hover:text-amber-700 font-medium hover:underline"
                        >
                          {scan.chw_override ? 'Edit Override' : 'Override'}
                        </button>
                      </td>
                    )}
                  </tr>
                )
              })}
              {pageRows.length === 0 && (
                <tr><td colSpan={canOverride ? 6 : 5} className="px-4 py-8 text-center text-gray-400">No scan results found.</td></tr>
              )}
            </tbody>
          </table>
        </div>

        {totalPages > 1 && (
          <div className="flex items-center justify-between px-4 py-3 border-t border-gray-100 text-sm text-gray-600">
            <span>Page {currentPage + 1} of {totalPages}</span>
            <div className="flex gap-2">
              <button onClick={() => setPage(p => Math.max(0, p - 1))} disabled={currentPage === 0}
                className="px-3 py-1 rounded border border-gray-300 disabled:opacity-40 hover:bg-gray-50">Previous</button>
              <button onClick={() => setPage(p => Math.min(totalPages - 1, p + 1))} disabled={currentPage === totalPages - 1}
                className="px-3 py-1 rounded border border-gray-300 disabled:opacity-40 hover:bg-gray-50">Next</button>
            </div>
          </div>
        )}
      </div>

      {overriding && (
        <CHWOverrideDialog
          scanId={overriding.id}
          childId={overriding.child_id}
          childName={overriding.child?.name ?? 'Unknown'}
          currentClass={overriding.predicted_class ?? 'green'}
          onClose={() => setOverriding(null)}
        />
      )}
    </>
  )
}
