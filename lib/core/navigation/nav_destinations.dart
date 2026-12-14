import 'package:flutter/material.dart';

import '../../shared_models/user_role.dart';

/// Navigation destination definition.
/// Single source of truth for shell navigation.
class NavDestination {
  const NavDestination({
    required this.path,
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.allowedRoles,
  });

  final String path;
  final String label; // localization key
  final IconData icon;
  final IconData selectedIcon;
  final Set<UserRole> allowedRoles;

  /// True if this destination is accessible by the given role
  bool isAllowedFor(UserRole? role) {
    if (role == null) return false;
    return allowedRoles.contains(role);
  }
}

/// All shell navigation destinations.
/// Staff and Owner may see different lists based on allowedRoles.
class NavDestinations {
  NavDestinations._();

  static const home = NavDestination(
    path: '/home',
    label: 'navHome',
    icon: Icons.home_outlined,
    selectedIcon: Icons.home,
    allowedRoles: {UserRole.owner, UserRole.staff},
  );

  static const items = NavDestination(
    path: '/items',
    label: 'navItems',
    icon: Icons.inventory_2_outlined,
    selectedIcon: Icons.inventory_2,
    allowedRoles: {UserRole.owner, UserRole.staff},
  );

  static const stock = NavDestination(
    path: '/stock',
    label: 'navStock',
    icon: Icons.warehouse_outlined,
    selectedIcon: Icons.warehouse,
    allowedRoles: {UserRole.owner, UserRole.staff},
  );

  static const more = NavDestination(
    path: '/more',
    label: 'navMore',
    icon: Icons.more_horiz_outlined,
    selectedIcon: Icons.more_horiz,
    allowedRoles: {UserRole.owner, UserRole.staff},
  );

  /// All destinations in display order
  static const all = [home, items, stock, more];

  /// Destinations allowed for a given role
  static List<NavDestination> forRole(UserRole? role) {
    return all.where((dest) => dest.isAllowedFor(role)).toList();
  }

  /// Find destination by path (for highlighting "More" on /categories)
  static NavDestination? findByPath(String path) {
    if (path == '/categories') return more; // /categories highlights More
    return all.cast<NavDestination?>().firstWhere(
          (dest) => dest!.path == path,
          orElse: () => null,
        );
  }
}
