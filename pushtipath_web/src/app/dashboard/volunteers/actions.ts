'use server'

import { revalidatePath } from 'next/cache'
import { Timestamp } from 'firebase-admin/firestore'
import { adminDb } from '@/lib/firebase/admin'
import { getCurrentUser } from '@/lib/auth/middleware'
import { canAccessFeature } from '@/lib/auth/permissions'

/**
 * Assigns a task to a volunteer. Creates a `tasks` document in the exact shape
 * the Flutter `TaskService` reads (`assignedVolunteers` arrayContains, `dueDate`
 * Timestamp, `status`, etc.). The `onTaskAssigned` Cloud Function fires on
 * create and delivers the FCM + in-app notification to the volunteer.
 */
export async function assignVolunteerTask(input: {
  volunteerId: string
  title: string
  description: string
  dueDate: string // ISO date (yyyy-mm-dd or full ISO)
}) {
  try {
    const currentUser = await getCurrentUser()
    if (!currentUser) return { error: 'Unauthorized' }
    if (!canAccessFeature(currentUser.role, 'volunteers')) {
      return { error: 'You do not have permission to assign volunteer tasks' }
    }

    const title = input.title?.trim()
    const description = input.description?.trim() ?? ''
    if (!input.volunteerId) return { error: 'Volunteer is required' }
    if (!title) return { error: 'Task title is required' }

    const due = new Date(input.dueDate)
    if (Number.isNaN(due.getTime())) return { error: 'A valid due date is required' }

    const db = adminDb()

    // Guard: the target must actually be a volunteer.
    const volSnap = await db.collection('users').doc(input.volunteerId).get()
    if (!volSnap.exists) return { error: 'Volunteer not found' }
    const volRole = (volSnap.data()?.role ?? volSnap.data()?.role_id)?.toString()
    if (volRole !== 'volunteer') return { error: 'Selected user is not a volunteer' }

    const ref = await db.collection('tasks').add({
      title,
      description,
      createdBy: currentUser.id,
      createdByName: currentUser.fullName,
      assignedVolunteers: [input.volunteerId],
      childId: null,
      status: 'pending',
      dueDate: Timestamp.fromDate(due),
      createdAt: Timestamp.now(),
      updatedAt: Timestamp.now(),
      areaId: null,
      completionPercentage: 0,
    })

    await db.collection('activity_logs').add({
      user_id: currentUser.id,
      action: 'CREATE',
      entity_type: 'tasks',
      entity_id: ref.id,
      new_values: { title, assigned_to: input.volunteerId },
      created_at: new Date().toISOString(),
    })

    revalidatePath('/dashboard/volunteers')
    return { success: true, taskId: ref.id }
  } catch (error) {
    console.error('Error assigning volunteer task:', error)
    return { error: 'An unexpected error occurred' }
  }
}
