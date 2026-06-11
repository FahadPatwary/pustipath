import { cn } from '@/lib/utils'

const colorMap = {
  blue: 'bg-primary-50 text-primary',
  red: 'bg-risk-red-bg text-risk-red',
  yellow: 'bg-risk-yellow-bg text-risk-yellow',
  green: 'bg-risk-green-bg text-risk-green',
}

interface Props {
  label: string
  value: number
  color: keyof typeof colorMap
}

export default function StatsCard({ label, value, color }: Props) {
  return (
    <div className="card p-5">
      <p className="text-sm text-text-secondary">{label}</p>
      <p className={cn('text-3xl font-bold mt-1', colorMap[color])}>{value.toLocaleString()}</p>
    </div>
  )
}
