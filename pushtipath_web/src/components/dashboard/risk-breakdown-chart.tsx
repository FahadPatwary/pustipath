'use client'

import { PieChart, Pie, Cell, Legend, Tooltip, ResponsiveContainer } from 'recharts'

const COLORS = ['#ef4444', '#f59e0b', '#22c55e']

interface Props {
  severe: number
  moderate: number
  normal: number
}

export default function RiskBreakdownChart({ severe, moderate, normal }: Props) {
  const data = [
    { name: 'Severe', value: severe },
    { name: 'Moderate', value: moderate },
    { name: 'Normal', value: normal },
  ]

  return (
    <div className="bg-white rounded-xl border border-gray-200 p-5">
      <h2 className="text-sm font-semibold text-gray-700 mb-4">Nutrition Status Breakdown</h2>
      <ResponsiveContainer width="100%" height={240}>
        <PieChart>
          <Pie data={data} cx="50%" cy="50%" outerRadius={80} dataKey="value" label>
            {data.map((_, i) => (
              <Cell key={i} fill={COLORS[i]} />
            ))}
          </Pie>
          <Tooltip />
          <Legend />
        </PieChart>
      </ResponsiveContainer>
    </div>
  )
}
