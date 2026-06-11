import { adminDb } from '@/lib/firebase/admin'
import StatsCard from '@/components/dashboard/stats-card'
import RiskBreakdownChart from '@/components/dashboard/risk-breakdown-chart'
import RecentAlerts from '@/components/dashboard/recent-alerts'

export default async function DashboardPage() {
  const db = adminDb()

  const [childrenSnap, redSnap, yellowSnap, greenSnap] = await Promise.all([
    db.collection('children').count().get(),
    db.collection('children').where('current_risk_status', '==', 'red').count().get(),
    db.collection('children').where('current_risk_status', '==', 'yellow').count().get(),
    db.collection('children').where('current_risk_status', '==', 'green').count().get(),
  ])

  const total = childrenSnap.data().count
  const severe = redSnap.data().count
  const moderate = yellowSnap.data().count
  const normal = greenSnap.data().count

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-gray-900">Overview</h1>
        <p className="text-sm text-gray-500 mt-1">Child nutrition monitoring summary</p>
      </div>

      <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-4">
        <StatsCard label="Total Children" value={total} color="blue" />
        <StatsCard label="Severe Malnutrition" value={severe} color="red" />
        <StatsCard label="Moderate Risk" value={moderate} color="yellow" />
        <StatsCard label="Normal" value={normal} color="green" />
      </div>

      <div className="grid grid-cols-1 xl:grid-cols-2 gap-6">
        <RiskBreakdownChart severe={severe} moderate={moderate} normal={normal} />
        <RecentAlerts />
      </div>
    </div>
  )
}
