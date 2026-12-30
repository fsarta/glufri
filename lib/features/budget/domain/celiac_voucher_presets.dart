import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

class CeliacVoucherConfig {
  final bool enabled;
  final String? presetId;
  final double? customAmount;

  const CeliacVoucherConfig({
    this.enabled = false,
    this.presetId,
    this.customAmount,
  });

  CeliacVoucherConfig copyWith({
    bool? enabled,
    String? presetId,
    bool clearPresetId = false,
    double? customAmount,
    bool clearCustomAmount = false,
  }) {
    return CeliacVoucherConfig(
      enabled: enabled ?? this.enabled,
      presetId: clearPresetId ? null : (presetId ?? this.presetId),
      customAmount:
          clearCustomAmount ? null : (customAmount ?? this.customAmount),
    );
  }
}

class CeliacVoucherNotifier extends StateNotifier<CeliacVoucherConfig> {
  static const _enabledKey = 'celiac_voucher_enabled';
  static const _presetKey = 'celiac_voucher_preset_id';
  static const _amountKey = 'celiac_voucher_amount';

  CeliacVoucherNotifier() : super(const CeliacVoucherConfig()) {
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final enabled = prefs.getBool(_enabledKey) ?? false;
      final presetId = prefs.getString(_presetKey);
      final amount = prefs.getDouble(_amountKey);
      if (mounted) {
        state = CeliacVoucherConfig(
          enabled: enabled,
          presetId: presetId,
          customAmount: amount,
        );
      }
    } catch (_) {
      // Ignora errori di lettura SharedPreferences.
    }
  }

  Future<void> setEnabled(bool enabled) async {
    state = state.copyWith(enabled: enabled);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, enabled);
  }

  Future<void> selectPreset(CeliacVoucherPreset preset) async {
    state = CeliacVoucherConfig(
      enabled: true,
      presetId: preset.id,
      customAmount: preset.monthlyAmount,
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, true);
    await prefs.setString(_presetKey, preset.id);
    await prefs.setDouble(_amountKey, preset.monthlyAmount);
  }

  Future<void> setCustomAmount(double? amount) async {
    state = state.copyWith(
      clearPresetId: true,
      customAmount: amount,
      clearCustomAmount: amount == null,
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_presetKey);
    if (amount == null) {
      await prefs.remove(_amountKey);
    } else {
      await prefs.setDouble(_amountKey, amount);
    }
  }
}

final celiacVoucherProvider =
    StateNotifierProvider<CeliacVoucherNotifier, CeliacVoucherConfig>((ref) {
      return CeliacVoucherNotifier();
    });
