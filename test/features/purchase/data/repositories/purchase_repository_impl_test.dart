import 'package:flutter_test/flutter_test.dart';
import 'package:glufri/features/purchase/data/datasources/purchase_local_datasource.dart';
import 'package:glufri/features/purchase/data/datasources/purchase_remote_datasource.dart';
import 'package:glufri/features/purchase/data/models/purchase_model.dart';
import 'package:glufri/features/purchase/data/repositories/purchase_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

class MockPurchaseLocalDataSource extends Mock
    implements PurchaseLocalDataSource {}

class MockPurchaseRemoteDataSource extends Mock
    implements PurchaseRemoteDataSource {}

void main() {
  late MockPurchaseLocalDataSource mockLocalDataSource;
  late MockPurchaseRemoteDataSource mockRemoteDataSource;
  late PurchaseRepositoryImpl repository;

  final tPurchase = PurchaseModel(
    id: 'p1',
    date: DateTime(2026, 1, 10),
    store: 'Coop',
    total: 12.5,
    items: const [],
  );

  setUpAll(() {
    registerFallbackValue(tPurchase);
  });

  setUp(() {
    mockLocalDataSource = MockPurchaseLocalDataSource();
    mockRemoteDataSource = MockPurchaseRemoteDataSource();
    repository = PurchaseRepositoryImpl(
      mockLocalDataSource,
      mockRemoteDataSource,
    );
  });

  group('PurchaseRepositoryImpl', () {
    test('getPurchases delegates to localDataSource', () async {
      when(
        () => mockLocalDataSource.getPurchases(),
      ).thenAnswer((_) async => [tPurchase]);

      final result = await repository.getPurchases();

      expect(result, [tPurchase]);
      verify(() => mockLocalDataSource.getPurchases()).called(1);
      verifyNever(() => mockRemoteDataSource.savePurchase(any()));
    });

    test('addPurchase writes locally and attempts remote sync', () async {
      when(
        () => mockLocalDataSource.addPurchase(any()),
      ).thenAnswer((_) async {});
      when(
        () => mockRemoteDataSource.savePurchase(any()),
      ).thenAnswer((_) async {});

      await repository.addPurchase(tPurchase);

      verify(() => mockLocalDataSource.addPurchase(tPurchase)).called(1);
      verify(() => mockRemoteDataSource.savePurchase(tPurchase)).called(1);
    });

    test(
      'addPurchase succeeds locally even when remote sync throws',
      () async {
        when(
          () => mockLocalDataSource.addPurchase(any()),
        ).thenAnswer((_) async {});
        when(
          () => mockRemoteDataSource.savePurchase(any()),
        ).thenThrow(Exception('offline'));

        await repository.addPurchase(tPurchase);

        verify(() => mockLocalDataSource.addPurchase(tPurchase)).called(1);
      },
    );

    test('updatePurchase writes locally and attempts remote sync', () async {
      when(
        () => mockLocalDataSource.updatePurchase(any()),
      ).thenAnswer((_) async {});
      when(
        () => mockRemoteDataSource.savePurchase(any()),
      ).thenAnswer((_) async {});

      await repository.updatePurchase(tPurchase);

      verify(() => mockLocalDataSource.updatePurchase(tPurchase)).called(1);
      verify(() => mockRemoteDataSource.savePurchase(tPurchase)).called(1);
    });

    test('deletePurchase deletes locally and attempts remote delete', () async {
      when(
        () => mockLocalDataSource.deletePurchase(any()),
      ).thenAnswer((_) async {});
      when(
        () => mockRemoteDataSource.deletePurchase(any()),
      ).thenAnswer((_) async {});

      await repository.deletePurchase('p1');

      verify(() => mockLocalDataSource.deletePurchase('p1')).called(1);
      verify(() => mockRemoteDataSource.deletePurchase('p1')).called(1);
    });
  });
}
