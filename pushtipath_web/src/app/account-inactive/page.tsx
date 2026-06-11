import Link from 'next/link'
import { UserX } from 'lucide-react'

export default function AccountInactivePage() {
  return (
    <div className="min-h-screen flex items-center justify-center bg-gray-50 p-4">
      <div className="text-center max-w-md">
        <div className="inline-flex items-center justify-center w-16 h-16 bg-yellow-100 rounded-full mb-4">
          <UserX className="w-8 h-8 text-yellow-600" />
        </div>
        
        <h1 className="text-3xl font-bold text-text-primary mb-2">Account Inactive</h1>
        <p className="text-text-secondary mb-6">
          Your account has been deactivated. Please contact your administrator to reactivate your account.
        </p>

        <Link href="/login" className="btn-primary">
          Back to Login
        </Link>
      </div>
    </div>
  )
}
