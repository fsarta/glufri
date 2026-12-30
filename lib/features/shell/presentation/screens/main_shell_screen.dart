// lib/features/shell/presentation/screens/main_shell_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/features/backup/domain/user_model.dart';
import 'package:glufri/features/backup/presentation/providers/sync_providers.dart';
import 'package:glufri/features/backup/presentation/providers/user_provider.dart';
import 'package:glufri/features/backup/presentation/screens/login_screen.dart';
import 'package:glufri/features/budget/presentation/screens/budget_screen.dart';
import 'package:glufri/features/favorites/presentation/screens/favorite_products_screen.dart';
import 'package:glufri/features/monetization/presentation/providers/monetization_provider.dart';
import 'package:glufri/features/monetization/presentation/screens/upsell_screen.dart';
import 'package:glufri/features/purchase/presentation/screens/purchase_history_screen.dart';
import 'package:glufri/features/settings/presentation/screens/settings_screen.dart';
import 'package:glufri/features/shopping_list/presentation/screens/shopping_lists_screen.dart';
import 'package:glufri/features/statistics/presentation/screens/statistics_screen.dart';
import 'package:glufri/features/store/presentation/screens/stores_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Indice del tab attivo nella shell principale (modificabile anche dai widget figli).
final selectedShellTabProvider = StateProvider<int>((ref) => 0);

class MainShellScreen extends ConsumerStatefulWidget {
  const MainShellScreen({super.key});

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen> {
  static const String _lastTabIndexKey = 'lastTabIndex';

  static const List<Widget> _screens = <Widget>[
    PurchaseHistoryScreen(), // 0
    ShoppingListsScreen(), // 1
    BudgetScreen(), // 2
    FavoriteProductsScreen(), // 3
    SettingsScreen(), // 4
  ];

  static const Set<int> _proScreenIndexes = {1, 2, 3};

  @override
  void initState() {
    super.initState();
    _loadLastTabIndex();
  }

  Future<void> _loadLastTabIndex() async {
    final prefs = await SharedPreferences.getInstance();
    final lastIndex = prefs.getInt(_lastTabIndexKey) ?? 0;
    if (mounted) {
      ref.read(selectedShellTabProvider.notifier).state = lastIndex;
    }
  }

  Future<void> _persistTabIndex(int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastTabIndexKey, index);
  }

  Future<void> _onItemTapped(int index) async {
    final isPro = ref.read(isProUserProvider);

    if (_proScreenIndexes.contains(index) && !isPro) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const UpsellScreen()),
      );
      return;
    }

    await _persistTabIndex(index);
    ref.read(selectedShellTabProvider.notifier).state = index;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isSyncing = ref.watch(syncInProgressProvider);
    final isPro = ref.watch(isProUserProvider);
    final selectedIndex = ref.watch(selectedShellTabProvider);
    final effectiveIndex =
        (!isPro && _proScreenIndexes.contains(selectedIndex))
        ? 0
        : selectedIndex;

    ref.listen<int>(selectedShellTabProvider, (previous, next) {
      if (previous != next &&
          !( !isPro && _proScreenIndexes.contains(next))) {
        _persistTabIndex(next);
      }
    });

    return Scaffold(
      drawer: _AppDrawer(
        currentIndex: effectiveIndex,
        onItemTapped: (index) {
          Navigator.of(context).pop();
          _onItemTapped(index);
        },
      ),
      body: Stack(
        children: [
          IndexedStack(index: effectiveIndex, children: _screens),
          if (isSyncing)
            const ColoredBox(
              color: Colors.black45,
              child: Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: const Icon(Icons.history),
            label: l10n.purchaseHistory,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.list_alt_outlined),
            label: l10n.navLists,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.assessment_outlined),
            label: l10n.navBudget,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.favorite_border),
            label: l10n.navFavorites,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings),
            label: l10n.settings,
          ),
        ],
        currentIndex: effectiveIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: false,
      ),
    );
  }
}

class _AppDrawer extends ConsumerWidget {
  final int currentIndex;
  final ValueChanged<int> onItemTapped;

  const _AppDrawer({required this.currentIndex, required this.onItemTapped});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(userProvider);
    final isPro = ref.watch(isProUserProvider);

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _buildDrawerHeader(context, user),
          _buildDrawerItem(
            context,
            icon: Icons.history,
            text: l10n.purchaseHistory,
            index: 0,
          ),
          _buildDrawerItem(
            context,
            icon: Icons.list_alt_outlined,
            text: l10n.shoppingLists,
            index: 1,
            isProFeature: true,
            userIsPro: isPro,
          ),
          _buildDrawerItem(
            context,
            icon: Icons.assessment_outlined,
            text: l10n.monthlyBudget,
            index: 2,
            isProFeature: true,
            userIsPro: isPro,
          ),
          _buildDrawerItem(
            context,
            icon: Icons.favorite_border,
            text: l10n.favoriteProducts,
            index: 3,
            isProFeature: true,
            userIsPro: isPro,
          ),
          ListTile(
            leading: const Icon(Icons.bar_chart_rounded),
            title: Text(l10n.statisticsTitle),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const StatisticsScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.storefront_outlined),
            title: Text(l10n.savedStoresTitle),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const StoresScreen()),
              );
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.settings,
            text: l10n.settings,
            index: 4,
          ),
          const Divider(),
          if (user != null)
            ListTile(
              leading: Icon(
                Icons.logout,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(
                l10n.settingsLogout,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              onTap: () {
                Navigator.of(context).pop();
                ref.read(userProvider.notifier).signOut();
              },
            ),
        ],
      ),
    );
  }

  Widget _buildDrawerHeader(BuildContext context, UserModel? user) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    if (user != null) {
      return UserAccountsDrawerHeader(
        accountName: Text(user.displayName ?? l10n.user),
        accountEmail: Text(user.email ?? ''),
        currentAccountPicture: CircleAvatar(
          backgroundImage: user.photoURL != null
              ? NetworkImage(user.photoURL!)
              : null,
          child: user.photoURL == null
              ? const Icon(Icons.person, size: 40)
              : null,
        ),
        decoration: BoxDecoration(color: theme.colorScheme.primary),
      );
    } else {
      return DrawerHeader(
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withValues(alpha: 0.9),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.person_pin,
              color: theme.colorScheme.onPrimary,
              size: 40,
            ),
            const SizedBox(height: 10),
            Text(
              l10n.userGuest,
              style: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.onPrimary,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              },
              child: Text(
                l10n.loginToSaveData,
                style: TextStyle(
                  color: theme.colorScheme.onPrimary,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String text,
    required int index,
    bool isProFeature = false,
    bool userIsPro = false,
  }) {
    final bool isSelected = currentIndex == index;
    final bool isLocked = isProFeature && !userIsPro;
    final theme = Theme.of(context);

    return ListTile(
      leading: Icon(
        icon,
        color: isSelected
            ? theme.colorScheme.primary
            : (isLocked ? Colors.grey.shade500 : null),
      ),
      title: Text(
        text,
        style: TextStyle(color: isLocked ? Colors.grey.shade500 : null),
      ),
      selected: isSelected,
      selectedTileColor: theme.colorScheme.primary.withValues(alpha: 0.1),
      onTap: () => onItemTapped(index),
      trailing: isLocked
          ? Icon(Icons.lock, size: 18, color: Colors.grey.shade600)
          : null,
    );
  }
}
