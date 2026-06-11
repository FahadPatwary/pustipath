import { cookies } from 'next/headers'
import { redirect } from 'next/navigation'
import { adminAuth, adminDb } from '@/lib/firebase/admin'
import type { UserRole, Permission } from './permissions'
import { hasPermission, canAccessFeature, getDataScope } from './permissions'

export interface AuthUser {
  id: string
  email?: string
  phone?: string
  role: UserRole
  fullName: string
  divisionId?: string
  districtId?: string
  status: 'active' | 'inactive' | 'suspended' | 'pending'
}

function docToUser(uid: string, data: FirebaseFirestore.DocumentData): AuthUser {
  return {
    id: uid,
    email: data.email as string | undefined,
    phone: (data.phoneNumber ?? data.phone_number) as string | undefined,
    role: data.role as UserRole,
    fullName: (data.fullName ?? data.full_name) as string,
    divisionId: (data.divisionId ?? data.division_id ?? data.division) as string | undefined,
    districtId: (data.districtId ?? data.district_id ?? data.district) as string | undefined,
    status: (data.isActive === false ? 'inactive' : data.status ?? 'active') as AuthUser['status'],
  }
}

export async function getCurrentUser(): Promise<AuthUser | null> {
  try {
    const cookieStore = await cookies()
    const sessionCookie = cookieStore.get('__session')?.value

    if (!sessionCookie) return null

    const decoded = await adminAuth().verifySessionCookie(sessionCookie, true)

    const snap = await adminDb().collection('users').doc(decoded.uid).get()

    if (!snap.exists) {
      console.error('[AUTH] No profile found for uid:', decoded.uid)
      return null
    }

    return docToUser(decoded.uid, snap.data()!)
  } catch (error) {
    console.error('[AUTH] getCurrentUser error:', error)
    return null
  }
}

export async function requireAuth(): Promise<AuthUser> {
  const user = await getCurrentUser()

  if (!user) redirect('/login')
  if (user.status !== 'active') redirect('/account-inactive')

  return user
}

export async function requireRole(allowedRoles: UserRole | UserRole[]): Promise<AuthUser> {
  const user = await requireAuth()
  const roles = Array.isArray(allowedRoles) ? allowedRoles : [allowedRoles]
  if (!roles.includes(user.role)) redirect('/unauthorized')
  return user
}

export async function requirePermission(
  requiredPermissions: Permission | Permission[]
): Promise<AuthUser> {
  const user = await requireAuth()
  const permissions = Array.isArray(requiredPermissions)
    ? requiredPermissions
    : [requiredPermissions]
  const hasAll = permissions.every(p => hasPermission(user.role, p))
  if (!hasAll) redirect('/unauthorized')
  return user
}

export async function requireFeatureAccess(feature: string): Promise<AuthUser> {
  const user = await requireAuth()
  if (!canAccessFeature(user.role, feature)) redirect('/unauthorized')
  return user
}

export async function canAccessArea(areaId: string): Promise<boolean> {
  const user = await getCurrentUser()
  if (!user) return false

  if (['super_admin', 'health_admin', 'data_analyst', 'gov_official'].includes(user.role)) {
    return true
  }

  if (user.role === 'chw') {
    const snap = await adminDb()
      .collection('chw_area_assignments')
      .where('chw_id', '==', user.id)
      .where('area_id', '==', areaId)
      .where('is_active', '==', true)
      .limit(1)
      .get()
    return !snap.empty
  }

  return false
}

export async function canAccessChild(childId: string): Promise<boolean> {
  const user = await getCurrentUser()
  if (!user) return false

  if (['super_admin', 'health_admin', 'data_analyst'].includes(user.role)) return true

  if (user.role === 'chw') {
    const childSnap = await adminDb().collection('children').doc(childId).get()
    const areaId = childSnap.data()?.area_id as string | undefined
    if (!areaId) return false
    return canAccessArea(areaId)
  }

  return false
}

export async function applyDataScope(
  query: FirebaseFirestore.Query,
  collectionName: string
): Promise<FirebaseFirestore.Query> {
  const user = await getCurrentUser()
  if (!user) return query

  const scope = getDataScope(user.role, user.divisionId, user.districtId)

  switch (scope.level) {
    case 'all':
      return query

    case 'division':
      if (collectionName === 'areas') {
        return query.where('division_id', '==', scope.divisionId)
      }
      if (collectionName === 'children') {
        const ids = await getAreaIdsByDivision(scope.divisionId!)
        return ids.length > 0 ? query.where('area_id', 'in', ids) : query
      }
      return query

    case 'district':
      if (collectionName === 'areas') {
        return query.where('district_id', '==', scope.districtId)
      }
      if (collectionName === 'children') {
        const ids = await getAreaIdsByDistrict(scope.districtId!)
        return ids.length > 0 ? query.where('area_id', 'in', ids) : query
      }
      return query

    case 'area':
      if (collectionName === 'areas') {
        return query.where('__name__', 'in', scope.areaIds ?? [])
      }
      if (collectionName === 'children') {
        return (scope.areaIds ?? []).length > 0
          ? query.where('area_id', 'in', scope.areaIds)
          : query
      }
      return query

    case 'own':
      return query.where('created_by', '==', user.id)

    default:
      return query
  }
}

async function getAreaIdsByDivision(divisionId: string): Promise<string[]> {
  const snap = await adminDb()
    .collection('areas')
    .where('division_id', '==', divisionId)
    .get()
  return snap.docs.map(d => d.id)
}

async function getAreaIdsByDistrict(districtId: string): Promise<string[]> {
  const snap = await adminDb()
    .collection('areas')
    .where('district_id', '==', districtId)
    .get()
  return snap.docs.map(d => d.id)
}

export async function logActivity(
  action: string,
  entityType: string,
  entityId?: string,
  oldValues?: unknown,
  newValues?: unknown
): Promise<void> {
  const user = await getCurrentUser()
  if (!user) return

  await adminDb().collection('activity_logs').add({
    user_id: user.id,
    action,
    entity_type: entityType,
    entity_id: entityId ?? null,
    old_values: oldValues ?? null,
    new_values: newValues ?? null,
    created_at: new Date().toISOString(),
  })
}

export async function createNotification(
  userId: string,
  title: string,
  message: string,
  type: 'alert' | 'info' | 'warning' | 'success' = 'info',
  priority: 'low' | 'normal' | 'high' | 'urgent' = 'normal'
): Promise<void> {
  await adminDb().collection('notifications').add({
    user_id: userId,
    title,
    message,
    type,
    priority,
    is_read: false,
    created_at: new Date().toISOString(),
  })
}

export async function isSuperAdmin(): Promise<boolean> {
  const user = await getCurrentUser()
  return user?.role === 'super_admin'
}

export async function isHealthAdmin(): Promise<boolean> {
  const user = await getCurrentUser()
  return user?.role === 'health_admin'
}

export async function isCHW(): Promise<boolean> {
  const user = await getCurrentUser()
  return user?.role === 'chw'
}

export async function getUserAssignedAreas(): Promise<string[]> {
  const user = await getCurrentUser()
  if (!user || user.role !== 'chw') return []

  const snap = await adminDb()
    .collection('chw_area_assignments')
    .where('chw_id', '==', user.id)
    .where('is_active', '==', true)
    .get()

  return snap.docs.map(d => d.data().area_id as string)
}
