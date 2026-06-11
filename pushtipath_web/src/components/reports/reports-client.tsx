'use client'

import { Download } from 'lucide-react'

interface MonthData { label: string; children: number; scans: number }
interface AreaData { name: string; severe: number; moderate: number; normal: number; total: number }
interface ChwData { name: string; mothers: number; children: number }
interface Summary { totalChildren: number; totalUsers: number; severe: number; moderate: number; normal: number; totalChws: number }

interface Props {
  months: MonthData[]
  areaBreakdown: AreaData[]
  chwPerformance: ChwData[]
  summary: Summary
}

function toCSV(rows: string[][]): string {
  return rows.map(r => r.map(c => `"${String(c).replace(/"/g, '""')}"`).join(',')).join('\n')
}

function downloadCSV(filename: string, content: string) {
  const blob = new Blob(['﻿' + content], { type: 'text/csv;charset=utf-8;' })
  const url = URL.createObjectURL(blob)
  const a = document.createElement('a')
  a.href = url
  a.download = filename
  a.click()
  URL.revokeObjectURL(url)
}

export default function ReportsClient({ months, areaBreakdown, chwPerformance, summary }: Props) {
  const handleExport = () => {
    const date = new Date().toISOString().split('T')[0]
    const sections: string[] = []

    // Summary
    sections.push('SUMMARY')
    sections.push(toCSV([
      ['Metric', 'Value'],
      ['Total Children', String(summary.totalChildren)],
      ['Severe Malnutrition (SAM)', String(summary.severe)],
      ['Moderate Malnutrition (MAM)', String(summary.moderate)],
      ['Normal', String(summary.normal)],
      ['Total CHWs', String(summary.totalChws)],
      ['Total Users', String(summary.totalUsers)],
    ]))

    sections.push('\nMONTHLY TRENDS')
    sections.push(toCSV([
      ['Month', 'New Children', 'AI Scans'],
      ...months.map(m => [m.label, String(m.children), String(m.scans)]),
    ]))

    if (areaBreakdown.length > 0) {
      sections.push('\nAREA-WISE BREAKDOWN')
      sections.push(toCSV([
        ['Area', 'Severe', 'Moderate', 'Normal', 'Total'],
        ...areaBreakdown.map(a => [a.name, String(a.severe), String(a.moderate), String(a.normal), String(a.total)]),
      ]))
    }

    if (chwPerformance.length > 0) {
      sections.push('\nCHW PERFORMANCE')
      sections.push(toCSV([
        ['CHW Name', 'Assigned Mothers'],
        ...chwPerformance.map(c => [c.name, String(c.mothers)]),
      ]))
    }

    downloadCSV(`pustipath-report-${date}.csv`, sections.join('\n'))
  }

  return (
    <button
      onClick={handleExport}
      className="flex items-center gap-2 px-4 py-2 bg-primary text-white rounded-lg text-sm font-medium hover:bg-primary-dark transition-colors shadow-sm"
    >
      <Download className="w-4 h-4" />
      Export CSV
    </button>
  )
}
