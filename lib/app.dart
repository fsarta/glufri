// lib/app.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/core/config/app_theme.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/core/utils/navigator_key.dart';
import 'package:glufri/features/backup/domain/sync_service.dart';
import 'package:glufri/features/backup/domain/user_model.dart';
import 'package:glufri/features/backup/presentation/providers/sync_providers.dart';
import 'package:glufri/features/backup/presentation/providers/user_provider.dart';
import 'package:glufri/features/budget/presentation/providers/budget_providers.dart';
import 'package:glufri/features/favorites/presentation/providers/favorite_providers.dart';
import 'package:glufri/features/monetization/presentation/providers/monetization_provider.dart';
import 'package:glufri/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:glufri/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:glufri/features/purchase/data/datasources/purchase_local_datasource.dart';
import 'package:glufri/features/purchase/data/models/purchase_item_model.dart';
import 'package:glufri/features/purchase/data/models/purchase_model.dart';
import 'package:glufri/features/purchase/presentation/providers/purchase_providers.dart';
import 'package:glufri/features/settings/presentation/providers/settings_provider.dart';
import 'package:glufri/features/shell/presentation/screens/main_shell_screen.dart';
import 'package:glufri/features/shopping_list/presentation/providers/shopping_list_providers.dart';
import 'package:glufri/features/store/data/models/store_model.dart';
import 'package:glufri/features/store/presentation/providers/store_providers.dart';
import 'package:hive_flutter/hive_flutter.dart';

class AuthWrapper extends ConsumerWidget {
  final bool hasInitiallySeenOnboarding;
  const AuthWrapper({super.key, required this.hasInitiallySeenOnboarding});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasCompletedOnboarding = ref.watch(onboardingCompletedProvider);
    final shouldShowMainScreen =
        hasCompletedOnboarding || hasInitiallySeenOnboarding;

    if (shouldShowMainScreen) {
      return const MainShellScreen();
    } else {
      return const OnboardingScreen();
    }
  }
}

class GlufriApp extends ConsumerStatefulWidget {
  final bool hasSeenOnboarding;
  const GlufriApp({super.key, required this.hasSeenOnboarding});

  @override
  ConsumerState<GlufriApp> createState() => _GlufriAppState();
}

