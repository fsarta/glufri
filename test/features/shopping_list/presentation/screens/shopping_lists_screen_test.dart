import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/features/shopping_list/data/models/shopping_list_item_model.dart';
import 'package:glufri/features/shopping_list/data/models/shopping_list_model.dart';
import 'package:glufri/features/shopping_list/presentation/providers/shopping_list_providers.dart';
import 'package:glufri/features/shopping_list/presentation/screens/shopping_lists_screen.dart';
import 'package:hive/hive.dart';
import 'package:mocktail/mocktail.dart';

class MockShoppingListActions extends Mock implements ShoppingListActions {}

class MockShoppingListBox extends Mock implements Box<ShoppingListModel> {}

class MockShoppingListItemBox extends Mock
    implements Box<ShoppingListItemModel> {}

void main() {
  late MockShoppingListActions mockActions;

  Widget createTestWidget() {
    return ProviderScope(
      overrides: [
        shoppingListsProvider.overrideWith((ref) => Stream.value([])),
        shoppingListBoxProvider.overrideWith(
          (ref) => Future.value(MockShoppingListBox()),
        ),
        shoppingListItemBoxProvider.overrideWith(
          (ref) => Future.value(MockShoppingListItemBox()),
        ),
        shoppingListActionsProvider.overrideWithValue(mockActions),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('it'),
        home: ShoppingListsScreen(),
      ),
    );
  }

  setUp(() {
    mockActions = MockShoppingListActions();
  });

  testWidgets(
    'should create a new list when user enters a name and taps create',
    (tester) async {
      when(
        () => mockActions.createNewList(any()),
      ).thenAnswer((_) async => 'some_id');

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byWidgetPredicate(
          (widget) =>
              widget is TextField &&
              widget.decoration?.labelText == "Nome della lista",
        ),
        'Spesa di Natale',
      );

      await tester.tap(find.text('Crea'));
      await tester.pumpAndSettle();

      verify(() => mockActions.createNewList('Spesa di Natale')).called(1);
    },
  );
}
