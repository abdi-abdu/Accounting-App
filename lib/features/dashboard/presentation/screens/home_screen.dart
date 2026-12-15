import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/auth/session_state.dart';
import '../../../../core/localization/app_l10n_provider.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/responsive_content.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../shared_models/user_role.dart';

/// Home screen with localized greeting, role chip, and quick-action cards
/// for Items, Stock, and Categories.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appL10nProvider);
    final profileAsync = ref.watch(currentProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navHome),
        automaticallyImplyLeading: false,
      ),
      body: profileAsync.when(
        data: (profile) {
          if (profile == null) {
            return ErrorView(
              message: l10n.noProfileFound,
              onRetry: () => ref.invalidate(currentProfileProvider),
              retryLabel: l10n.retry,
            );
          }
          return _HomeContent(profile: profile);
        },
        loading: () => LoadingView(message: l10n.loadingMessage),
        error: (err, _) => ErrorView(
          message: l10n.errorLoadingProfile(err.toString()),
          onRetry: () => ref.invalidate(currentProfileProvider),
          retryLabel: l10n.retry,
        ),
      ),
    );
  }
}

class _HomeContent extends ConsumerWidget {
  const _HomeContent({required this.profile});

  final CurrentProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appL10nProvider);
    final theme = Theme.of(context);

    return SingleChildScrollView(
      child: ResponsiveContent(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppTokens.spacing24),
            // Greeting
            Text(
              l10n.homeGreeting(profile.fullName),
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: AppTokens.spacing8),
            // Role chip with appropriate icon
            StatusChip(
              icon: profile.role == UserRole.owner
                  ? Icons.workspace_premium_outlined
                  : Icons.person_outline,
              label: profile.role == UserRole.owner
                  ? l10n.homeRoleOwner
                  : l10n.homeRoleStaff,
              variant: StatusVariant.neutral,
            ),
            const SizedBox(height: AppTokens.spacing32),
            // Quick actions heading
            Text(
              l10n.homeQuickActions,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: AppTokens.spacing16),
            // Quick action cards
            const _QuickActionGrid(),
            const SizedBox(height: AppTokens.spacing32),
          ],
        ),
      ),
    );
  }
}

class _QuickActionGrid extends ConsumerWidget {
  const _QuickActionGrid();

  static const double _minCardWidth = 250.0;
  static const double _spacing = AppTokens.spacing16;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appL10nProvider);

    final actions = [
      _QuickAction(
        icon: Icons.inventory_2_outlined,
        label: l10n.navItems,
        onTap: () => context.go('/items'),
      ),
      _QuickAction(
        icon: Icons.warehouse_outlined,
        label: l10n.navStock,
        onTap: () => context.go('/stock'),
      ),
      _QuickAction(
        icon: Icons.category_outlined,
        label: l10n.categoriesNavLabel,
        onTap: () => context.go('/categories'),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        
        // Calculate how many columns fit with minimum card width + spacing
        int columns = ((availableWidth + _spacing) / (_minCardWidth + _spacing)).floor();
        columns = columns.clamp(1, actions.length);
        
        // Calculate actual card width to fill the row evenly
        final totalSpacing = _spacing * (columns - 1);
        final cardWidth = (availableWidth - totalSpacing) / columns;

        return Wrap(
          spacing: _spacing,
          runSpacing: _spacing,
          children: actions.map((action) {
            return SizedBox(
              width: cardWidth,
              child: _QuickActionCard(action: action),
            );
          }).toList(),
        );
      },
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({required this.action});

  final _QuickAction action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        side: const BorderSide(color: AppTokens.cardOutline),
      ),
      child: InkWell(
        onTap: action.onTap,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppTokens.minTouchTarget),
          padding: const EdgeInsets.all(AppTokens.spacing16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTokens.primaryContainer,
                  borderRadius: BorderRadius.circular(AppTokens.radiusInput),
                ),
                child: Icon(
                  action.icon,
                  color: AppTokens.primaryTeal,
                  size: 24,
                ),
              ),
              const SizedBox(height: AppTokens.spacing12),
              Text(
                action.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAction {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
}
