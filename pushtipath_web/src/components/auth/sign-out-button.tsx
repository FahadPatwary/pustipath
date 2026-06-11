'use client'

import { useState } from 'react'
import { useRouter } from 'next/navigation'
import { signOut } from 'firebase/auth'
import { clientAuth } from '@/lib/firebase/client'

/**
 * Real sign-out: clears the Firebase client session AND the httpOnly
 * `__session` cookie (via the API route), then sends the user to /login.
 * A plain <Link href="/login"> does NOT log out — the cookie remains and the
 * user is bounced straight back.
 */
export default function SignOutButton({
  className = 'btn-secondary',
  children = 'Sign Out',
}: {
  className?: string
  children?: React.ReactNode
}) {
  const router = useRouter()
  const [busy, setBusy] = useState(false)

  const handleSignOut = async () => {
    setBusy(true)
    try {
      await signOut(clientAuth).catch(() => {})
      await fetch('/api/auth/session', { method: 'DELETE' })
    } finally {
      // Hard navigation guarantees the cleared cookie is re-evaluated.
      window.location.href = '/login'
    }
  }

  return (
    <button onClick={handleSignOut} disabled={busy} className={className}>
      {busy ? 'Signing out…' : children}
    </button>
  )
}
