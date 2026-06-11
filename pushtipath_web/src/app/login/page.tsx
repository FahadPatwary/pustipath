import { redirect } from 'next/navigation'
import { getCurrentUser } from '@/lib/auth/middleware'
import LoginForm from '@/components/auth/login-form'

export default async function LoginPage() {
  // If user already has a valid session, go straight to dashboard.
  // This is the ONLY safe place to do this check because getCurrentUser()
  // calls verifySessionCookie() (full validation), unlike the middleware
  // which can only check cookie presence.
  const user = await getCurrentUser()
  if (user) redirect('/dashboard')

  return (
    <div className="min-h-screen flex items-center justify-center bg-gradient-to-br from-primary-50 to-white p-4">
      <div className="w-full max-w-md">
        <div className="text-center mb-8">
          <h1 className="text-4xl font-bold text-primary mb-2">PustiPath</h1>
          <p className="text-text-secondary">Health Dashboard</p>
        </div>

        <div className="card p-8">
          <h2 className="text-2xl font-bold text-text-primary mb-6">Sign In</h2>
          <LoginForm />
        </div>

        <div className="text-center mt-6 text-sm text-text-secondary">
          <p>© 2026 PustiPath. All rights reserved.</p>
        </div>
      </div>
    </div>
  )
}
