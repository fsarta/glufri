import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/core/config/app_legal_config.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/core/providers/connectivity_provider.dart';
import 'package:glufri/core/services/consent_service.dart';
import 'package:glufri/core/utils/debug_data_seeder.dart';
import 'package:glufri/core/utils/debug_overrides.dart';
import 'package:glufri/core/widgets/glufri_logo.dart';
import 'package:glufri/features/backup/domain/auth_repository.dart';
import 'package:glufri/features/backup/domain/sync_service.dart';
import 'package:glufri/features/backup/presentation/providers/user_provider.dart';
import 'package:glufri/features/backup/presentation/screens/login_screen.dart';
import 'package:glufri/features/budget/presentation/providers/budget_providers.dart';
import 'package:glufri/features/favorites/presentation/providers/favorite_providers.dart';
import 'package:glufri/features/monetization/presentation/providers/monetization_provider.dart';
import 'package:glufri/features/monetization/presentation/screens/upsell_screen.dart';
import 'package:glufri/features/purchase/presentation/providers/purchase_providers.dart';
import 'package:glufri/features/settings/presentation/providers/settings_provider.dart';
import 'package:glufri/features/settings/presentation/screens/privacy_policy_screen.dart';
import 'package:glufri/features/settings/presentation/screens/support_screen.dart';
import 'package:glufri/features/shopping_list/presentation/providers/shopping_list_providers.dart';
import 'package:glufri/features/store/presentation/providers/store_providers.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _isBackupLoading = false;
  bool _isRestoreLoading = false;
  bool _isDeletingAccount = false;

  void _showOfflineSnackbar({String? message}) {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message ?? l10n.offlineFeatureUnavailable),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _invalidateAllDataProviders() {
    ref.invalidate(allPurchasesProvider);
    ref.invalidate(purchaseListProvider);
    ref.invalidate(favoriteListProvider);
    ref.invalidate(shoppingListsProvider);
    ref.invalidate(currentMonthBudgetProvider);
    ref.invalidate(budgetForMonthProvider);
    ref.invalidate(storeBoxProvider);
    ref.invalidate(storeListProvider);
  }

  Future<void> _confirmAndDeleteAccount(
    BuildContext context,
    AppLocalizations l10n,
    String uid,
  ) async {
    if (!ref.read(hasConnectionProvider)) {
      _showOfflineSnackbar();
      return;
    }

    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.deleteAccountConfirmationTitle),
            content: Text(l10n.deleteAccountConfirmationBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(ctx).colorScheme.error,
                ),
                onPressed: () => Navigator.of(ctx).pop(true),
                child: Text(l10n.delete),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirmed || !mounted) return;

    setState(() => _isDeletingAccount = true);
    try {
      await ref.read(syncServiceProvider).deleteUserCloudData(uid);
      await ref.read(authRepositoryProvider).deleteAccount();
      _invalidateAllDataProviders();
      if (mounted && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.deleteAccountSuccess),
            backgroundColor: Colors.green,
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted && context.mounted) {
        final msg = e.code == 'requires-recent-login'
            ? l10n.deleteAccountReauthRequired
            : l10n.deleteAccountError;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: Colors.red),
        );
      }
    } catch (_) {
      if (mounted && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.deleteAccountError),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isDeletingAccount = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(userProvider);
    final isPro = ref.watch(isProUserProvider);
    final isBusy = _isBackupLoading || _isRestoreLoading || _isDeletingAccount;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
        title: Text(l10n.settings),
      ),
      body: ListView(
        children: [
          if (!isPro)
            Card(
              margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              color: Theme.of(
                context,
              ).colorScheme.primaryContainer.withValues(alpha: 0.5),
              elevation: 0,
              child: ListTile(
                leading: Icon(
                  Icons.workspace_premium_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: Text(
                  l10n.upsellUpgradeBanner,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(l10n.upsellUpgradeBannerSub),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const UpsellScreen()),
                ),
              ),
            ),
          ListTile(
            title: Text(l10n.theme),
            trailing: DropdownButton<ThemeMode>(
              value: ref.watch(themeModeProvider),
              items: [
                DropdownMenuItem(
                  value: ThemeMode.system,
                  child: Text(l10n.system),
                ),
                DropdownMenuItem(
                  value: ThemeMode.light,
                  child: Text(l10n.light),
                ),
                DropdownMenuItem(value: ThemeMode.dark, child: Text(l10n.dark)),
              ],
              onChanged: (value) {
                if (value != null) {
                  ref.read(themeModeProvider.notifier).setThemeMode(value);
                }
              },
            ),
          ),
          ListTile(
            title: Text(l10n.language),
            trailing: DropdownButton<String>(
              value: ref.watch(localeProvider)?.languageCode ?? 'system',
              items: [
                DropdownMenuItem(
                  value: 'system',
                  child: Text(l10n.settingsLanguageSystem),
                ),
                const DropdownMenuItem(value: 'it', child: Text("Italiano")),
                const DropdownMenuItem(value: 'en', child: Text("English")),
                const DropdownMenuItem(value: 'es', child: Text("Español")),
                const DropdownMenuItem(value: 'de', child: Text("Deutsch")),
                const DropdownMenuItem(value: 'fr', child: Text("Français")),
              ],
              onChanged: (value) {
                ref.read(localeProvider.notifier).setLocaleFromString(value);
              },
            ),
          ),
          ListTile(
            title: Text(l10n.settingsCountry),
            trailing: DropdownButton<AppCountrySetting>(
              value: ref.watch(countrySettingProvider),
              items: [
                DropdownMenuItem(
                  value: AppCountrySetting.auto,
                  child: Text(l10n.settingsCountryAuto),
                ),
                DropdownMenuItem(
                  value: AppCountrySetting.italy,
                  child: Text(l10n.settingsCountryItaly),
                ),
                DropdownMenuItem(
                  value: AppCountrySetting.other,
                  child: Text(l10n.settingsCountryOther),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  ref.read(countrySettingProvider.notifier).setCountry(value);
                }
              },
            ),
          ),
          const Divider(),
          ListTile(
            title: Text(
              l10n.settingsAccountAndBackup,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          if (user == null)
            ListTile(
              leading: const Icon(Icons.login),
              title: Text(l10n.settingsLoginForBackup),
              onTap: () {
                if (!ref.read(hasConnectionProvider)) {
                  _showOfflineSnackbar(message: l10n.offlineAuthRequired);
                  return;
                }
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              },
            )
          else ...[
            ListTile(
              leading: CircleAvatar(
                backgroundImage: user.photoURL != null
                    ? NetworkImage(user.photoURL!)
                    : null,
                child: user.photoURL == null
                    ? const Icon(Icons.person)
                    : null,
              ),
              title: Text(user.displayName ?? l10n.user),
              subtitle: Text(user.email ?? ''),
            ),
            ListTile(
              enabled: !isBusy,
              leading: _isBackupLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_upload_outlined),
              title: Text(l10n.settingsBackupNow),
              onTap: () async {
                if (!ref.read(hasConnectionProvider)) {
                  _showOfflineSnackbar();
                  return;
                }
                if (!isPro) {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const UpsellScreen()),
                  );
                  return;
                }

                setState(() => _isBackupLoading = true);
                try {
                  await ref.read(syncServiceProvider).backupToCloud();
                  if (mounted && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.backupSuccess),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.backupError),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                } finally {
                  if (mounted) setState(() => _isBackupLoading = false);
                }
              },
            ),
            ListTile(
              enabled: !isBusy,
              leading: _isRestoreLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_download_outlined),
              title: Text(l10n.settingsRestoreFromCloud),
              onTap: () async {
                if (!ref.read(hasConnectionProvider)) {
                  _showOfflineSnackbar();
                  return;
                }
                if (!isPro) {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const UpsellScreen()),
                  );
                  return;
                }

                final confirmed =
                    await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(l10n.restoreConfirmationTitle),
                        content: Text(l10n.restoreConfirmationBody),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: Text(l10n.cancel),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.of(ctx).pop(true),
                            child: Text(l10n.settingsRestoreFromCloud),
                          ),
                        ],
                      ),
                    ) ??
                    false;

                if (!confirmed || !mounted) return;

                setState(() => _isRestoreLoading = true);
                try {
                  await ref
                      .read(syncServiceProvider)
                      .restoreFromCloud(mergeWithLocal: false);
                  _invalidateAllDataProviders();
                  if (mounted && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.restoreSuccess),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.restoreError),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                } finally {
                  if (mounted) setState(() => _isRestoreLoading = false);
                }
              },
            ),
            ListTile(
              enabled: !isBusy,
              leading: const Icon(Icons.logout),
              title: Text(l10n.settingsLogout),
              onTap: () => ref.read(userProvider.notifier).signOut(),
            ),
            ListTile(
              enabled: !isBusy,
              leading: _isDeletingAccount
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      Icons.delete_forever_outlined,
                      color: Theme.of(context).colorScheme.error,
                    ),
              title: Text(
                l10n.deleteAccount,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              onTap: () => _confirmAndDeleteAccount(context, l10n, user.uid),
            ),
          ],
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              l10n.settingsInfoSection,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(l10n.settingsPrivacyPolicy),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.tune_outlined),
            title: Text(l10n.settingsPrivacyPreferences),
            subtitle: Text(l10n.settingsPrivacyPreferencesSubtitle),
            onTap: () => _openPrivacyPreferences(context, l10n),
          ),
          ListTile(
            leading: const Icon(Icons.support_agent_outlined),
            title: Text(l10n.helpAndSupport),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SupportScreen()),
              );
            },
          ),
          _AboutAppTile(l10n: l10n),
          if (kDebugMode) ...[
            const Divider(thickness: 2, color: Colors.blueGrey),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Opzioni Sviluppatore',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.blueGrey,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SwitchListTile(
              title: const Text('Simula Account PRO'),
              subtitle: const Text(
                'Attiva per testare le funzionalità Pro senza pagare.',
              ),
              value: ref.watch(debugProVersionOverrideProvider),
              onChanged: (newValue) {
                ref.read(debugProVersionOverrideProvider.notifier).state =
                    newValue;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Versione PRO ${newValue ? "ATTIVATA" : "DISATTIVATA"} (Solo Debug)',
                    ),
                    backgroundColor: newValue ? Colors.purple : Colors.grey,
                  ),
                );
              },
              secondary: const Icon(Icons.star, color: Colors.amber),
            ),
            ListTile(
              leading: const Icon(Icons.add_box, color: Colors.green),
              title: const Text("Aggiungi 50 Acquisti Finti"),
              subtitle: const Text("Popola la cronologia con dati casuali."),
              onTap: () async {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Generazione dati in corso..."),
                    duration: Duration(seconds: 2),
                  ),
                );
                await DebugDataSeeder.generateAndSavePurchases();
                ref.invalidate(allPurchasesProvider);
                ref.invalidate(purchaseListProvider);

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Dati generati con successo!"),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_forever, color: Colors.red),
              title: const Text("Cancella TUTTI gli Acquisti Locali"),
              subtitle: const Text(
                "Azione irreversibile. Utile per ripartire da zero.",
              ),
              onTap: () async {
                await DebugDataSeeder.clearLocalPurchases();
                ref.invalidate(allPurchasesProvider);
                ref.invalidate(purchaseListProvider);

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Dati locali cancellati."),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
            ),
            const Divider(thickness: 2, color: Colors.blueGrey),
          ],
        ],
      ),
    );
  }

  Future<void> _openPrivacyPreferences(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final error = await ref
        .read(consentServiceProvider)
        .showPrivacyOptionsForm();
    if (!mounted || !context.mounted) return;

    if (error == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.privacyPreferencesUpdated)));
    } else if (error == 'not_required' || error == 'unsupported') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.privacyPreferencesUnavailable)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.genericError(error)),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }
}

