import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../localization/app_l10n_provider.dart';

/// Reusable back button that navigates to the previous screen or a specific route.
///
/// Used in AppBars across the app to provide consistent navigation UX.
class AppBackButton extends ConsumerWidget {
  const AppBackButton({super.key, this.fallbackRoute = '/home'});

  /// Optional fallback route if there's no history to pop.
  /// Defaults to '/home'. If null, button does nothing when canPop is false.
  final String? fallbackRoute;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appL10nProvider);

    return IconButton(
      icon: const Icon(Icons.arrow_back),
      tooltip: l10n.backButtonTooltip,
      onPressed: () {
        if (context.canPop()) {
          context.pop();
        } else if (fallbackRoute != null) {
          context.go(fallbackRoute!);
        }
      },
    );
  }
}
