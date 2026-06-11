/// Core enumerations for the role-based architecture.
///
/// All enum values must match the string values stored in Firestore.

library;

/// Actions that can be performed on a resource.
enum PermissionAction {
  view,
  create,
  edit,
  delete,
  approve,
  export,
}

/// Types of dashboard UI components.
enum ComponentType {
  heroCard,
  statCard,
  quickActions,
  listSection,
  infoBanner,
}

/// Types of navigation items.
enum NavItemType {
  screen,
  externalUrl,
  submenu,
}
