import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../layout/breakpoints.dart';
import '../localization/app_l10n_provider.dart';
import '../theme/app_tokens.dart';

/// Helper to show forms that adapt to screen size:
/// - Full screen on compact widths with sticky bottom action row
/// - Centered dialog (max width 560) on wider screens
class AppFormDialog {
  AppFormDialog._();

  /// Show an adaptive form dialog with static content.
  /// 
  /// [title]: Dialog/screen title
  /// [content]: Form content (should be scrollable if needed)
  /// [actions]: Action buttons (Save, Cancel, etc.)
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required Widget content,
    required List<Widget> actions,
  }) {
    final isCompact = context.isCompact;

    if (isCompact) {
      // Full screen on compact widths
      return Navigator.of(context).push<T>(
        MaterialPageRoute(
          builder: (context) => _FullScreenForm(
            title: title,
            content: content,
            actions: actions,
          ),
          fullscreenDialog: true,
        ),
      );
    } else {
      // Centered dialog on wider screens
      return showDialog<T>(
        context: context,
        builder: (context) => _DialogForm(
          title: title,
          content: content,
          actions: actions,
        ),
      );
    }
  }

  /// Show an adaptive form dialog with builder pattern for stateful forms.
  /// 
  /// [titleBuilder]: Builder for dialog/screen title
  /// [contentBuilder]: Builder for form content
  /// [actionsBuilder]: Builder for action buttons
  /// 
  /// Builders receive the form context, allowing access to inherited widgets
  /// (like Riverpod providers) in the form's subtree.
  static Future<T?> showBuilder<T>({
    required BuildContext context,
    required String Function(BuildContext) titleBuilder,
    required Widget Function(BuildContext) contentBuilder,
    required List<Widget> Function(BuildContext) actionsBuilder,
  }) {
    final isCompact = context.isCompact;

    if (isCompact) {
      // Full screen on compact widths
      return Navigator.of(context).push<T>(
        MaterialPageRoute(
          builder: (context) => _FullScreenFormBuilder(
            titleBuilder: titleBuilder,
            contentBuilder: contentBuilder,
            actionsBuilder: actionsBuilder,
          ),
          fullscreenDialog: true,
        ),
      );
    } else {
      // Centered dialog on wider screens
      return showDialog<T>(
        context: context,
        builder: (context) => _DialogFormBuilder(
          titleBuilder: titleBuilder,
          contentBuilder: contentBuilder,
          actionsBuilder: actionsBuilder,
        ),
      );
    }
  }
}

/// Full-screen form for compact widths
class _FullScreenForm extends ConsumerWidget {
  const _FullScreenForm({
    required this.title,
    required this.content,
    required this.actions,
  });

  final String title;
  final Widget content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appL10nProvider);
    
    return PopScope(
      canPop: true,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close),
            tooltip: l10n.formCloseTooltip,
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(title),
        ),
        body: Column(
          children: [
            Expanded(child: content),
            // Sticky bottom action row
            Container(
              decoration: const BoxDecoration(
                color: AppTokens.cardBackground,
                border: Border(
                  top: BorderSide(
                    color: AppTokens.cardOutline,
                    width: 1,
                  ),
                ),
              ),
              padding: const EdgeInsets.all(AppTokens.spacing16),
              child: SafeArea(
                top: false,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: actions
                      .map((action) => Padding(
                            padding: const EdgeInsets.only(left: AppTokens.spacing8),
                            child: action,
                          ))
                      .toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dialog form for wider screens
class _DialogForm extends StatelessWidget {
  const _DialogForm({
    required this.title,
    required this.content,
    required this.actions,
  });

  final String title;
  final Widget content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppTokens.maxDialogWidth,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppTokens.spacing24),
              child: Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.spacing24,
                ),
                child: content,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppTokens.spacing16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: actions
                    .map((action) => Padding(
                          padding: const EdgeInsets.only(left: AppTokens.spacing8),
                          child: action,
                        ))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-screen form for compact widths with builder pattern
class _FullScreenFormBuilder extends ConsumerWidget {
  const _FullScreenFormBuilder({
    required this.titleBuilder,
    required this.contentBuilder,
    required this.actionsBuilder,
  });

  final String Function(BuildContext) titleBuilder;
  final Widget Function(BuildContext) contentBuilder;
  final List<Widget> Function(BuildContext) actionsBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appL10nProvider);
    final title = titleBuilder(context);
    final content = contentBuilder(context);
    final actions = actionsBuilder(context);

    return PopScope(
      canPop: true,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close),
            tooltip: l10n.formCloseTooltip,
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(title),
        ),
        body: Column(
          children: [
            Expanded(child: content),
            // Sticky bottom action row
            Container(
              decoration: const BoxDecoration(
                color: AppTokens.cardBackground,
                border: Border(
                  top: BorderSide(
                    color: AppTokens.cardOutline,
                    width: 1,
                  ),
                ),
              ),
              padding: const EdgeInsets.all(AppTokens.spacing16),
              child: SafeArea(
                top: false,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: actions
                      .map((action) => Padding(
                            padding: const EdgeInsets.only(left: AppTokens.spacing8),
                            child: action,
                          ))
                      .toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dialog form for wider screens with builder pattern
class _DialogFormBuilder extends StatelessWidget {
  const _DialogFormBuilder({
    required this.titleBuilder,
    required this.contentBuilder,
    required this.actionsBuilder,
  });

  final String Function(BuildContext) titleBuilder;
  final Widget Function(BuildContext) contentBuilder;
  final List<Widget> Function(BuildContext) actionsBuilder;

  @override
  Widget build(BuildContext context) {
    final title = titleBuilder(context);
    final content = contentBuilder(context);
    final actions = actionsBuilder(context);

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppTokens.maxDialogWidth,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppTokens.spacing24),
              child: Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.spacing24,
                ),
                child: content,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppTokens.spacing16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: actions
                    .map((action) => Padding(
                          padding: const EdgeInsets.only(left: AppTokens.spacing8),
                          child: action,
                        ))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