class _GlufriAppState extends ConsumerState<GlufriApp> {
  @override
  void initState() {
    super.initState();
    _setupAuthListener();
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

  void _setupAuthListener() {
    ref.listenManual<UserModel?>(userProvider, (previous, next) async {
      final navigatorContext = navigatorKey.currentContext;
      if (navigatorContext == null) return;
      final l10n = AppLocalizations.of(navigatorContext)!;

      if (previous == null && next != null) {
        final isInteractiveLogin = ref.read(interactiveLoginPendingProvider);
        if (!isInteractiveLogin) return;

        ref.read(interactiveLoginPendingProvider.notifier).state = false;

        ScaffoldMessenger.of(navigatorContext).showSnackBar(
          SnackBar(
            content: Text(l10n.loginSuccess),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );

        navigatorKey.currentState?.popUntil((route) => route.isFirst);
        _handlePostLoginFlow(next.uid);
      } else if (previous != null && next == null) {
        ScaffoldMessenger.of(navigatorContext).showSnackBar(
          SnackBar(
            content: Text(l10n.logoutSuccess),
            backgroundColor: Theme.of(navigatorContext).colorScheme.primary,
          ),
        );
        navigatorKey.currentState?.popUntil((route) => route.isFirst);
      }
    });
  }

  Future<void> _handlePostLoginFlow(String userId) async {
    ref.read(syncInProgressProvider.notifier).state = true;

    try {
      final bool didMergeAndBackup = await _showMigrationDialog(userId);

      if (!didMergeAndBackup && ref.read(isProUserProvider)) {
        final syncService = ref.read(syncServiceProvider);

        final futures = await Future.wait([
          syncService.getLatestPurchaseDateFromLocal(),
          syncService.getLatestPurchaseDateFromCloud(),
        ]);
        final localLatestDate = futures[0];
        final cloudLatestDate = futures[1];

        if (localLatestDate == null && cloudLatestDate == null) {
          // Nessun dato da sincronizzare
        } else if (localLatestDate == null ||
            (cloudLatestDate != null &&
                cloudLatestDate.isAfter(localLatestDate))) {
          await syncService.restoreFromCloud(mergeWithLocal: true);
          final navContext = navigatorKey.currentContext;
          if (mounted && navContext != null && navContext.mounted) {
            ScaffoldMessenger.of(navContext).showSnackBar(
              SnackBar(content: Text(AppLocalizations.of(navContext)!.restoreSuccess)),
            );
          }
          _invalidateAllDataProviders();
        } else if (cloudLatestDate == null ||
            localLatestDate.isAfter(cloudLatestDate)) {
          await syncService.backupToCloud();
          final navContext = navigatorKey.currentContext;
          if (mounted && navContext != null && navContext.mounted) {
            ScaffoldMessenger.of(navContext).showSnackBar(
              SnackBar(content: Text(AppLocalizations.of(navContext)!.backupSuccess)),
            );
          }
          _invalidateAllDataProviders();
        }
      }
    } catch (e) {
      debugPrint('[Sync & Migration] Errore: $e');
      final navContext = navigatorKey.currentContext;
      if (mounted && navContext != null && navContext.mounted) {
        ScaffoldMessenger.of(navContext).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(navContext)!.syncError),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        ref.read(syncInProgressProvider.notifier).state = false;
      }
    }
  }

  Future<bool> _showMigrationDialog(String newUserId) async {
    final context = navigatorKey.currentContext;
    if (context == null) return false;

    final l10n = AppLocalizations.of(context)!;
    final localBoxName = 'purchases_$localUserId';
    bool didMergeAndBackup = false;

    if (await Hive.boxExists(localBoxName)) {
      final localBox = await Hive.openBox<PurchaseModel>(localBoxName);

      try {
        if (localBox.isNotEmpty && context.mounted) {
          final choice = await showDialog<String>(
            context: context,
            barrierDismissible: false,
            builder: (ctx) => AlertDialog(
              title: Text(l10n.migrationDialogTitle),
              content: Text(l10n.migrationDialogBody(localBox.length)),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop('delete'),
                  child: Text(l10n.migrationDialogActionDelete),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop('ignore'),
                  child: Text(l10n.migrationDialogActionIgnore),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(ctx).pop('merge'),
                  child: Text(l10n.migrationDialogActionMerge),
                ),
              ],
            ),
          );

          if (choice == 'merge') {
            final userBox = await Hive.openBox<PurchaseModel>(
              'purchases_$newUserId',
            );

            final Map<String, PurchaseModel> itemsToMigrate = {};
            for (final oldPurchase in localBox.values) {
              final newItems = oldPurchase.items.map((oldItem) {
                return PurchaseItemModel(
                  id: oldItem.id,
                  name: oldItem.name,
                  unitPrice: oldItem.unitPrice,
                  quantity: oldItem.quantity,
                  barcode: oldItem.barcode,
                  imagePath: oldItem.imagePath,
                  isGlutenFree: oldItem.isGlutenFree,
                  unitValue: oldItem.unitValue,
                  unitOfMeasure: oldItem.unitOfMeasure,
                );
              }).toList();

              final newPurchase = PurchaseModel(
                id: oldPurchase.id,
                date: oldPurchase.date,
                store: oldPurchase.store,
                total: oldPurchase.total,
                items: newItems,
                currency: oldPurchase.currency,
              );

              itemsToMigrate[newPurchase.id] = newPurchase;
            }

            if (itemsToMigrate.isNotEmpty) {
              await userBox.putAll(itemsToMigrate);
            }

            await localBox.clear();

            // Migra anche eventuali supermercati salvati localmente dall'utente ospite.
            final localStoreBoxName = 'stores_$localUserId';
            if (await Hive.boxExists(localStoreBoxName)) {
              final localStoreBox = await Hive.openBox<StoreModel>(
                localStoreBoxName,
              );
              if (localStoreBox.isNotEmpty) {
                final userStoreBox = await Hive.openBox<StoreModel>(
                  'stores_$newUserId',
                );
                for (final s in localStoreBox.values) {
                  final copy = StoreModel(
                    id: s.id,
                    name: s.name,
                    businessName: s.businessName,
                    vatNumber: s.vatNumber,
                    address: s.address,
                    city: s.city,
                    postalCode: s.postalCode,
                    province: s.province,
                    country: s.country,
                    phone: s.phone,
                    notes: s.notes,
                    latitude: s.latitude,
                    longitude: s.longitude,
                  );
                  await userStoreBox.put(copy.id, copy);
                }
                await localStoreBox.clear();
              }
            }

            if (ref.read(isProUserProvider)) {
              await ref.read(syncServiceProvider).backupToCloud();
              didMergeAndBackup = true;
            }

            _invalidateAllDataProviders();

            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.migrationSuccess)),
              );
            }
          } else if (choice == 'delete') {
            await localBox.clear();
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.migrationDeleted)),
              );
            }
          }
        }
      } finally {
        if (localBox.isOpen) {
          await localBox.close();
        }
      }
    }

    return didMergeAndBackup;
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);

    return MaterialApp(
      title: 'Glufri',
      navigatorKey: navigatorKey,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: AuthWrapper(hasInitiallySeenOnboarding: widget.hasSeenOnboarding),
      debugShowCheckedModeBanner: false,
    );
  }
}
