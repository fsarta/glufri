import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/features/settings/presentation/providers/settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Fasce d'età previste per il Buono Celiachia italiano (D.M. 10 agosto 2018).
enum CeliacAgeGroup {
  age6m5y,
  age6to9,
  age10to13,
  age14to17,
  age18to59,
  age60plus,
}

enum CeliacGender { male, female }

/// Dai 10 anni in su il limite mensile SSN/ASL varia in base al sesso.
bool ageGroupNeedsGender(CeliacAgeGroup group) {
  return group != CeliacAgeGroup.age6m5y && group != CeliacAgeGroup.age6to9;
}

/// Preset ufficiale del tetto mensile erogabile per il Buono Celiachia (SSN/ASL).
/// Riferimento: D.M. 10 agosto 2018 (limiti mensili in EUR per fascia d'età e sesso).
class CeliacVoucherPreset {
  final String id;
  final String labelIt;
  final double monthlyAmount;

  const CeliacVoucherPreset({
    required this.id,
    required this.labelIt,
    required this.monthlyAmount,
  });
}

const List<CeliacVoucherPreset> kCeliacVoucherPresets = [
  CeliacVoucherPreset(id: 'age_6m_5y', labelIt: '6m–5a', monthlyAmount: 56),
  CeliacVoucherPreset(id: 'age_6_9', labelIt: '6–9a', monthlyAmount: 70),
  CeliacVoucherPreset(id: 'age_10_13_m', labelIt: '10–13a M', monthlyAmount: 100),
  CeliacVoucherPreset(id: 'age_10_13_f', labelIt: '10–13a F', monthlyAmount: 90),
  CeliacVoucherPreset(id: 'age_14_17_m', labelIt: '14–17a M', monthlyAmount: 124),
  CeliacVoucherPreset(id: 'age_14_17_f', labelIt: '14–17a F', monthlyAmount: 99),
  CeliacVoucherPreset(id: 'age_18_59_m', labelIt: '18–59a M', monthlyAmount: 110),
  CeliacVoucherPreset(id: 'age_18_59_f', labelIt: '18–59a F', monthlyAmount: 90),
  CeliacVoucherPreset(id: 'age_60_m', labelIt: '60+ M', monthlyAmount: 89),
  CeliacVoucherPreset(id: 'age_60_f', labelIt: '60+ F', monthlyAmount: 75),
];

/// Restituisce il preset ufficiale corrispondente alla fascia d'età e al sesso selezionati.
CeliacVoucherPreset findCeliacVoucherPreset(
  CeliacAgeGroup group,
  CeliacGender gender,
) {
  final id = switch (group) {
    CeliacAgeGroup.age6m5y => 'age_6m_5y',
    CeliacAgeGroup.age6to9 => 'age_6_9',
    CeliacAgeGroup.age10to13 =>
      gender == CeliacGender.male ? 'age_10_13_m' : 'age_10_13_f',
    CeliacAgeGroup.age14to17 =>
      gender == CeliacGender.male ? 'age_14_17_m' : 'age_14_17_f',
    CeliacAgeGroup.age18to59 =>
      gender == CeliacGender.male ? 'age_18_59_m' : 'age_18_59_f',
    CeliacAgeGroup.age60plus =>
      gender == CeliacGender.male ? 'age_60_m' : 'age_60_f',
  };
  return kCeliacVoucherPresets.firstWhere((p) => p.id == id);
}

/// Decodifica un `presetId` salvato in fascia d'età e sesso.
({CeliacAgeGroup ageGroup, CeliacGender gender})? parsePresetId(
  String? presetId,
) {
  return switch (presetId) {
    'age_6m_5y' => (ageGroup: CeliacAgeGroup.age6m5y, gender: CeliacGender.male),
    'age_6_9' => (ageGroup: CeliacAgeGroup.age6to9, gender: CeliacGender.male),
    'age_10_13_m' => (
      ageGroup: CeliacAgeGroup.age10to13,
      gender: CeliacGender.male,
    ),
    'age_10_13_f' => (
      ageGroup: CeliacAgeGroup.age10to13,
      gender: CeliacGender.female,
    ),
    'age_14_17_m' => (
      ageGroup: CeliacAgeGroup.age14to17,
      gender: CeliacGender.male,
    ),
    'age_14_17_f' => (
      ageGroup: CeliacAgeGroup.age14to17,
      gender: CeliacGender.female,
    ),
    'age_18_59_m' => (
      ageGroup: CeliacAgeGroup.age18to59,
      gender: CeliacGender.male,
    ),
    'age_18_59_f' => (
      ageGroup: CeliacAgeGroup.age18to59,
      gender: CeliacGender.female,
    ),
    'age_60_m' => (ageGroup: CeliacAgeGroup.age60plus, gender: CeliacGender.male),
    'age_60_f' => (
      ageGroup: CeliacAgeGroup.age60plus,
      gender: CeliacGender.female,
    ),
    _ => null,
  };
}

