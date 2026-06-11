import { NextRequest, NextResponse } from 'next/server'
import { getCurrentUser } from '@/lib/auth/middleware'
import { adminDb } from '@/lib/firebase/admin'

export async function GET(request: NextRequest) {
  try {
    const user = await getCurrentUser()
    if (!user) return NextResponse.json({ error: 'Unauthorized' }, { status: 401 })

    const q = request.nextUrl.searchParams.get('q')?.trim().toLowerCase()
    if (!q || q.length < 2) return NextResponse.json({ results: [] })

    const db = adminDb()
    const results: { type: string; id: string; label: string; sub: string; href: string }[] = []

    // Search children by name (prefix match via Firestore range query)
    const [childrenSnap, usersSnap] = await Promise.all([
      db.collection('children')
        .where('is_active', '==', true)
        .orderBy('name')
        .startAt(q.charAt(0).toUpperCase() + q.slice(1))
        .endAt(q.charAt(0).toUpperCase() + q.slice(1) + '')
        .limit(5)
        .get()
        .catch(() => ({ docs: [] as FirebaseFirestore.QueryDocumentSnapshot[] })),

      db.collection('users')
        .where('isActive', '==', true)
        .orderBy('fullName')
        .startAt(q.charAt(0).toUpperCase() + q.slice(1))
        .endAt(q.charAt(0).toUpperCase() + q.slice(1) + '')
        .limit(5)
        .get()
        .catch(() => ({ docs: [] as FirebaseFirestore.QueryDocumentSnapshot[] })),
    ])

    for (const doc of childrenSnap.docs) {
      const data = doc.data()
      results.push({
        type: 'child',
        id: doc.id,
        label: data.name as string,
        sub: `Child · ${(data.current_risk_status as string | undefined) ?? 'unknown'}`,
        href: `/dashboard/children/${doc.id}`,
      })
    }

    for (const doc of usersSnap.docs) {
      const data = doc.data()
      const name = (data.fullName ?? data.full_name ?? '') as string
      if (!name.toLowerCase().includes(q)) continue
      results.push({
        type: 'user',
        id: doc.id,
        label: name,
        sub: `${(data.role as string | undefined) ?? 'user'} · ${(data.email as string | undefined) ?? ''}`,
        href: `/dashboard/users`,
      })
    }

    return NextResponse.json({ results: results.slice(0, 8) })
  } catch (error) {
    console.error('Search error:', error)
    return NextResponse.json({ results: [] })
  }
}
