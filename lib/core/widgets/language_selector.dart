import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../localization/app_l10n_provider.dart';
import '../localization/locale_provider.dart';
import '../theme/app_tokens.dart';

/// Language selector widget.
/// Shows a dialog with English, Amharic, and Afaan Oromo options.
/// Can be used on login, sign-up, and More screens.
class LanguageSelector extends ConsumerWidget {
  const LanguageSelector({
    super.key,
    this.showLabel = true,
  });

  final bool showLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appL10nProvider);
    final currentLocale = ref.watch(localeControllerProvider).valueOrNull;

    return ListTile(
      leading: const Icon(Icons.language_outlined),
      title: Text(showLabel ? l10n.settingsLanguage : l10n.languageLabel),
      subtitle: Text(_getCurrentLanguageName(currentLocale)),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _showLanguageDialog(context, ref),
    );
  }

  String _getCurrentLanguageName(Locale? locale) {
    if (locale == null) return 'English';
    switch (locale.languageCode) {
      case 'en':
        return 'English';
      case 'am':
        return 'አማርኛ (Amharic)';
      case 'om':
        return 'Afaan Oromo';
      default:
        return 'English';
    }
  }

  void _showLanguageDialog(BuildContext context, WidgetRef ref) {
    final l10n = ref.read(appL10nProvider);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.settingsLanguage),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LanguageOption(
              locale: const Locale('en'),
              label: 'English',
              onTap: () {
                ref.read(localeControllerProvider.notifier).setLocale(const Locale('en'));
                Navigator.pop(context);
              },
            ),
            _LanguageOption(
              locale: const Locale('am'),
              label: 'አማርኛ (Amharic)',
              onTap: () {
                ref.read(localeControllerProvider.notifier).setLocale(const Locale('am'));
                Navigator.pop(context);
              },
            ),
            _LanguageOption(
              locale: const Locale('om'),
              label: 'Afaan Oromo',
              onTap: () {
                ref.read(localeControllerProvider.notifier).setLocale(const Locale('om'));
                Navigator.pop(context);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
        ],
      ),
    );
  }
}

class _LanguageOption extends ConsumerWidget {
  const _LanguageOption({
    required this.locale,
    required this.label,
    required this.onTap,
  });

  final Locale locale;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(localeControllerProvider).valueOrNull;
    final isSelected = currentLocale?.languageCode == locale.languageCode;

    return ListTile(
      title: Text(label),
      trailing: isSelected
          ? const Icon(Icons.check, color: AppTokens.primaryTeal)
          : null,
      onTap: onTap,
    );
  }
}
