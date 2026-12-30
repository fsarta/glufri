import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/features/budget/domain/celiac_voucher_presets.dart';
import 'package:glufri/features/budget/presentation/providers/budget_providers.dart';
import 'package:glufri/features/monetization/presentation/providers/monetization_provider.dart';
import 'package:glufri/features/shell/presentation/screens/main_shell_screen.dart';
import 'package:intl/intl.dart';

/// Banner compatto mostrato nella Cronologia Acquisti per gli utenti Pro
/// che hanno almeno un budget mensile configurato.
class MonthlyBudgetBanner extends ConsumerWidget {
  const MonthlyBudgetBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(isProUserProvider)) {
      return const SizedBox.shrink();
    }

    final budgetAsync = ref.watch(currentMonthBudgetProvider);
    final budget = budgetAsync.valueOrNull;
    if (budget == null) {
      return const SizedBox.shrink();
    }

    final gfLimit =
        (budget.glutenFreeBudget != null && budget.glutenFreeBudget! > 0)
        ? budget.glutenFreeBudget
        : null;
    final totalLimit = (budget.totalBudget != null && budget.totalBudget! > 0)
        ? budget.totalBudget
        : null;
    if (gfLimit == null && totalLimit == null) {
      return const SizedBox.shrink();
    }

    final spending = ref.watch(currentMonthSpendingProvider(null));
    final voucherConfig = ref.watch(celiacVoucherProvider);
    final gfStatus = computeBudgetStatus(spending.spentGlutenFree, gfLimit);
    final totalStatus = computeBudgetStatus(spending.spentTotal, totalLimit);

    final overallStatus =
        (gfStatus == BudgetStatus.exceeded ||
            totalStatus == BudgetStatus.exceeded)
        ? BudgetStatus.exceeded
        : (gfStatus == BudgetStatus.warning ||
              totalStatus == BudgetStatus.warning)
        ? BudgetStatus.warning
        : BudgetStatus.ok;

    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final accentColor = switch (overallStatus) {
      BudgetStatus.exceeded => theme.colorScheme.error,
      BudgetStatus.warning => Colors.orange.shade800,
      _ => Colors.green.shade700,
    };
    final iconData = switch (overallStatus) {
      BudgetStatus.exceeded => Icons.error_outline,
      BudgetStatus.warning => Icons.warning_amber_rounded,
      _ => Icons.account_balance_wallet_outlined,
    };

    final now = DateTime.now();
    final monthName = DateFormat.MMMM(
      Localizations.localeOf(context).languageCode,
    ).format(now);
    final capitalizedMonth = monthName.isNotEmpty
        ? '${monthName[0].toUpperCase()}${monthName.substring(1)}'
        : monthName;

    // Pill di stato sul budget principale (Totale se presente, altrimenti Senza Glutine).
    final primaryLimit = totalLimit ?? gfLimit!;
    final primarySpent = totalLimit != null
        ? spending.spentTotal
        : spending.spentGlutenFree;
    final primaryDiff = primaryLimit - primarySpent;
    final statusText = primaryDiff < 0
        ? l10n.budgetExceededAmount((-primaryDiff).toStringAsFixed(2))
        : l10n.budgetRemainingAmount(primaryDiff.toStringAsFixed(2));

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
      child: Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: accentColor.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: accentColor.withValues(alpha: 0.35)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            ref.read(selectedShellTabProvider.notifier).state = 2;
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(iconData, size: 20, color: accentColor),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${l10n.monthlyBudget} · $capitalizedMonth',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        statusText,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: accentColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(Icons.chevron_right, size: 18, color: accentColor),
                  ],
                ),
                const SizedBox(height: 8),
                if (gfLimit != null)
                  _CompactBudgetBar(
                    label: voucherConfig.enabled
                        ? l10n.celiacVoucherShort
                        : l10n.glutenFree,
                    spent: spending.spentGlutenFree,
                    limit: gfLimit,
                    color: gfStatus == BudgetStatus.exceeded
                        ? theme.colorScheme.error
                        : gfStatus == BudgetStatus.warning
                        ? Colors.orange.shade800
                        : Colors.green.shade700,
                  ),
                if (gfLimit != null && totalLimit != null)
                  const SizedBox(height: 6),
                if (totalLimit != null)
                  _CompactBudgetBar(
                    label: l10n.total,
                    spent: spending.spentTotal,
                    limit: totalLimit,
                    color: totalStatus == BudgetStatus.exceeded
                        ? theme.colorScheme.error
                        : totalStatus == BudgetStatus.warning
                        ? Colors.orange.shade800
                        : theme.colorScheme.primary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CompactBudgetBar extends StatelessWidget {
  final String label;
  final double spent;
  final double limit;
  final Color color;

  const _CompactBudgetBar({
    required this.label,
    required this.spent,
    required this.limit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = (spent / limit).clamp(0.0, 1.0);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: theme.textTheme.bodySmall),
            Text(
              '${spent.toStringAsFixed(2)} € / ${limit.toStringAsFixed(2)} €',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        LinearProgressIndicator(
          value: progress,
          minHeight: 6,
          borderRadius: BorderRadius.circular(4),
          backgroundColor: color.withValues(alpha: 0.18),
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      ],
    );
  }
}
