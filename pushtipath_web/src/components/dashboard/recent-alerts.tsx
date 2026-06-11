import { adminDb } from '@/lib/firebase/admin'
import { formatDate } from '@/lib/utils'

// Maps Flutter's risk classes (children.current_risk_status) to display labels
const riskToStatus = (risk: string): 'severe' | 'moderate' | 'normal' => {
  if (risk === 'red') return 'severe'
  if (risk === 'yellow') return 'moderate'
  return 'normal'
}

export default async function RecentAlerts() {
  const snap = await adminDb()
    .collection('children')
    .where('current_risk_status', 'in', ['red', 'yellow'])
    .orderBy('updated_at', 'desc')
    .limit(8)
    .get()

  const alerts = snap.docs.map(d => ({
    id: d.id,
    name: d.data().name as string,
    status: riskToStatus(d.data().current_risk_status as string),
    updatedAt: d.data().updated_at as string | null,
  }))

  return (
    <div className="bg-white rounded-xl border border-gray-200 p-5">
      <h2 className="text-sm font-semibold text-gray-700 mb-4">Recent Risk Alerts</h2>
      {!alerts.length && (
        <p className="text-sm text-gray-400">No alerts found.</p>
      )}
      <ul className="space-y-3">
        {alerts.map(alert => (
          <li key={alert.id} className="flex items-center justify-between text-sm">
            <span className="text-gray-700 font-medium">{alert.name}</span>
            <span className={`px-2 py-0.5 rounded-full text-xs font-medium ${
              alert.status === 'severe'
                ? 'bg-red-50 text-red-600'
                : 'bg-yellow-50 text-yellow-600'
            }`}>
              {alert.status}
            </span>
            <span className="text-gray-400">{alert.updatedAt ? formatDate(alert.updatedAt) : '—'}</span>
          </li>
        ))}
      </ul>
    </div>
  )
}
