import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glufri/features/purchase/data/models/purchase_item_model.dart';
import 'package:glufri/features/purchase/data/models/purchase_model.dart';
import 'package:glufri/features/purchase/domain/repositories/purchase_repository.dart';
import 'package:glufri/features/purchase/presentation/providers/cart_provider.dart';
import 'package:glufri/features/purchase/presentation/providers/purchase_providers.dart';
import 'package:mocktail/mocktail.dart';

class MockPurchaseRepository extends Mock implements PurchaseRepository {}

void main() {
  late MockPurchaseRepository mockPurchaseRepository;
  late ProviderContainer container;

  final tItem = PurchaseItemModel(
    id: '1',
    name: 'Test Item',
    unitPrice: 10,
    quantity: 2,
  );

  setUpAll(() {
    registerFallbackValue(
      PurchaseModel(id: 'fallback', date: DateTime(2025), total: 0, items: []),
    );
  });

  setUp(() {
    mockPurchaseRepository = MockPurchaseRepository();
    when(
      () => mockPurchaseRepository.addPurchase(any()),
    ).thenAnswer((_) async {});
    when(
      () => mockPurchaseRepository.updatePurchase(any()),
    ).thenAnswer((_) async {});

    container = ProviderContainer(
      overrides: [
        purchaseRepositoryProvider.overrideWithValue(mockPurchaseRepository),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  test('initial state is correct (empty cart)', () {
    final cartState = container.read(cartProvider);

    expect(cartState.items, isEmpty);
    expect(cartState.storeName, isNull);
    expect(cartState.date, isNull);
    expect(cartState.total, 0.0);
    expect(cartState.originalPurchaseId, isNull);
  });

  test('addItem correctly adds an item and updates total', () {
    final notifier = container.read(cartProvider.notifier);
    notifier.addItem(tItem);

    final newState = container.read(cartProvider);
    expect(newState.items.length, 1);
    expect(newState.items.first.name, 'Test Item');
    expect(newState.total, 20.0);
  });

  test('removeItem correctly removes an item and updates total', () {
    final notifier = container.read(cartProvider.notifier);
    notifier.addItem(tItem);
    notifier.removeItem('1');

    final newState = container.read(cartProvider);
    expect(newState.items, isEmpty);
    expect(newState.total, 0.0);
  });

  test('setDate updates cart date', () {
    final notifier = container.read(cartProvider.notifier);
    final customDate = DateTime(2025, 5, 10, 14, 30);
    notifier.setDate(customDate);

    expect(container.read(cartProvider).date, customDate);
  });

  test('savePurchase calls repository.addPurchase when not editing', () async {
    final notifier = container.read(cartProvider.notifier);
    notifier.addItem(tItem);

    await notifier.savePurchase();

    verify(() => mockPurchaseRepository.addPurchase(any())).called(1);
    verifyNever(() => mockPurchaseRepository.updatePurchase(any()));
  });

  test('savePurchase preserves original date when editing', () async {
    final notifier = container.read(cartProvider.notifier);
    final originalDate = DateTime(2024, 11, 20, 9, 15);
    final existingPurchase = PurchaseModel(
      id: 'existing-id',
      date: originalDate,
      total: 20,
      items: [tItem],
    );

    notifier.loadPurchase(existingPurchase, isDuplicate: false);
    await notifier.savePurchase();

    final captured = verify(
      () => mockPurchaseRepository.updatePurchase(captureAny()),
    ).captured.single as PurchaseModel;
    expect(captured.date, originalDate);
    expect(captured.id, 'existing-id');
    verifyNever(() => mockPurchaseRepository.addPurchase(any()));
  });

  test('loadPurchase with isDuplicate resets id and uses a new date', () {
    final notifier = container.read(cartProvider.notifier);
    final oldDate = DateTime(2023, 1, 1);
    final existingPurchase = PurchaseModel(
      id: 'old-id',
      date: oldDate,
      store: 'Esselunga',
      total: 20,
      items: [tItem],
    );

    notifier.loadPurchase(existingPurchase, isDuplicate: true);

    final state = container.read(cartProvider);
    expect(state.originalPurchaseId, isNull);
    expect(state.storeName, 'Esselunga');
    expect(state.date, isNotNull);
    expect(state.date!.isAfter(oldDate), isTrue);
  });

  test('reset correctly clears the state', () {
    final notifier = container.read(cartProvider.notifier);
    notifier.addItem(tItem);
    notifier.setStoreName('Test Store');
    notifier.setDate(DateTime(2025, 1, 1));

    notifier.reset();

    final newState = container.read(cartProvider);
    expect(newState.items, isEmpty);
    expect(newState.storeName, isNull);
    expect(newState.date, isNull);
    expect(newState.total, 0.0);
  });
}
