import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../auth/session_state.dart';
import '../connectivity/connectivity_provider.dart';
import '../layout/breakpoints.dart';
import '../localization/app_l10n_provider.dart';
import '../sync/initial_sync_provider.dart';
import '../theme/app_tokens.dart';
import 'nav_destinations.dart';

/// App shell for signed-in routes.
/// Shows NavigationBar on compact width, NavigationRail on wider screens.
/// Displays offline banner when device is offline.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  @override
  Widget build(BuildContext context) {
    // Start initial sync (runs once per session when profile is ready)
    ref.watch(initialSyncProvider);
    
    final l10n = ref.watch(appL10nProvider);
    final profile = ref.watch(currentProfileProvider).valueOrNull;
    final isOnline = ref.watch(connectivityProvider).valueOrNull ?? true;
    final isCompact = context.isCompact;

    // Get allowed destinations for current role
    final destinations = NavDestinations.forRole(profile?.role);

    // Compute selected index from current location
    // Returns null if no match (NavigationRail requires null for no selection)
    final location = GoRouterState.of(context).matchedLocation;
    final selectedIndex = _computeSelectedIndex(location, destinations);

    // Hide rail if fewer than 2 destinations
    final showRail = !isCompact && destinations.length >= 2;

    return Scaffold(
      body: Column(
        children: [
          // Offline banner
          if (!isOnline) _OfflineBanner(l10n: l10n),

          // Main content
          Expanded(
            child: Row(
              children: [
                // Navigation rail (medium and expanded widths)
                if (showRail)
                  _NavigationRailView(
                    destinations: destinations,
                    selectedIndex: selectedIndex,
                    onDestinationSelected: (index) {
                      context.go(destinations[index].path);
                    },
                    l10n: l10n,
                  ),

                // Page content - wrapped in Expanded to prevent overflow
                Expanded(
                  child: widget.child,
                ),
              ],
            ),
          ),
        ],
      ),

      // Navigation bar (compact width only)
      bottomNavigationBar: isCompact && destinations.isNotEmpty
          ? _NavigationBarView(
              destinations: destinations,
              selectedIndex: selectedIndex ?? 0,
              onDestinationSelected: (index) {
                context.go(destinations[index].path);
              },
              l10n: l10n,
            )
          : null,
    );
  }

  /// Compute selected index from location, mapping to the filtered destinations list.
  /// Returns null if no match is found.
  int? _computeSelectedIndex(String location, List<NavDestination> destinations) {
    // Find destination for current location (/categories maps to /more)
    final currentDest = NavDestinations.findByPath(location);
    if (currentDest == null) return null;

    // Find index in the filtered destinations list
    final index = destinations.indexOf(currentDest);
    return index >= 0 ? index : null;
  }
}

/// Offline banner shown at the top of the shell
class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.spacing16,
        vertical: AppTokens.spacing8,
      ),
      color: AppTokens.warning.withValues(alpha: 0.1),
      child: Row(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            size: 16,
            color: AppTokens.warning,
          ),
          const SizedBox(width: AppTokens.spacing8),
          Expanded(
            child: Text(
              l10n.offlineBannerMessage,
              style: const TextStyle(
                fontSize: 12,
                color: AppTokens.warning,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Navigation bar for compact widths
class _NavigationBarView extends StatelessWidget {
  const _NavigationBarView({
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.l10n,
  });

  final List<NavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      destinations: destinations.map((dest) {
        final label = _getLabel(dest.label);
        return NavigationDestination(
          icon: Icon(dest.icon),
          selectedIcon: Icon(dest.selectedIcon),
          label: label,
        );
      }).toList(),
    );
  }

  String _getLabel(String key) {
    // Map localization keys to actual strings
    switch (key) {
      case 'navHome':
        return l10n.navHome;
      case 'navItems':
        return l10n.navItems;
      case 'navStock':
        return l10n.navStock;
      case 'navMore':
        return l10n.navMore;
      default:
        return key;
    }
  }
}

/// Navigation rail for medium and expanded widths
class _NavigationRailView extends StatelessWidget {
  const _NavigationRailView({
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.l10n,
  });

  final List<NavDestination> destinations;
  final int? selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return NavigationRail(
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      labelType: NavigationRailLabelType.all,
      destinations: destinations.map((dest) {
        final label = _getLabel(dest.label);
        return NavigationRailDestination(
          icon: Icon(dest.icon),
          selectedIcon: Icon(dest.selectedIcon),
          label: Text(label),
        );
      }).toList(),
    );
  }

  String _getLabel(String key) {
    // Map localization keys to actual strings
    switch (key) {
      case 'navHome':
        return l10n.navHome;
      case 'navItems':
        return l10n.navItems;
      case 'navStock':
        return l10n.navStock;
      case 'navMore':
        return l10n.navMore;
      default:
        return key;
    }
  }
}
