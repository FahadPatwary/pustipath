import 'package:equatable/equatable.dart';
import 'enums.dart';

/// Represents a navigation item in the app drawer or bottom nav.
class NavItem extends Equatable {
  final String itemId;
  final String label;
  final NavItemType type;
  final String? route;
  final String? url;
  final String? icon;
  final int position;
  final String? groupId;
  final List<String> requiredPermissions;
  final List<String> requiredFeatures;
  final bool visible;

  const NavItem({
    required this.itemId,
    required this.label,
    required this.type,
    this.route,
    this.url,
    this.icon,
    required this.position,
    this.groupId,
    this.requiredPermissions = const [],
    this.requiredFeatures = const [],
    this.visible = true,
  });

  factory NavItem.fromFirestore(Map<String, dynamic> json) {
    return NavItem(
      itemId: json['item_id'] as String,
      label: json['label'] as String,
      type: NavItemType.values.byName(json['type'] as String),
      route: json['route'] as String?,
      url: json['url'] as String?,
      icon: json['icon'] as String?,
      position: json['position'] as int,
      groupId: json['group_id'] as String?,
      requiredPermissions:
          List<String>.from(json['required_permissions'] as List? ?? []),
      requiredFeatures:
          List<String>.from(json['required_features'] as List? ?? []),
      visible: json['visible'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'item_id': itemId,
      'label': label,
      'type': type.name,
      'route': route,
      'url': url,
      'icon': icon,
      'position': position,
      'group_id': groupId,
      'required_permissions': requiredPermissions,
      'required_features': requiredFeatures,
      'visible': visible,
    };
  }

  @override
  List<Object?> get props => [
        itemId,
        label,
        type,
        route,
        url,
        icon,
        position,
        groupId,
        requiredPermissions,
        requiredFeatures,
        visible,
      ];
}
