import Link from 'next/link'
import { ShieldAlert } from 'lucide-react'
import SignOutButton from '@/components/auth/sign-out-button'

export default function UnauthorizedPage() {
  return (
    <div className="min-h-screen flex items-center justify-center bg-gray-50 p-4">
      <div className="text-center max-w-md">
        <div className="inline-flex items-center justify-center w-16 h-16 bg-red-100 rounded-full mb-4">
          <ShieldAlert className="w-8 h-8 text-red-600" />
        </div>
        
        <h1 className="text-3xl font-bold text-text-primary mb-2">Access Denied</h1>
        <p className="text-text-secondary mb-6">
          You do not have permission to access this page. Please contact your administrator if you believe this is an error.
        </p>

        <div className="flex flex-col sm:flex-row gap-3 justify-center">
          <Link href="/dashboard" className="btn-primary">
            Go to Dashboard
          </Link>
          <SignOutButton />
        </div>
      </div>
    </div>
  )
}