class _AboutAppTile extends ConsumerWidget {
  final AppLocalizations l10n;
  const _AboutAppTile({required this.l10n});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pkgAsync = ref.watch(appPackageInfoProvider);
    final versionText = pkgAsync.whenOrNull(
      data: (info) => '${info.version} (${info.buildNumber})',
    );

    return ListTile(
      leading: const Icon(Icons.info_outline),
      title: Text(l10n.aboutAppTitle),
      subtitle: versionText != null
          ? Text(l10n.appVersionLabel(versionText))
          : null,
      onTap: () => _showAboutDialog(context, versionText),
    );
  }

  void _showAboutDialog(BuildContext context, String? versionText) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const GlufriLogo(size: 44),
            const SizedBox(width: 12),
            Expanded(child: Text(l10n.aboutAppTitle)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (versionText != null) ...[
                Text(
                  l10n.appVersionLabel(versionText),
                  style: Theme.of(ctx).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              Text(l10n.aboutAppDescription),
              const Divider(height: 24),
              Text(
                l10n.openFoodFactsAttributionTitle,
                style: Theme.of(ctx).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.openFoodFactsAttributionBody,
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              TextButton.icon(
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                icon: const Icon(Icons.open_in_new, size: 16),
                label: Text(l10n.openFoodFactsVisit),
                onPressed: () async {
                  final uri = Uri.parse(AppLegalConfig.openFoodFactsUrl);
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              showLicensePage(
                context: context,
                applicationName: 'Glufri',
                applicationVersion: versionText,
              );
            },
            child: Text(l10n.openSourceLicenses),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }
}
