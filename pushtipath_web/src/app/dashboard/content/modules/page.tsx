import { requirePermission } from '@/lib/auth/middleware'
import { adminDb } from '@/lib/firebase/admin'
import ModulesCmsClient from './modules-client'
import type { LessonPayload } from '../actions'

export default async function ModulesCmsPage() {
  await requirePermission('content:read')
  const db = adminDb()

  const snap = await db.collection('educational_modules').orderBy('sort_order').get()
  const modules = snap.docs.map(doc => {
    const d = doc.data()
    // Ensure every lesson has a questions array (older docs may not have it)
    const lessons: LessonPayload[] = ((d.lessons as LessonPayload[] | undefined) ?? []).map(l => ({
      ...l,
      questions: l.questions ?? [],
      content_sections: l.content_sections ?? [],
    }))
    return {
      id: doc.id,
      module_number: (d.module_number as number) ?? 0,
      title: (d.title as string) ?? '',
      subtitle: (d.subtitle as string) ?? '',
      icon_name: (d.icon_name as string) ?? 'book',
      icon_color: (d.icon_color as string) ?? '#16A34A',
      is_active: (d.is_active as boolean) ?? true,
      sort_order: (d.sort_order as number) ?? 99,
      lessons,
    }
  })

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-gray-900">Educational Modules</h1>
        <p className="text-sm text-gray-500 mt-1">
          Manage the Super Mom Academy learning modules shown in the mobile app
        </p>
      </div>
      <ModulesCmsClient modules={modules} />
    </div>
  )
}
