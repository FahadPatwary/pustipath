'use client'

import {
  LineChart, Line, XAxis, YAxis, CartesianGrid, Tooltip, Legend, ResponsiveContainer,
} from 'recharts'
import { formatDate } from '@/lib/utils'

interface MetricPoint {
  recorded_at: string
  weight_kg?: number | null
  height_cm?: number | null
  muac_cm?: number | null
}

export default function GrowthChart({ metrics }: { metrics: MetricPoint[] }) {
  const data = [...metrics]
    .sort((a, b) => new Date(a.recorded_at).getTime() - new Date(b.recorded_at).getTime())
    .map(m => ({
      date: formatDate(m.recorded_at),
      'Weight (kg)': m.weight_kg ?? null,
      'Height (cm)': m.height_cm ?? null,
      'MUAC (cm)': m.muac_cm ?? null,
    }))

  return (
    <div className="bg-white rounded-xl border border-gray-200 p-5">
      <h2 className="text-sm font-semibold text-gray-700 mb-4">Growth Over Time</h2>
      <ResponsiveContainer width="100%" height={260}>
        <LineChart data={data} margin={{ top: 4, right: 16, left: 0, bottom: 4 }}>
          <CartesianGrid strokeDasharray="3 3" stroke="#f0f0f0" />
          <XAxis dataKey="date" tick={{ fontSize: 11 }} />
          <YAxis tick={{ fontSize: 11 }} />
          <Tooltip />
          <Legend wrapperStyle={{ fontSize: 12 }} />
          <Line type="monotone" dataKey="Weight (kg)" stroke="#3b82f6" dot={false} strokeWidth={2} connectNulls />
          <Line type="monotone" dataKey="Height (cm)" stroke="#22c55e" dot={false} strokeWidth={2} connectNulls />
          <Line type="monotone" dataKey="MUAC (cm)" stroke="#f59e0b" dot={false} strokeWidth={2} connectNulls />
        </LineChart>
      </ResponsiveContainer>
    </div>
  )
}
