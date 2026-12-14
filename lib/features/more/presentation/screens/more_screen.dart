import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/localization/app_l10n_provider.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/app_tokens.dart';

/// More screen: Categories, language selector, sign out.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appL10nProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navMore),
        automaticallyImplyLeading: false, // No back arrow on shell screens
      ),
      body: ListView(
        children: [
          // Categories
          ListTile(
            leading: const Icon(Icons.category_outlined),
            title: Text(l10n.categoriesTitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/categories'),
          ),
          const Divider(height: 1),

          // Language selector
          ListTile(
            leading: const Icon(Icons.language_outlined),
            title: Text(l10n.settingsLanguage),
            subtitle: Text(_getCurrentLanguageName(ref)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showLanguageDialog(context, ref),
          ),
          const Divider(height: 1),

          const SizedBox(height: AppTokens.spacing24),

          // Sign out
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.spacing16),
            child: OutlinedButton.icon(
              onPressed: () async {
                await Supabase.instance.client.auth.signOut();
                if (context.mounted) {
                  context.go('/login');
                }
              },
              icon: const Icon(Icons.logout),
              label: Text(l10n.signOut),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTokens.error,
                side: const BorderSide(color: AppTokens.error),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getCurrentLanguageName(WidgetRef ref) {
    final locale = ref.watch(localeControllerProvider).valueOrNull;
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
