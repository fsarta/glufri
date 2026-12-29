import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/features/store/data/models/store_model.dart';
import 'package:glufri/features/store/domain/services/nearby_store_service.dart';
import 'package:glufri/features/store/presentation/providers/store_providers.dart';
import 'package:uuid/uuid.dart';

/// Apre il dialog per creare o modificare un supermercato salvato (con tutti i dati opzionali).
Future<StoreModel?> showAddEditStoreDialog(
  BuildContext context, {
  StoreModel? store,
  String? initialName,
  NearbyStoreSuggestion? fromSuggestion,
}) {
  return showDialog<StoreModel>(
    context: context,
    builder: (_) => _AddEditStoreDialogContent(
      store: store,
      initialName: initialName,
      fromSuggestion: fromSuggestion,
    ),
  );
}

class _AddEditStoreDialogContent extends ConsumerStatefulWidget {
  final StoreModel? store;
  final String? initialName;
  final NearbyStoreSuggestion? fromSuggestion;

  const _AddEditStoreDialogContent({
    this.store,
    this.initialName,
    this.fromSuggestion,
  });

  @override
  ConsumerState<_AddEditStoreDialogContent> createState() =>
      _AddEditStoreDialogContentState();
}

class _AddEditStoreDialogContentState
    extends ConsumerState<_AddEditStoreDialogContent> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _businessNameController;
  late final TextEditingController _vatController;
  late final TextEditingController _addressController;
  late final TextEditingController _postalCodeController;
  late final TextEditingController _cityController;
  late final TextEditingController _provinceController;
  late final TextEditingController _countryController;
  late final TextEditingController _phoneController;
  late final TextEditingController _notesController;

  double? _latitude;
  double? _longitude;
  bool _isLocating = false;

  @override
  void initState() {
    super.initState();
    final s = widget.store;
    final sug = widget.fromSuggestion;
    _nameController = TextEditingController(
      text: s?.name ?? sug?.name ?? widget.initialName ?? '',
    );
    _businessNameController = TextEditingController(
      text: s?.businessName ?? '',
    );
    _vatController = TextEditingController(text: s?.vatNumber ?? '');
    _addressController = TextEditingController(
      text: s?.address ?? sug?.address ?? '',
    );
    _postalCodeController = TextEditingController(
      text: s?.postalCode ?? sug?.postalCode ?? '',
    );
    _cityController = TextEditingController(text: s?.city ?? sug?.city ?? '');
    _provinceController = TextEditingController(
      text: s?.province ?? sug?.province ?? '',
    );
    _countryController = TextEditingController(
      text: s?.country ?? sug?.country ?? '',
    );
    _phoneController = TextEditingController(text: s?.phone ?? '');
    _notesController = TextEditingController(text: s?.notes ?? '');
    _latitude = s?.latitude ?? sug?.latitude;
    _longitude = s?.longitude ?? sug?.longitude;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _businessNameController.dispose();
    _vatController.dispose();
    _addressController.dispose();
    _postalCodeController.dispose();
    _cityController.dispose();
    _provinceController.dispose();
    _countryController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String? _nullable(TextEditingController c) {
    final v = c.text.trim();
    return v.isEmpty ? null : v;
  }

  Future<void> _captureCurrentLocation() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isLocating = true);
    final res = await ref
        .read(nearbyStoreServiceProvider)
        .getCurrentCoordinates(requestPermissionIfNeeded: true);
    if (!mounted) return;
    setState(() => _isLocating = false);

    if (res.status == GpsLookupStatus.success &&
        res.latitude != null &&
        res.longitude != null) {
      setState(() {
        _latitude = res.latitude;
        _longitude = res.longitude;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.storeLocationCaptured)));
    } else if (res.status == GpsLookupStatus.serviceDisabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.storeLocationServiceDisabled)),
      );
    } else if (res.status == GpsLookupStatus.permissionDenied) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.storeLocationPermissionDenied)),
      );
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;
    final name = _nameController.text.trim();

    await ref.read(storeBoxProvider.future);
    final actions = ref.read(storeActionsProvider);
    if (actions.existsDuplicate(name: name, excludeId: widget.store?.id)) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.storeDuplicateWarning)));
      }
      return;
    }

    final model = StoreModel(
      id: widget.store?.id ?? const Uuid().v4(),
      name: name,
      businessName: _nullable(_businessNameController),
      vatNumber: _nullable(_vatController),
      address: _nullable(_addressController),
      city: _nullable(_cityController),
      postalCode: _nullable(_postalCodeController),
      province: _nullable(_provinceController),
      country: _nullable(_countryController),
      phone: _nullable(_phoneController),
      notes: _nullable(_notesController),
      latitude: _latitude,
      longitude: _longitude,
    );

    await actions.saveStore(model);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.storeSaved)));
    Navigator.of(context).pop(model);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEditing = widget.store != null;

    return AlertDialog(
      title: Text(isEditing ? l10n.editStore : l10n.addStore),
      content: SizedBox(
        width: double.maxFinite,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: l10n.storeNameLabel,
                    prefixIcon: const Icon(Icons.storefront_outlined),
                  ),
                  textCapitalization: TextCapitalization.words,
                  validator: (v) =>
                      (v?.trim().isEmpty ?? true) ? l10n.requiredField : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _businessNameController,
                  decoration: InputDecoration(labelText: l10n.storeBusinessName),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _vatController,
                  decoration: InputDecoration(labelText: l10n.storeVatNumber),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _addressController,
                  decoration: InputDecoration(
                    labelText: l10n.storeAddress,
                    prefixIcon: const Icon(Icons.location_on_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    SizedBox(
                      width: 100,
                      child: TextFormField(
                        controller: _postalCodeController,
                        decoration: InputDecoration(
                          labelText: l10n.storePostalCode,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _cityController,
                        decoration: InputDecoration(labelText: l10n.storeCity),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _provinceController,
                        decoration: InputDecoration(
                          labelText: l10n.storeProvince,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _countryController,
                        decoration: InputDecoration(
                          labelText: l10n.storeCountry,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: l10n.storePhone,
                    prefixIcon: const Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: InputDecoration(labelText: l10n.storeNotes),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.storeCoordinates,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: _isLocating
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.my_location, size: 18),
                        label: Text(
                          (_latitude != null && _longitude != null)
                              ? '${_latitude!.toStringAsFixed(5)}, ${_longitude!.toStringAsFixed(5)}'
                              : l10n.storeUseCurrentLocation,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onPressed: _isLocating ? null : _captureCurrentLocation,
                      ),
                    ),
                    if (_latitude != null && _longitude != null)
                      IconButton(
                        tooltip: l10n.cancel,
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _latitude = null;
                            _longitude = null;
                          });
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }
}