class CeliacVoucherConfig {
  final bool enabled;
  final String? presetId;
  final double? customAmount;
  final bool autoApplyMonthly;

  const CeliacVoucherConfig({
    this.enabled = false,
    this.presetId,
    this.customAmount,
    this.autoApplyMonthly = true,
  });

  double? get effectiveAmount {
    if (customAmount != null && customAmount! > 0) return customAmount;
    if (presetId == null) return null;
    for (final p in kCeliacVoucherPresets) {
      if (p.id == presetId) return p.monthlyAmount;
    }
    return null;
  }

  CeliacVoucherConfig copyWith({
    bool? enabled,
    String? presetId,
    bool clearPresetId = false,
    double? customAmount,
    bool clearCustomAmount = false,
    bool? autoApplyMonthly,
  }) {
    return CeliacVoucherConfig(
      enabled: enabled ?? this.enabled,
      presetId: clearPresetId ? null : (presetId ?? this.presetId),
      customAmount:
          clearCustomAmount ? null : (customAmount ?? this.customAmount),
      autoApplyMonthly: autoApplyMonthly ?? this.autoApplyMonthly,
    );
  }
}

class CeliacVoucherNotifier extends StateNotifier<CeliacVoucherConfig> {
  static const _enabledKey = 'celiac_voucher_enabled';
  static const _presetKey = 'celiac_voucher_preset_id';
  static const _amountKey = 'celiac_voucher_amount';
  static const _autoApplyKey = 'celiac_voucher_auto_apply';

  CeliacVoucherNotifier() : super(const CeliacVoucherConfig()) {
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final enabled = prefs.getBool(_enabledKey) ?? false;
      final presetId = prefs.getString(_presetKey);
      final amount = prefs.getDouble(_amountKey);
      final autoApply = prefs.getBool(_autoApplyKey) ?? true;
      if (mounted) {
        state = CeliacVoucherConfig(
          enabled: enabled,
          presetId: presetId,
          customAmount: amount,
          autoApplyMonthly: autoApply,
        );
      }
    } catch (_) {
      // Ignora errori di lettura SharedPreferences (es. nei test).
    }
  }

  Future<void> setEnabled(bool enabled) async {
    state = state.copyWith(enabled: enabled);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_enabledKey, enabled);
    } catch (_) {}
  }

  Future<void> configure({
    required CeliacVoucherPreset preset,
    required bool autoApplyMonthly,
  }) async {
    state = CeliacVoucherConfig(
      enabled: true,
      presetId: preset.id,
      customAmount: preset.monthlyAmount,
      autoApplyMonthly: autoApplyMonthly,
    );
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_enabledKey, true);
      await prefs.setString(_presetKey, preset.id);
      await prefs.setDouble(_amountKey, preset.monthlyAmount);
      await prefs.setBool(_autoApplyKey, autoApplyMonthly);
    } catch (_) {}
  }

  Future<void> disable() async {
    state = state.copyWith(enabled: false);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_enabledKey, false);
    } catch (_) {}
  }

  Future<void> selectPreset(CeliacVoucherPreset preset) async {
    await configure(preset: preset, autoApplyMonthly: state.autoApplyMonthly);
  }

  Future<void> setCustomAmount(double? amount) async {
    state = state.copyWith(
      clearPresetId: true,
      customAmount: amount,
      clearCustomAmount: amount == null,
    );
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_presetKey);
      if (amount == null) {
        await prefs.remove(_amountKey);
      } else {
        await prefs.setDouble(_amountKey, amount);
      }
    } catch (_) {}
  }
}

final celiacVoucherProvider =
    StateNotifierProvider<CeliacVoucherNotifier, CeliacVoucherConfig>((ref) {
      return CeliacVoucherNotifier();
    });

/// Indica se mostrare la funzione Buono Celiachia italiano nella schermata Budget.
/// Dipende esclusivamente da Paese/Regione (mai dalla lingua!) o se già attivato.
final isItalianVoucherAvailableProvider = Provider<bool>((ref) {
  final voucher = ref.watch(celiacVoucherProvider);
  if (voucher.enabled) return true;
  final countrySetting = ref.watch(countrySettingProvider);
  final deviceCountryCode =
      WidgetsBinding.instance.platformDispatcher.locale.countryCode;
  return isItalyRegion(
    setting: countrySetting,
    deviceCountryCode: deviceCountryCode,
  );
});
