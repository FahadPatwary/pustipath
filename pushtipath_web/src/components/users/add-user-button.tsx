'use client'

import { useState } from 'react'
import { Plus } from 'lucide-react'
import AddUserDialog from './add-user-dialog'
import type { UserRole } from '@/lib/auth/permissions'

interface AddUserButtonProps {
  currentUserRole: UserRole
  creatableRoles: string[]
}

export default function AddUserButton({ currentUserRole, creatableRoles }: AddUserButtonProps) {
  const [isOpen, setIsOpen] = useState(false)

  return (
    <>
      <button
        onClick={() => setIsOpen(true)}
        className="btn-primary flex items-center gap-2"
      >
        <Plus className="w-4 h-4" />
        Add User
      </button>

      {isOpen && (
        <AddUserDialog
          currentUserRole={currentUserRole}
          creatableRoles={creatableRoles}
          onClose={() => setIsOpen(false)}
        />
      )}
    </>
  )
}
