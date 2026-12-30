import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:glufri/features/purchase/data/models/purchase_item_model.dart';
import 'package:glufri/features/purchase/data/models/purchase_model.dart';
import 'package:glufri/features/purchase/presentation/providers/purchase_providers.dart';

class CartState {
  final String? originalPurchaseId;
  final List<PurchaseItemModel> items;
  final String? storeName;
  final DateTime? date;
  final double total;
  final String? receiptImagePath;

  CartState({
    this.originalPurchaseId,
    this.items = const [],
    this.storeName,
    this.date,
    this.total = 0.0,
    this.receiptImagePath,
  });

  CartState copyWith({
    String? originalPurchaseId,
    List<PurchaseItemModel>? items,
    String? storeName,
    DateTime? date,
    String? receiptImagePath,
    bool clearReceiptImage = false,
  }) {
    final newItems = items ?? this.items;
    final newTotal = newItems.fold(0.0, (sum, item) => sum + item.subtotal);

    return CartState(
      originalPurchaseId: originalPurchaseId ?? this.originalPurchaseId,
      items: newItems,
      storeName: storeName ?? this.storeName,
      date: date ?? this.date,
      total: newTotal,
      receiptImagePath: clearReceiptImage
          ? null
          : (receiptImagePath ?? this.receiptImagePath),
    );
  }
}

class CartNotifier extends StateNotifier<CartState> {
  final Ref _ref;
  CartNotifier(this._ref) : super(CartState());

  void addItem(PurchaseItemModel item) {
    state = state.copyWith(items: [...state.items, item]);
  }

  void updateItem(PurchaseItemModel updatedItem) {
    final newItems = [
      for (final item in state.items)
        if (item.id == updatedItem.id) updatedItem else item,
    ];
    state = state.copyWith(items: newItems);
  }

  void removeItem(String itemId) {
    state = state.copyWith(
      items: state.items.where((item) => item.id != itemId).toList(),
    );
  }

  void setStoreName(String name) {
    state = state.copyWith(storeName: name);
  }

  void setDate(DateTime newDate) {
    state = state.copyWith(date: newDate);
  }

  void setReceiptImagePath(String? path) {
    if (path == null || path.isEmpty) {
      state = state.copyWith(clearReceiptImage: true);
    } else {
      state = state.copyWith(receiptImagePath: path);
    }
  }

  void loadPurchase(PurchaseModel purchase, {bool isDuplicate = false}) {
    state = CartState(
      originalPurchaseId: isDuplicate ? null : purchase.id,
      items: List<PurchaseItemModel>.from(purchase.items),
      storeName: purchase.store,
      date: isDuplicate ? DateTime.now() : purchase.date,
      total: purchase.total,
      receiptImagePath: isDuplicate ? null : purchase.receiptImagePath,
    );
  }

  Future<void> savePurchase() async {
    if (state.items.isEmpty) return;

    final isEditing = state.originalPurchaseId != null;

    final purchase = PurchaseModel(
      id: isEditing ? state.originalPurchaseId! : const Uuid().v4(),
      date: state.date ?? DateTime.now(),
      store: state.storeName,
      total: state.total,
      items: state.items,
      currency: 'EUR',
      receiptImagePath: state.receiptImagePath,
    );

    final repository = _ref.read(purchaseRepositoryProvider);

    if (isEditing) {
      await repository.updatePurchase(purchase);
    } else {
      await repository.addPurchase(purchase);
    }

    reset();

    _ref.invalidate(allPurchasesProvider);
    _ref.invalidate(purchaseListProvider);
  }

  void reset() {
    state = CartState();
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  return CartNotifier(ref);
});
