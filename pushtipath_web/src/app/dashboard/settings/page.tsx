import { requireAuth } from '@/lib/auth/middleware'
import { Shield, Database, Bell, Globe } from 'lucide-react'

export default async function SettingsPage() {
  await requireAuth()

  return (
    <div className="space-y-6 max-w-3xl">
      <div>
        <h1 className="text-2xl font-bold text-gray-900">Settings</h1>
        <p className="text-sm text-gray-500 mt-1">System configuration and administration</p>
      </div>

      <Section icon={Shield} title="Security" description="Authentication and access control settings">
        <SettingRow label="Session Duration" value="5 days" note="All sessions expire after 5 days of inactivity" />
        <SettingRow label="Password Policy" value="Minimum 6 characters" note="Set via Firebase Authentication console" />
        <SettingRow label="Multi-factor Authentication" value="Not enabled" note="Enable in Firebase Console → Authentication → Sign-in method" />
      </Section>

      <Section icon={Database} title="Database" description="Firestore configuration">
        <SettingRow label="Project ID" value="pustipath" note="Firebase project identifier" />
        <SettingRow label="Database" value="(default)" note="Cloud Firestore default database" />
        <SettingRow label="Security Rules" value="Development mode (open)" note="Tighten rules before going to production" />
      </Section>

      <Section icon={Bell} title="Notifications" description="Alert and notification configuration">
        <SettingRow label="At-Risk Alerts" value="Active" note="Mothers with red/yellow status trigger dashboard alerts" />
        <SettingRow label="Push Notifications" value="Not configured" note="Requires Firebase Cloud Messaging setup" />
      </Section>

      <Section icon={Globe} title="Localization" description="Language and regional settings">
        <SettingRow label="Dashboard Language" value="English" note="Web dashboard is English-only" />
        <SettingRow label="Mobile App Language" value="Bengali / English" note="Configurable per user in the mobile app" />
        <SettingRow label="Geographic Scope" value="Bangladesh" note="Location data sourced from BD administrative divisions" />
      </Section>

      <div className="bg-amber-50 border border-amber-200 rounded-xl p-4 text-sm text-amber-800">
        <strong>Note:</strong> Most system settings are managed via the{' '}
        <a
          href="https://console.firebase.google.com/project/pustipath"
          target="_blank"
          rel="noreferrer"
          className="underline hover:text-amber-900"
        >
          Firebase Console
        </a>
        . Contact a technical administrator to modify core configuration.
      </div>
    </div>
  )
}

function Section({ icon: Icon, title, description, children }: {
  icon: React.ElementType; title: string; description: string; children: React.ReactNode
}) {
  return (
    <div className="bg-white rounded-xl border border-gray-200 overflow-hidden">
      <div className="px-6 py-4 border-b border-gray-100 flex items-center gap-3">
        <div className="w-9 h-9 bg-primary-50 rounded-lg flex items-center justify-center">
          <Icon className="w-5 h-5 text-primary" />
        </div>
        <div>
          <h2 className="font-semibold text-gray-800 text-sm">{title}</h2>
          <p className="text-xs text-gray-400">{description}</p>
        </div>
      </div>
      <div className="divide-y divide-gray-50">{children}</div>
    </div>
  )
}

function SettingRow({ label, value, note }: { label: string; value: string; note: string }) {
  return (
    <div className="px-6 py-4 flex items-start justify-between gap-4">
      <div>
        <div className="text-sm font-medium text-gray-700">{label}</div>
        <div className="text-xs text-gray-400 mt-0.5">{note}</div>
      </div>
      <div className="text-sm text-gray-600 font-mono bg-gray-50 px-3 py-1 rounded-lg whitespace-nowrap flex-shrink-0">
        {value}
      </div>
    </div>
  )
}
