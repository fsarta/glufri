// lib/features/monetization/presentation/screens/upsell_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/core/config/app_legal_config.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/core/widgets/glufri_logo.dart';
import 'package:glufri/features/monetization/presentation/providers/monetization_provider.dart';
import 'package:glufri/features/settings/presentation/screens/privacy_policy_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class UpsellScreen extends ConsumerStatefulWidget {
  const UpsellScreen({super.key});

  @override
  ConsumerState<UpsellScreen> createState() => _UpsellScreenState();
}

class _UpsellScreenState extends ConsumerState<UpsellScreen> {
  ProPlanType _selectedPlan = ProPlanType.lifetime;

  Future<void> _openTerms() async {
    final uri = Uri.parse(AppLegalConfig.termsOfUseUrl);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final monetizationState = ref.watch(monetizationProvider);

    final yearlyPrice = monetizationState.yearlyProduct?.price ?? '5,99 €';
    final lifetimePrice = monetizationState.lifetimeProduct?.price ?? '14,99 €';
    final selectedPriceLabel = _selectedPlan == ProPlanType.lifetime
        ? lifetimePrice
        : '$yearlyPrice${l10n.upsellPerYear}';

    ref.listen<MonetizationState>(monetizationProvider, (previous, next) {
      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage &&
          context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: theme.colorScheme.error,
          ),
        );
      }
    });

    ref.listen<bool>(isProUserProvider, (previous, isPro) {
      if (isPro && previous != true && context.mounted) {
        Navigator.of(context).maybePop();
      }
    });

    return Scaffold(
      appBar: AppBar(title: Text(l10n.upsellTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: GlufriLogo(size: 68)),
            const SizedBox(height: 12),
            Text(
              l10n.upsellHeadline,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.upsellValueTagline,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),

            // Selettore 2 piani: Per sempre (una tantum) + Annuale
            _PlanOptionCard(
              title: l10n.upsellPlanLifetime,
              subtitle: l10n.upsellPlanLifetimeSub,
              price: lifetimePrice,
              priceSuffix: l10n.upsellOneTime,
              badge: l10n.upsellBestValueBadge,
              isSelected: _selectedPlan == ProPlanType.lifetime,
              onTap: () => setState(() => _selectedPlan = ProPlanType.lifetime),
            ),
            const SizedBox(height: 10),
            _PlanOptionCard(
              title: l10n.upsellPlanYearly,
              subtitle: l10n.upsellPlanYearlySub,
              price: yearlyPrice,
              priceSuffix: l10n.upsellPerYear,
              isSelected: _selectedPlan == ProPlanType.yearly,
              onTap: () => setState(() => _selectedPlan = ProPlanType.yearly),
            ),

            const SizedBox(height: 24),
            Text(
              l10n.comparisonTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildComparisonTable(l10n, theme),
            const SizedBox(height: 20),

            _FeatureDetail(
              icon: Icons.cloud_sync_rounded,
              title: l10n.proFeatureTitleBackup,
              body: l10n.proFeatureBodyBackup,
            ),
            _FeatureDetail(
              icon: Icons.hdr_off_rounded,
              title: l10n.proFeatureTitleNoAds,
              body: l10n.proFeatureBodyNoAds,
            ),
            _FeatureDetail(
              icon: Icons.list_alt_rounded,
              title: l10n.proFeatureTitleLists,
              body: l10n.proFeatureBodyLists,
            ),
            _FeatureDetail(
              icon: Icons.favorite_rounded,
              title: l10n.proFeatureTitleFavorites,
              body: l10n.proFeatureBodyFavorites,
            ),
            _FeatureDetail(
              icon: Icons.history_toggle_off_rounded,
              title: l10n.proFeatureTitleHistory,
              body: l10n.proFeatureBodyHistory,
            ),
            _FeatureDetail(
              icon: Icons.document_scanner_rounded,
              title: l10n.proFeatureTitleExport,
              body: l10n.proFeatureBodyExport,
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            border: Border(top: BorderSide(color: theme.dividerColor)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton(
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: monetizationState.isPurchasing
                    ? null
                    : () => ref
                          .read(monetizationProvider.notifier)
                          .purchasePlan(_selectedPlan),
                child: monetizationState.isPurchasing
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        l10n.upsellContinueWithPrice(selectedPriceLabel),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
              const SizedBox(height: 6),
              Text(
                _selectedPlan == ProPlanType.yearly
                    ? l10n.upsellRenewalDisclaimer
                    : l10n.upsellLifetimeDisclaimer,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 4),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 4,
                children: [
                  TextButton(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: monetizationState.isPurchasing
                        ? null
                        : () => ref
                              .read(monetizationProvider.notifier)
                              .restorePurchases(),
                    child: Text(
                      l10n.upsellRestore,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  Text(
                    '·',
                    style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PrivacyPolicyScreen(),
                      ),
                    ),
                    child: Text(
                      l10n.privacyPolicyTitle,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  Text(
                    '·',
                    style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: _openTerms,
                    child: Text(
                      l10n.upsellTermsOfUse,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlanOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String price;
  final String priceSuffix;
  final String? badge;
  final bool isSelected;
  final VoidCallback onTap;

  const _PlanOptionCard({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.priceSuffix,
    this.badge,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borderColor = isSelected
        ? theme.colorScheme.primary
        : theme.colorScheme.outlineVariant;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: isSelected ? 2 : 1),
          color: isSelected
              ? theme.colorScheme.primary.withValues(alpha: 0.08)
              : theme.cardColor,
        ),
        child: Row(
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outline,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (badge != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.shade700,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            badge!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  price,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
                Text(
                  priceSuffix,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureDetail extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _FeatureDetail({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 26, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(body, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget _buildComparisonTable(AppLocalizations l10n, ThemeData theme) {
  return Table(
    border: TableBorder.all(
      color: theme.dividerColor,
      borderRadius: BorderRadius.circular(10),
    ),
    columnWidths: const {
      0: FlexColumnWidth(2.1),
      1: FlexColumnWidth(1.0),
      2: FlexColumnWidth(0.9),
    },
    children: [
      TableRow(
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(10),
            topRight: Radius.circular(10),
          ),
        ),
        children: [
          _tableHeader(l10n.featureHeader, textAlign: TextAlign.start),
          _tableHeader(l10n.freeHeader),
          _tableHeader(l10n.proHeader, isPro: true),
        ],
      ),
      _tableRow(l10n.monthlyBudget, '✔️', '✔️'),
      _tableRow(
        l10n.shoppingLists,
        l10n.tableValueFree1,
        l10n.tableValueUnlimited,
      ),
      _tableRow(
        l10n.favoriteProducts,
        l10n.tableValueFree15,
        l10n.tableValueUnlimited,
      ),
      _tableRow(l10n.exportReport, l10n.tableValueVideo, '✔️'),
      _tableRow(l10n.proFeatureTitleHistory, l10n.tableValueVideo24h, '✔️'),
      _tableRow(l10n.statisticsTitle, l10n.tableValue6m, l10n.tableValue12m),
      _tableRow(l10n.proFeatureTitleBackup, '—', '✔️'),
      _tableRow(l10n.proFeatureTitleNoAds, 'Ads', l10n.tableValueZeroAds),
    ],
  );
}

TableRow _tableRow(String feature, String freeValue, String proValue) {
  return TableRow(
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        child: Text(feature, style: const TextStyle(fontSize: 13)),
      ),
      Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Text(freeValue, style: const TextStyle(fontSize: 13)),
        ),
      ),
      Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Text(
            proValue,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.green.shade700,
            ),
          ),
        ),
      ),
    ],
  );
}

Widget _tableHeader(
  String text, {
  TextAlign textAlign = TextAlign.center,
  bool isPro = false,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
    child: Text(
      text,
      textAlign: textAlign,
      style: TextStyle(
        fontWeight: FontWeight.bold,
        color: isPro ? Colors.green.shade800 : null,
      ),
    ),
  );
}
