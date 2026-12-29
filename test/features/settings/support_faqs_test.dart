import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glufri/core/l10n/app_localizations.dart';
import 'package:glufri/features/settings/data/local_fallback_faqs.dart';
import 'package:glufri/features/settings/presentation/providers/support_providers.dart';
import 'package:glufri/features/settings/presentation/screens/support_screen.dart';

void main() {
  group('getLocalFallbackFaqs', () {
    test('returns 6 non-empty localized FAQs for all 5 supported languages', () {
      for (final lang in ['it', 'en', 'de', 'es', 'fr']) {
        final faqs = getLocalFallbackFaqs(lang);
        expect(faqs.length, 6, reason: 'Expected 6 FAQs for $lang');
        for (final faq in faqs) {
          expect(faq.question.trim(), isNotEmpty);
          expect(faq.answer.trim(), isNotEmpty);
          expect(faq.keywords, isNotEmpty);
        }
      }
    });

    test('falls back to English for unsupported language codes', () {
      final unknown = getLocalFallbackFaqs('ja');
      final english = getLocalFallbackFaqs('en');
      expect(unknown.first.question, english.first.question);
    });
  });

  group('FaqSearchNotifier', () {
    test('debounces updates and supports immediate clear', () async {
      final notifier = FaqSearchNotifier();
      addTearDown(notifier.dispose);

      notifier.setSearchQuery('budget');
      expect(notifier.state, isEmpty);

      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(notifier.state, 'budget');

      notifier.setSearchQuery('', immediate: true);
      expect(notifier.state, isEmpty);
    });
  });

  testWidgets('SupportScreen renders fallback FAQs, filters, and clears search', (
    tester,
  ) async {
    final fallbackIt = getLocalFallbackFaqs('it');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          faqListProvider.overrideWith((ref) => Future.value(fallbackIt)),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('it'),
          home: SupportScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(fallbackIt.first.question), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzzz_non_existent');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('Nessuna risposta trovata.'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.clear));
    await tester.pumpAndSettle();

    final textField = tester.widget<TextField>(find.byType(TextField));
    expect(textField.controller?.text, isEmpty);
    expect(find.text(fallbackIt.first.question), findsOneWidget);
  });
}
