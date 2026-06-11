'use server'

import { revalidatePath } from 'next/cache'
import { adminDb } from '@/lib/firebase/admin'
import { getCurrentUser } from '@/lib/auth/middleware'
import { hasPermission } from '@/lib/auth/permissions'

async function requireContentWrite() {
  const user = await getCurrentUser()
  if (!user) return { error: 'Unauthorized' as const, user: null }
  if (!hasPermission(user.role, 'content:create')) {
    return { error: 'No permission to manage content' as const, user: null }
  }
  return { error: null, user }
}

// ═══════════════════════════════════════════════════════════════════════════════
// RECIPES
// ═══════════════════════════════════════════════════════════════════════════════

export async function createRecipe(data: {
  title: string; emoji: string; hero_color: string; cost: string
  cook_time: string; tags: string[]; ingredients: string[]
  suitable_for: string[]; youtube_video_id: string; instructions: string
  sort_order: number
}) {
  const { error } = await requireContentWrite()
  if (error) return { error }
  if (!data.title.trim()) return { error: 'Title is required' }

  const now = new Date().toISOString()
  await adminDb().collection('recipes').add({
    ...data,
    title: data.title.trim(),
    is_active: true,
    created_at: now,
    updated_at: now,
  })

  revalidatePath('/dashboard/content/recipes')
  return { success: true }
}

export async function updateRecipe(id: string, data: {
  title: string; emoji: string; hero_color: string; cost: string
  cook_time: string; tags: string[]; ingredients: string[]
  suitable_for: string[]; youtube_video_id: string; instructions: string
  sort_order: number; is_active: boolean
}) {
  const { error } = await requireContentWrite()
  if (error) return { error }
  if (!data.title.trim()) return { error: 'Title is required' }

  await adminDb().collection('recipes').doc(id).update({
    ...data,
    title: data.title.trim(),
    updated_at: new Date().toISOString(),
  })

  revalidatePath('/dashboard/content/recipes')
  return { success: true }
}

export async function toggleRecipeActive(id: string, is_active: boolean) {
  const { error } = await requireContentWrite()
  if (error) return { error }
  await adminDb().collection('recipes').doc(id).update({
    is_active, updated_at: new Date().toISOString(),
  })
  revalidatePath('/dashboard/content/recipes')
  return { success: true }
}

export async function deleteRecipe(id: string) {
  const { error } = await requireContentWrite()
  if (error) return { error }
  await adminDb().collection('recipes').doc(id).update({
    is_active: false, updated_at: new Date().toISOString(),
  })
  revalidatePath('/dashboard/content/recipes')
  return { success: true }
}

// ═══════════════════════════════════════════════════════════════════════════════
// MODULES
// ═══════════════════════════════════════════════════════════════════════════════

export async function createModule(data: {
  module_number: number; title: string; subtitle: string
  icon_name: string; icon_color: string; sort_order: number
}) {
  const { error } = await requireContentWrite()
  if (error) return { error }
  if (!data.title.trim()) return { error: 'Title is required' }

  const now = new Date().toISOString()
  await adminDb().collection('educational_modules').add({
    ...data,
    is_active: true,
    lessons: [],
    created_at: now,
    updated_at: now,
  })

  revalidatePath('/dashboard/content/modules')
  return { success: true }
}

export async function updateModule(id: string, data: {
  module_number: number; title: string; subtitle: string
  icon_name: string; icon_color: string; sort_order: number; is_active: boolean
}) {
  const { error } = await requireContentWrite()
  if (error) return { error }
  if (!data.title.trim()) return { error: 'Title is required' }

  await adminDb().collection('educational_modules').doc(id).update({
    ...data,
    updated_at: new Date().toISOString(),
  })

  revalidatePath('/dashboard/content/modules')
  return { success: true }
}

export async function toggleModuleActive(id: string, is_active: boolean) {
  const { error } = await requireContentWrite()
  if (error) return { error }
  await adminDb().collection('educational_modules').doc(id).update({
    is_active, updated_at: new Date().toISOString(),
  })
  revalidatePath('/dashboard/content/modules')
  return { success: true }
}

// ─── Lesson types ─────────────────────────────────────────────────────────────

export type ContentSection = { heading: string; body: string }
export type Question = {
  question: string
  options: [string, string, string, string]
  correct_index: number
  explanation: string
  xp_reward: number
}
export type LessonPayload = {
  lesson_id: string
  title: string
  type: string
  duration_min: number
  sort_order: number
  youtube_video_id: string
  content_sections: ContentSection[]
  questions: Question[]
}

// Save a lesson (add if new, replace if lesson_id already exists)
export async function saveLesson(moduleId: string, lesson: LessonPayload, isNew: boolean) {
  const { error } = await requireContentWrite()
  if (error) return { error }

  if (!lesson.lesson_id.trim()) return { error: 'Lesson ID is required' }
  if (!lesson.title.trim()) return { error: 'Lesson title is required' }
  if (lesson.questions.length > 0) {
    for (const q of lesson.questions) {
      if (!q.question.trim()) return { error: 'All questions must have text' }
      if (q.options.some(o => !o.trim())) return { error: 'All answer options must be filled in' }
    }
  }

  const db = adminDb()
  const snap = await db.collection('educational_modules').doc(moduleId).get()
  if (!snap.exists) return { error: 'Module not found' }

  const existing = (snap.data()?.lessons ?? []) as LessonPayload[]

  let updated: LessonPayload[]
  if (isNew) {
    const alreadyExists = existing.some(l => l.lesson_id === lesson.lesson_id)
    if (alreadyExists) return { error: `Lesson ID "${lesson.lesson_id}" already exists in this module` }
    updated = [...existing, lesson]
  } else {
    updated = existing.map(l => l.lesson_id === lesson.lesson_id ? lesson : l)
  }

  // Sort by sort_order
  updated.sort((a, b) => a.sort_order - b.sort_order)

  await db.collection('educational_modules').doc(moduleId).update({
    lessons: updated,
    updated_at: new Date().toISOString(),
  })

  revalidatePath('/dashboard/content/modules')
  return { success: true }
}

export async function deleteLesson(moduleId: string, lessonId: string) {
  const { error } = await requireContentWrite()
  if (error) return { error }

  const db = adminDb()
  const snap = await db.collection('educational_modules').doc(moduleId).get()
  if (!snap.exists) return { error: 'Module not found' }

  const lessons = ((snap.data()?.lessons ?? []) as LessonPayload[])
    .filter(l => l.lesson_id !== lessonId)

  await db.collection('educational_modules').doc(moduleId).update({
    lessons, updated_at: new Date().toISOString(),
  })

  revalidatePath('/dashboard/content/modules')
  return { success: true }
}
