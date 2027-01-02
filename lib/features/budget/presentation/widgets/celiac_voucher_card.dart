import 'package:flutter/material.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/features/budget/domain/celiac_voucher_presets.dart';

String _ageGroupLabel(AppLocalizations l10n, CeliacAgeGroup group) {
  return switch (group) {
    CeliacAgeGroup.age6m5y => l10n.celiacVoucherAge6m5y,
    CeliacAgeGroup.age6to9 => l10n.celiacVoucherAge6_9,
    CeliacAgeGroup.age10to13 => '10–13',
    CeliacAgeGroup.age14to17 => '14–17',
    CeliacAgeGroup.age18to59 => '18–59',
    CeliacAgeGroup.age60plus => '60+',
  };
}

String _presetDisplaySummary(AppLocalizations l10n, String? presetId) {
  final parsed = parsePresetId(presetId);
  if (parsed == null) return l10n.celiacVoucherSubtitle;
  final ageText = _ageGroupLabel(l10n, parsed.ageGroup);
  if (!ageGroupNeedsGender(parsed.ageGroup)) return ageText;
  final genderText = parsed.gender == CeliacGender.male
      ? l10n.celiacVoucherGenderMale
      : l10n.celiacVoucherGenderFemale;
  return '$ageText · $genderText';
}

/// Card compatta e moderna per il Buono Celiachia italiano (SSN/ASL).
/// Sostituisce i 10 chip inline con una tessera pulita + BottomSheet guidato.
class CeliacVoucherCard extends StatelessWidget {
  final CeliacVoucherConfig config;
  final VoidCallback onConfigure;
  final VoidCallback onDisable;

  const CeliacVoucherCard({
    super.key,
    required this.config,
    required this.onConfigure,
    required this.onDisable,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = isDark ? Colors.green.shade300 : Colors.green.shade800;
    final amount = config.effectiveAmount;

    if (!config.enabled || amount == null) {
      return Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.medical_services_outlined, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.celiacVoucherShort,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      l10n.celiacVoucherCompactSubtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonal(
                onPressed: onConfigure,
                child: Text(l10n.celiacVoucherConfigure),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1B3A24), const Color(0xFF15291C)]
              : [const Color(0xFFE8F5E9), const Color(0xFFF1F8E9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: (isDark ? Colors.green.shade400 : Colors.green.shade600)
              .withValues(alpha: 0.35),
        ),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: isDark ? 0.25 : 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.medical_services_outlined,
                  color: accent,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.celiacVoucherShort,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: accent,
                      ),
                    ),
                    Text(
                      _presetDisplaySummary(l10n, config.presetId),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isDark ? Colors.green.shade800 : Colors.green.shade700,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${amount.toStringAsFixed(0)} €${l10n.celiacVoucherPerMonth}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              if (config.autoApplyMonthly)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: isDark ? 0.22 : 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.autorenew, size: 13, color: accent),
                      const SizedBox(width: 4),
                      Text(
                        l10n.celiacVoucherAutoBadge,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              const Spacer(),
              TextButton.icon(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  foregroundColor: accent,
                ),
                icon: const Icon(Icons.tune, size: 16),
                label: Text(l10n.edit),
                onPressed: onConfigure,
              ),
              TextButton(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  foregroundColor: theme.colorScheme.error,
                ),
                onPressed: onDisable,
                child: Text(l10n.celiacVoucherDisable),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Apre un BottomSheet guidato per configurare fascia d'età, sesso e rinnovo automatico.
Future<({CeliacVoucherPreset preset, bool autoApplyMonthly})?>
showCeliacVoucherSheet(
  BuildContext context, {
  required CeliacVoucherConfig initialConfig,
}) {
  return showModalBottomSheet<
    ({CeliacVoucherPreset preset, bool autoApplyMonthly})
  >(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _CeliacVoucherSheetBody(initialConfig: initialConfig),
  );
}

class _CeliacVoucherSheetBody extends StatefulWidget {
  final CeliacVoucherConfig initialConfig;

  const _CeliacVoucherSheetBody({required this.initialConfig});

  @override
  State<_CeliacVoucherSheetBody> createState() =>
      _CeliacVoucherSheetBodyState();
}

class _CeliacVoucherSheetBodyState extends State<_CeliacVoucherSheetBody> {
  late CeliacAgeGroup _ageGroup;
  late CeliacGender _gender;
  late bool _autoApplyMonthly;

  @override
  void initState() {
    super.initState();
    final parsed = parsePresetId(widget.initialConfig.presetId);
    _ageGroup = parsed?.ageGroup ?? CeliacAgeGroup.age18to59;
    _gender = parsed?.gender ?? CeliacGender.male;
    _autoApplyMonthly = widget.initialConfig.autoApplyMonthly;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = isDark ? Colors.green.shade300 : Colors.green.shade800;
    final needsGender = ageGroupNeedsGender(_ageGroup);
    final preset = findCeliacVoucherPreset(_ageGroup, _gender);

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.celiacVoucherSheetTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.celiacVoucherSheetSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              l10n.celiacVoucherAgeGroupLabel,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final group in CeliacAgeGroup.values)
                  ChoiceChip(
                    label: Text(_ageGroupLabel(l10n, group)),
                    selected: _ageGroup == group,
                    onSelected: (_) => setState(() => _ageGroup = group),
                  ),
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              child: needsGender
                  ? Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.celiacVoucherGenderLabel,
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          SegmentedButton<CeliacGender>(
                            segments: [
                              ButtonSegment(
                                value: CeliacGender.male,
                                icon: const Icon(Icons.male, size: 18),
                                label: Text(l10n.celiacVoucherGenderMale),
                              ),
                              ButtonSegment(
                                value: CeliacGender.female,
                                icon: const Icon(Icons.female, size: 18),
                                label: Text(l10n.celiacVoucherGenderFemale),
                              ),
                            ],
                            selected: {_gender},
                            onSelectionChanged: (sel) =>
                                setState(() => _gender = sel.first),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: isDark ? 0.2 : 0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.green.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.celiacVoucherMonthlyCapLabel,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    '${preset.monthlyAmount.toStringAsFixed(0)} €',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: accent,
                    ),
                  ),
                  Text(
                    l10n.celiacVoucherPerMonth,
                    style: theme.textTheme.bodySmall?.copyWith(color: accent),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.celiacVoucherAutoApplyTitle),
              subtitle: Text(l10n.celiacVoucherAutoApplySubtitle),
              value: _autoApplyMonthly,
              onChanged: (v) => setState(() => _autoApplyMonthly = v),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: const Icon(Icons.check),
              label: Text(l10n.celiacVoucherSaveAndApply),
              onPressed: () => Navigator.of(context).pop((
                preset: preset,
                autoApplyMonthly: _autoApplyMonthly,
              )),
            ),
          ],
        ),
      ),
    );
  }
}
