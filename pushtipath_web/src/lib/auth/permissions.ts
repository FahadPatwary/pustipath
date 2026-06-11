/**
 * Role-Based Access Control (RBAC) System
 */

export type UserRole =
  | 'mother'
  | 'chw'
  | 'volunteer'
  | 'health_admin'
  | 'super_admin'
  | 'data_analyst'
  | 'gov_official'
  | 'ngo_partner'
  | 'program_manager'
  | 'tech_support'
  | 'acm'            // App Content Manager — manages recipes & educational modules

export type Permission =
  | 'users:create' | 'users:read' | 'users:update' | 'users:delete' | 'users:assign_role'
  | 'areas:create' | 'areas:read' | 'areas:update' | 'areas:delete' | 'areas:assign_chw'
  | 'children:create' | 'children:read' | 'children:update' | 'children:delete'
  | 'scans:create' | 'scans:read' | 'scans:update' | 'scans:delete'
  | 'reports:create' | 'reports:read' | 'reports:export' | 'analytics:view'
  | 'system:configure' | 'system:backup' | 'system:logs'
  | 'notifications:send' | 'notifications:read'
  | 'content:read' | 'content:create' | 'content:update' | 'content:delete'

export const ROLE_PERMISSIONS: Record<UserRole, Permission[]> = {
  mother: [
    'children:create', 'children:read', 'children:update',
    'scans:create', 'scans:read',
    'notifications:read',
    'content:read',
  ],

  volunteer: [
    'areas:read', 'children:read', 'scans:read',
    'notifications:read', 'content:read',
  ],

  super_admin: [
    'users:create', 'users:read', 'users:update', 'users:delete', 'users:assign_role',
    'areas:create', 'areas:read', 'areas:update', 'areas:delete', 'areas:assign_chw',
    'children:create', 'children:read', 'children:update', 'children:delete',
    'scans:create', 'scans:read', 'scans:update', 'scans:delete',
    'reports:create', 'reports:read', 'reports:export', 'analytics:view',
    'system:configure', 'system:backup', 'system:logs',
    'notifications:send', 'notifications:read',
    'content:read', 'content:create', 'content:update', 'content:delete',
  ],

  health_admin: [
    'users:create', 'users:read', 'users:update',
    'areas:create', 'areas:read', 'areas:update', 'areas:assign_chw',
    'children:read', 'children:update',
    'scans:read', 'scans:update',
    'reports:create', 'reports:read', 'reports:export', 'analytics:view',
    'notifications:send', 'notifications:read',
    'content:read', 'content:create', 'content:update', 'content:delete',
  ],

  acm: [
    'content:read', 'content:create', 'content:update', 'content:delete',
  ],

  chw: [
    'areas:read',
    'children:create', 'children:read', 'children:update',
    'scans:create', 'scans:read',
    'reports:read',
    'notifications:read',
    'content:read',
  ],

  data_analyst: [
    'users:read', 'areas:read', 'children:read', 'scans:read',
    'reports:create', 'reports:read', 'reports:export', 'analytics:view',
    'notifications:read', 'content:read',
  ],

  gov_official: [
    'areas:read', 'children:read', 'scans:read',
    'reports:read', 'analytics:view', 'notifications:read', 'content:read',
  ],

  ngo_partner: [
    'areas:read', 'children:read', 'scans:read',
    'reports:read', 'notifications:read', 'content:read',
  ],

  program_manager: [
    'users:read', 'areas:read', 'children:read', 'scans:read',
    'reports:create', 'reports:read', 'analytics:view',
    'notifications:send', 'notifications:read', 'content:read',
  ],

  tech_support: [
    'users:read', 'users:update',
    'system:logs',
    'notifications:send', 'notifications:read',
  ],
}

export function hasPermission(role: UserRole, permission: Permission): boolean {
  return ROLE_PERMISSIONS[role]?.includes(permission) ?? false
}

export function hasAnyPermission(role: UserRole, permissions: Permission[]): boolean {
  return permissions.some(p => hasPermission(role, p))
}

export function hasAllPermissions(role: UserRole, permissions: Permission[]): boolean {
  return permissions.every(p => hasPermission(role, p))
}

export function getRolePermissions(role: UserRole): Permission[] {
  return ROLE_PERMISSIONS[role] ?? []
}

export const ROLE_HIERARCHY: Record<UserRole, number> = {
  super_admin: 100,
  health_admin: 80,
  program_manager: 70,
  data_analyst: 60,
  gov_official: 50,
  ngo_partner: 40,
  tech_support: 30,
  acm: 25,
  chw: 20,
  volunteer: 10,
  mother: 5,
}

