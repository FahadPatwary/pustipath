import { requirePermission } from '@/lib/auth/middleware'
import { adminDb } from '@/lib/firebase/admin'
import RecipesCmsClient from './recipes-client'

export default async function RecipesCmsPage() {
  await requirePermission('content:read')
  const db = adminDb()

  const snap = await db.collection('recipes').orderBy('sort_order').get()
  const recipes = snap.docs.map(doc => ({
    id: doc.id,
    ...(doc.data() as {
      title: string; emoji: string; hero_color: string; cost: string
      cook_time: string; tags: string[]; ingredients: string[]
      suitable_for: string[]; youtube_video_id: string; instructions: string
      is_active: boolean; sort_order: number
    }),
  }))

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-gray-900">Recipe Management</h1>
        <p className="text-sm text-gray-500 mt-1">
          Add, edit, and toggle recipes shown in the mobile app
        </p>
      </div>
      <RecipesCmsClient recipes={recipes} />
    </div>
  )
}
