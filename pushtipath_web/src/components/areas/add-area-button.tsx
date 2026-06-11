'use client'

import { useState } from 'react'
import { Plus } from 'lucide-react'
import AddAreaDialog from './add-area-dialog'
import type { UserRole } from '@/lib/auth/permissions'

interface AddAreaButtonProps {
  currentUserRole: UserRole
}

export default function AddAreaButton({ currentUserRole }: AddAreaButtonProps) {
  const [isOpen, setIsOpen] = useState(false)

  return (
    <>
      <button
        onClick={() => setIsOpen(true)}
        className="btn-primary flex items-center gap-2"
      >
        <Plus className="w-4 h-4" />
        Add Area
      </button>

      {isOpen && (
        <AddAreaDialog
          currentUserRole={currentUserRole}
          onClose={() => setIsOpen(false)}
        />
      )}
    </>
  )
}