export function hasHigherOrEqualAccess(roleA: UserRole, roleB: UserRole): boolean {
  return (ROLE_HIERARCHY[roleA] ?? 0) >= (ROLE_HIERARCHY[roleB] ?? 0)
}

export const FEATURE_ACCESS: Record<string, UserRole[]> = {
  dashboard: ['super_admin', 'health_admin', 'chw', 'data_analyst', 'gov_official', 'program_manager', 'acm'],
  users: ['super_admin', 'health_admin', 'tech_support'],
  areas: ['super_admin', 'health_admin'],
  children: ['super_admin', 'health_admin', 'chw', 'data_analyst'],
  scans: ['super_admin', 'health_admin', 'chw', 'data_analyst'],
  reports: ['super_admin', 'health_admin', 'data_analyst', 'gov_official', 'program_manager'],
  analytics: ['super_admin', 'health_admin', 'data_analyst', 'gov_official'],
  settings: ['super_admin'],
  content: ['super_admin', 'health_admin', 'acm'],
  chw_approvals: ['super_admin', 'health_admin'],
  volunteers: ['super_admin', 'health_admin', 'chw'],
}

export function canAccessFeature(role: UserRole, feature: string): boolean {
  return FEATURE_ACCESS[feature]?.includes(role) ?? false
}

export function getAccessibleFeatures(role: UserRole): string[] {
  return Object.entries(FEATURE_ACCESS)
    .filter(([, roles]) => roles.includes(role))
    .map(([feature]) => feature)
}

export interface DataScope {
  level: 'all' | 'division' | 'district' | 'area' | 'own'
  divisionId?: string
  districtId?: string
  areaIds?: string[]
}

export function getDataScope(
  role: UserRole,
  userDivisionId?: string,
  userDistrictId?: string,
  userAreaIds?: string[]
): DataScope {
  switch (role) {
    case 'super_admin': case 'data_analyst': case 'gov_official': case 'acm':
      return { level: 'all' }
    case 'health_admin':
      if (userDistrictId) return { level: 'district', districtId: userDistrictId }
      if (userDivisionId) return { level: 'division', divisionId: userDivisionId }
      return { level: 'all' }
    case 'chw': case 'ngo_partner':
      return { level: 'area', areaIds: userAreaIds || [] }
    case 'program_manager':
      if (userDivisionId) return { level: 'division', divisionId: userDivisionId }
      return { level: 'all' }
    default:
      return { level: 'own' }
  }
}

export const ROLE_LABELS: Record<UserRole, string> = {
  super_admin: 'Super Administrator',
  health_admin: 'Health Administrator',
  chw: 'Community Health Worker',
  data_analyst: 'Data Analyst',
  gov_official: 'Government Official',
  ngo_partner: 'NGO Partner',
  program_manager: 'Program Manager',
  tech_support: 'Technical Support',
  acm: 'App Content Manager',
  mother: 'Mother',
  volunteer: 'Volunteer',
}

export const ROLE_DESCRIPTIONS: Record<UserRole, string> = {
  super_admin: 'Full system access and management',
  health_admin: 'Regional health program management',
  chw: 'Field-level data collection and monitoring',
  data_analyst: 'Data analysis and reporting',
  gov_official: 'Policy oversight and program evaluation',
  ngo_partner: 'Program implementation and support',
  program_manager: 'Day-to-day program operations',
  tech_support: 'System maintenance and user support',
  acm: 'Manage app recipes and educational module content',
  mother: 'Mother using the mobile app',
  volunteer: 'Community volunteer',
}

export function getRoleLabel(role: UserRole): string {
  return ROLE_LABELS[role] ?? role
}

export function getRoleDescription(role: UserRole): string {
  return ROLE_DESCRIPTIONS[role] ?? ''
}

export const CAN_CREATE_ROLES: Record<UserRole, UserRole[]> = {
  mother: [], volunteer: [], chw: [], data_analyst: [],
  gov_official: [], ngo_partner: [], program_manager: [], tech_support: [], acm: [],
  super_admin: [
    'mother', 'volunteer', 'super_admin', 'health_admin', 'chw',
    'data_analyst', 'gov_official', 'ngo_partner', 'program_manager', 'tech_support', 'acm',
  ],
  health_admin: ['chw', 'volunteer', 'acm'],
}

export function canCreateRole(creatorRole: UserRole, targetRole: UserRole): boolean {
  return CAN_CREATE_ROLES[creatorRole]?.includes(targetRole) ?? false
}
