import { notFound } from 'next/navigation'
import Link from 'next/link'
import { adminDb } from '@/lib/firebase/admin'
import { cn, formatDate, formatAge, nutritionStatusColor } from '@/lib/utils'
import GrowthChart from '@/components/children/growth-chart'

// Maps Flutter risk class → nutrition_status string for display
function riskToStatus(risk: string | undefined): 'normal' | 'moderate' | 'severe' {
  if (risk === 'red') return 'severe'
  if (risk === 'yellow') return 'moderate'
  return 'normal'
}

export default async function ChildDetailPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params
  const db = adminDb()

  const childSnap = await db.collection('children').doc(id).get()
  if (!childSnap.exists) notFound()

  const childData = childSnap.data()!

  const [metricsSnap, scansSnap, motherSnap, areaSnap] = await Promise.all([
    db.collection('children').doc(id).collection('metrics')
      .orderBy('measured_at', 'desc')
      .get()
      .catch(() => ({ docs: [] as FirebaseFirestore.QueryDocumentSnapshot[] })),
    db.collection('children').doc(id).collection('scans')
      .orderBy('created_at', 'desc')
      .get()
      .catch(() => ({ docs: [] as FirebaseFirestore.QueryDocumentSnapshot[] })),
    childData.mother_id
      ? db.collection('users').doc(childData.mother_id as string).get().catch(() => null)
      : Promise.resolve(null),
    childData.area_id
      ? db.collection('areas').doc(childData.area_id as string).get().catch(() => null)
      : Promise.resolve(null),
  ])

  const metrics = metricsSnap.docs.map(d => ({ id: d.id, ...d.data() }))
  const scans = scansSnap.docs.map(d => ({ id: d.id, ...d.data() }))

  const motherData = motherSnap?.exists ? motherSnap.data()! : null
  const mother = motherData
    ? {
        full_name: (motherData.fullName ?? motherData.full_name ?? '') as string,
        phone: (motherData.phoneNumber ?? motherData.phone_number) as string | undefined,
        email: motherData.email as string | undefined,
      }
    : null

  const areaData = areaSnap?.exists ? areaSnap.data()! : null
  const area = areaData
    ? { name: areaData.name as string, region: areaData.region as string | undefined }
    : null

  const latestMetric = metrics[0] as Record<string, unknown> | undefined
  const nutritionStatus = riskToStatus(childData.current_risk_status as string | undefined)

  const dob = new Date(childData.date_of_birth as string)
  const ageMonths = latestMetric?.age_months as number | undefined
  const computedAgeMonths = Math.floor((Date.now() - dob.getTime()) / (1000 * 60 * 60 * 24 * 30))
  const ageDisplay = ageMonths != null
    ? formatAge(ageMonths)
    : `${computedAgeMonths}m (est.)`

  return (
    <div className="space-y-6">
      <Link href="/dashboard/children" className="text-sm text-teal-600 hover:underline">
        ← Back to Children
      </Link>

      <div className="bg-white rounded-xl border border-gray-200 p-6">
        <div className="flex items-start justify-between gap-4 flex-wrap">
          <div>
            <h1 className="text-2xl font-bold text-gray-900">{childData.name as string}</h1>
            <p className="text-sm text-gray-500 mt-1 capitalize">
              {childData.gender as string} · {ageDisplay} · {(childData.village as string | undefined) ?? 'Village unknown'}
            </p>
          </div>
          <span className={cn(
            'px-3 py-1 rounded-full text-sm font-medium',
            nutritionStatusColor(nutritionStatus)
          )}>
            {nutritionStatus}
          </span>
        </div>

        <div className="grid grid-cols-2 sm:grid-cols-4 gap-4 mt-6">
          <InfoCell label="Mother" value={mother?.full_name ?? '—'} />
          <InfoCell label="Phone" value={mother?.phone ?? '—'} />
          <InfoCell label="Area" value={area ? `${area.name}${area.region ? `, ${area.region}` : ''}` : '—'} />
          <InfoCell label="Registered" value={formatDate(childData.created_at as string)} />
        </div>
      </div>

      {latestMetric && (
        <div className="grid grid-cols-2 sm:grid-cols-4 gap-4">
          <MetricCard label="Weight" value={latestMetric.weight_kg != null ? `${latestMetric.weight_kg} kg` : '—'} />
          <MetricCard label="Height" value={latestMetric.height_cm != null ? `${latestMetric.height_cm} cm` : '—'} />
          <MetricCard label="MUAC" value={latestMetric.muac_cm != null ? `${latestMetric.muac_cm} cm` : '—'} />
          <MetricCard label="Age" value={ageMonths != null ? formatAge(ageMonths) : ageDisplay} />
        </div>
      )}

      {metrics.length > 1
        ? <GrowthChart metrics={metrics} />
        : metrics.length === 1 && (
            <div className="bg-blue-50 border border-blue-100 rounded-xl px-5 py-3 text-sm text-blue-600">
              At least 2 measurements needed to show the growth chart.
            </div>
          )
      }

      <Section title="Anthropometric History">
        {metrics.length === 0 ? (
          <Empty>No measurements recorded yet.</Empty>
        ) : (
          <table className="w-full text-sm">
            <thead className="bg-gray-50 text-gray-500 text-xs uppercase">
              <tr>
                <th className="text-left px-4 py-3">Date</th>
                <th className="text-left px-4 py-3">Weight (kg)</th>
                <th className="text-left px-4 py-3">Height (cm)</th>
                <th className="text-left px-4 py-3">MUAC (cm)</th>
                <th className="text-left px-4 py-3">Age</th>
                <th className="text-left px-4 py-3">Status</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-gray-100">
              {metrics.map((m: Record<string, unknown>) => {
                const mStatus = riskToStatus(m.risk_class as string | undefined)
                return (
                  <tr key={m.id as string} className="hover:bg-gray-50">
                    <td className="px-4 py-3 text-gray-600">{formatDate(m.recorded_at as string)}</td>
                    <td className="px-4 py-3 text-gray-600">{(m.weight_kg as number | undefined) ?? '—'}</td>
                    <td className="px-4 py-3 text-gray-600">{(m.height_cm as number | undefined) ?? '—'}</td>
                    <td className="px-4 py-3 text-gray-600">{(m.muac_cm as number | undefined) ?? '—'}</td>
                    <td className="px-4 py-3 text-gray-600">{m.age_months != null ? formatAge(m.age_months as number) : '—'}</td>
                    <td className="px-4 py-3">
                      <span className={cn('px-2 py-0.5 rounded-full text-xs font-medium',
                        nutritionStatusColor(mStatus))}>
                        {mStatus}
                      </span>
                    </td>
                  </tr>
                )
              })}
            </tbody>
          </table>
        )}
      </Section>

      <Section title="AI Scan History">
        {scans.length === 0 ? (
          <Empty>No AI scans recorded yet.</Empty>
        ) : (
          <table className="w-full text-sm">
            <thead className="bg-gray-50 text-gray-500 text-xs uppercase">
              <tr>
                <th className="text-left px-4 py-3">Date</th>
                <th className="text-left px-4 py-3">Risk Score</th>
                <th className="text-left px-4 py-3">Class</th>
                <th className="text-left px-4 py-3">CHW Override</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-gray-100">
              {scans.map((scan: Record<string, unknown>) => {
                const score = (scan.malnutrition_risk_score as number | undefined) ?? 0
                const cls = scan.predicted_class as string | undefined
                return (
                  <tr key={scan.id as string} className="hover:bg-gray-50">
                    <td className="px-4 py-3 text-gray-600">{formatDate(scan.created_at as string)}</td>
                    <td className="px-4 py-3">
                      <div className="flex items-center gap-2">
                        <div className="w-20 bg-gray-200 rounded-full h-1.5">
                          <div
                            className={cn('h-1.5 rounded-full',
                              score > 0.7 ? 'bg-red-500' : score > 0.4 ? 'bg-yellow-500' : 'bg-green-500')}
                            style={{ width: `${score * 100}%` }}
                          />
                        </div>
                        <span className="text-gray-600">{(score * 100).toFixed(0)}%</span>
                      </div>
                    </td>
                    <td className="px-4 py-3">
                      <span className={cn('px-2 py-0.5 rounded-full text-xs font-medium',
                        cls === 'red' ? 'bg-red-50 text-red-600' :
                        cls === 'yellow' ? 'bg-yellow-50 text-yellow-600' :
                        'bg-green-50 text-green-600')}>
                        {cls ?? 'green'}
                      </span>
                    </td>
                    <td className="px-4 py-3 text-gray-600">
                      {scan.chw_override ? (scan.chw_override_status as string | undefined) ?? 'Yes' : '—'}
                    </td>
                  </tr>
                )
              })}
            </tbody>
          </table>
        )}
      </Section>
    </div>
  )
}

function InfoCell({ label, value }: { label: string; value: string }) {
  return (
    <div>
      <p className="text-xs text-gray-400 uppercase tracking-wide">{label}</p>
      <p className="text-sm font-medium text-gray-800 mt-0.5">{value}</p>
    </div>
  )
}

function MetricCard({ label, value }: { label: string; value: string }) {
  return (
    <div className="bg-white rounded-xl border border-gray-200 p-4">
      <p className="text-xs text-gray-400 uppercase tracking-wide">{label}</p>
      <p className="text-2xl font-bold text-gray-800 mt-1">{value}</p>
    </div>
  )
}

function Section({ title, children }: { title: string; children: React.ReactNode }) {
  return (
    <div className="bg-white rounded-xl border border-gray-200 overflow-hidden">
      <div className="px-5 py-4 border-b border-gray-100">
        <h2 className="text-sm font-semibold text-gray-700">{title}</h2>
      </div>
      <div className="overflow-x-auto">{children}</div>
    </div>
  )
}

function Empty({ children }: { children: React.ReactNode }) {
  return <p className="px-5 py-8 text-sm text-gray-400 text-center">{children}</p>
}
