import { requirePermission } from '@/lib/auth/middleware'
import { adminDb } from '@/lib/firebase/admin'
import { BarChart3, Users, Baby, AlertTriangle, TrendingUp, MapPin } from 'lucide-react'
import ReportsClient from '@/components/reports/reports-client'

function startOfMonth(monthsAgo: number): Date {
  const d = new Date()
  d.setDate(1)
  d.setHours(0, 0, 0, 0)
  d.setMonth(d.getMonth() - monthsAgo)
  return d
}

function monthLabel(d: Date) {
  return d.toLocaleString('en-BD', { month: 'short', year: '2-digit' })
}

export default async function ReportsPage() {
  await requirePermission('reports:read')
  const db = adminDb()

  // Summary counts
  const [totalChildrenSnap, totalUsersSnap, redSnap, yellowSnap, greenSnap, chwSnap] = await Promise.all([
    db.collection('children').where('is_active', '==', true).count().get(),
    db.collection('users').where('isActive', '==', true).count().get(),
    db.collection('children').where('current_risk_status', '==', 'red').count().get(),
    db.collection('children').where('current_risk_status', '==', 'yellow').count().get(),
    db.collection('children').where('current_risk_status', '==', 'green').count().get(),
    db.collection('users').where('role', '==', 'chw').where('isActive', '==', true).count().get(),
  ])

  const totalChildren = totalChildrenSnap.data().count
  const totalUsers = totalUsersSnap.data().count
  const severe = redSnap.data().count
  const moderate = yellowSnap.data().count
  const normal = greenSnap.data().count
  const totalChws = chwSnap.data().count

  // Monthly trends — last 6 months
  const months: { label: string; children: number; scans: number }[] = []
  for (let i = 5; i >= 0; i--) {
    const from = startOfMonth(i)
    const to = startOfMonth(i - 1)
    const fromStr = from.toISOString()
    const toStr = to.toISOString()

    const [childSnap, scanSnap] = await Promise.all([
      db.collection('children')
        .where('created_at', '>=', fromStr)
        .where('created_at', '<', toStr)
        .count().get().catch(() => ({ data: () => ({ count: 0 }) })),
      db.collectionGroup('scans')
        .where('created_at', '>=', fromStr)
        .where('created_at', '<', toStr)
        .count().get().catch(() => ({ data: () => ({ count: 0 }) })),
    ])
    months.push({ label: monthLabel(from), children: childSnap.data().count, scans: scanSnap.data().count })
  }

  // Area-wise breakdown — top 10 areas by children
  const areasSnap = await db.collection('areas').where('is_active', '==', true).get()
  const areaBreakdown: { name: string; severe: number; moderate: number; normal: number; total: number }[] = []

  for (const areaDoc of areasSnap.docs.slice(0, 10)) {
    const areaId = areaDoc.id
    const areaName = areaDoc.data().name as string

    const [aRed, aYellow, aGreen] = await Promise.all([
      db.collection('children').where('area_id', '==', areaId).where('current_risk_status', '==', 'red').count().get().catch(() => ({ data: () => ({ count: 0 }) })),
      db.collection('children').where('area_id', '==', areaId).where('current_risk_status', '==', 'yellow').count().get().catch(() => ({ data: () => ({ count: 0 }) })),
      db.collection('children').where('area_id', '==', areaId).where('current_risk_status', '==', 'green').count().get().catch(() => ({ data: () => ({ count: 0 }) })),
    ])
    const s = aRed.data().count, m = aYellow.data().count, n = aGreen.data().count
    if (s + m + n > 0) {
      areaBreakdown.push({ name: areaName, severe: s, moderate: m, normal: n, total: s + m + n })
    }
  }
  areaBreakdown.sort((a, b) => b.total - a.total)

  // CHW performance — assignments and last activity
  const chwUsersSnap = await db.collection('users').where('role', '==', 'chw').where('isActive', '==', true).limit(20).get()
  const chwPerformance: { name: string; mothers: number; children: number }[] = []

  for (const chwDoc of chwUsersSnap.docs) {
    const chwId = chwDoc.id
    const chwName = (chwDoc.data().fullName ?? chwDoc.data().full_name ?? 'Unknown') as string

    const [assignSnap] = await Promise.all([
      db.collection('chw_assignments').where('chw_id', '==', chwId).where('is_active', '==', true).count().get().catch(() => ({ data: () => ({ count: 0 }) })),
    ])
    const mothers = assignSnap.data().count
    if (mothers > 0) {
      chwPerformance.push({ name: chwName, mothers, children: 0 })
    }
  }

  const riskPct = (n: number) => totalChildren > 0 ? ((n / totalChildren) * 100).toFixed(1) : '0'

  return (
    <div className="space-y-8">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-gray-900">Reports & Analytics</h1>
          <p className="text-sm text-gray-500 mt-1">Comprehensive nutrition program metrics</p>
        </div>
        <ReportsClient months={months} areaBreakdown={areaBreakdown} chwPerformance={chwPerformance}
          summary={{ totalChildren, totalUsers, severe, moderate, normal, totalChws }} />
      </div>

      {/* Summary cards */}
      <div className="grid grid-cols-2 xl:grid-cols-4 gap-4">
        <StatCard icon={Baby} label="Total Children" value={totalChildren} color="blue" />
        <StatCard icon={Users} label="Active CHWs" value={totalChws} color="green" />
        <StatCard icon={AlertTriangle} label="Severe (SAM)" value={severe} color="red" />
        <StatCard icon={TrendingUp} label="Moderate (MAM)" value={moderate} color="yellow" />
      </div>

      {/* Nutrition breakdown */}
      <div className="bg-white rounded-xl border border-gray-200 p-6">
        <div className="flex items-center gap-2 mb-6">
          <BarChart3 className="w-5 h-5 text-gray-500" />
          <h2 className="font-semibold text-gray-800">Nutrition Status Breakdown</h2>
        </div>
        <div className="space-y-4">
          <RiskBar label="Severe Malnutrition (SAM)" count={severe} pct={riskPct(severe)} color="bg-red-500" />
          <RiskBar label="Moderate Malnutrition (MAM)" count={moderate} pct={riskPct(moderate)} color="bg-yellow-400" />
          <RiskBar label="Normal" count={normal} pct={riskPct(normal)} color="bg-green-500" />
        </div>
      </div>

      {/* Monthly trend */}
      <div className="bg-white rounded-xl border border-gray-200 p-6">
        <h2 className="font-semibold text-gray-800 mb-4">Monthly Activity (Last 6 Months)</h2>
        <div className="overflow-x-auto">
          <table className="w-full text-sm">
            <thead>
              <tr className="text-left text-gray-400 text-xs uppercase border-b border-gray-100">
                <th className="pb-3">Month</th>
                <th className="pb-3 text-right">New Children</th>
                <th className="pb-3 text-right">AI Scans</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-gray-50">
              {months.map(m => (
                <tr key={m.label} className="hover:bg-gray-50">
                  <td className="py-2.5 text-gray-700 font-medium">{m.label}</td>
                  <td className="py-2.5 text-right text-gray-600">{m.children}</td>
                  <td className="py-2.5 text-right text-gray-600">{m.scans}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>

      {/* Area breakdown */}
      {areaBreakdown.length > 0 && (
        <div className="bg-white rounded-xl border border-gray-200 p-6">
          <div className="flex items-center gap-2 mb-4">
            <MapPin className="w-5 h-5 text-gray-500" />
            <h2 className="font-semibold text-gray-800">Area-wise Malnutrition</h2>
          </div>
          <div className="overflow-x-auto">
            <table className="w-full text-sm">
              <thead>
                <tr className="text-left text-gray-400 text-xs uppercase border-b border-gray-100">
                  <th className="pb-3">Area</th>
                  <th className="pb-3 text-right text-red-500">Severe</th>
                  <th className="pb-3 text-right text-yellow-500">Moderate</th>
                  <th className="pb-3 text-right text-green-500">Normal</th>
                  <th className="pb-3 text-right">Total</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-50">
                {areaBreakdown.map(a => (
                  <tr key={a.name} className="hover:bg-gray-50">
                    <td className="py-2.5 text-gray-700 font-medium">{a.name}</td>
                    <td className="py-2.5 text-right text-red-600">{a.severe}</td>
                    <td className="py-2.5 text-right text-yellow-600">{a.moderate}</td>
                    <td className="py-2.5 text-right text-green-600">{a.normal}</td>
                    <td className="py-2.5 text-right text-gray-700 font-semibold">{a.total}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      )}

      {/* CHW performance */}
      {chwPerformance.length > 0 && (
        <div className="bg-white rounded-xl border border-gray-200 p-6">
          <div className="flex items-center gap-2 mb-4">
            <Users className="w-5 h-5 text-gray-500" />
            <h2 className="font-semibold text-gray-800">CHW Performance</h2>
          </div>
          <div className="overflow-x-auto">
            <table className="w-full text-sm">
              <thead>
                <tr className="text-left text-gray-400 text-xs uppercase border-b border-gray-100">
                  <th className="pb-3">CHW Name</th>
                  <th className="pb-3 text-right">Assigned Mothers</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-50">
                {chwPerformance.map(c => (
                  <tr key={c.name} className="hover:bg-gray-50">
                    <td className="py-2.5 text-gray-700 font-medium">{c.name}</td>
                    <td className="py-2.5 text-right text-gray-600">{c.mothers}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      )}
    </div>
  )
}

function StatCard({ icon: Icon, label, value, color }: {
  icon: React.ElementType; label: string; value: number; color: string
}) {
  const colors: Record<string, string> = {
    blue: 'bg-blue-50 text-blue-600', green: 'bg-green-50 text-green-600',
    red: 'bg-red-50 text-red-600', yellow: 'bg-yellow-50 text-yellow-600',
  }
  return (
    <div className="bg-white rounded-xl border border-gray-200 p-5">
      <div className={`w-10 h-10 rounded-lg flex items-center justify-center mb-3 ${colors[color]}`}>
        <Icon className="w-5 h-5" />
      </div>
      <div className="text-2xl font-bold text-gray-900">{value.toLocaleString()}</div>
      <div className="text-sm text-gray-500 mt-0.5">{label}</div>
    </div>
  )
}

function RiskBar({ label, count, pct, color }: { label: string; count: number; pct: string; color: string }) {
  return (
    <div>
      <div className="flex justify-between text-sm mb-1">
        <span className="text-gray-700 font-medium">{label}</span>
        <span className="text-gray-500">{count} children ({pct}%)</span>
      </div>
      <div className="w-full bg-gray-100 rounded-full h-3">
        <div className={`${color} h-3 rounded-full transition-all`} style={{ width: `${pct}%` }} />
      </div>
    </div>
  )
}
