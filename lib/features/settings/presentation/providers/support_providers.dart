// lib/features/settings/presentation/providers/support_providers.dart

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glufri/features/settings/data/local_fallback_faqs.dart';
import 'package:glufri/features/settings/data/models/faq_model.dart';
import 'package:glufri/features/settings/presentation/providers/settings_provider.dart';

/// Recupera le FAQ da Firestore nella lingua attiva con fallback locale offline.
final faqListProvider = FutureProvider<List<FaqModel>>((ref) async {
  final currentLocale = ref.watch(localeProvider);

  String languageCode;
  if (currentLocale != null) {
    languageCode = currentLocale.languageCode;
  } else {
    languageCode = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  }

  const supportedLanguages = ['it', 'en', 'es', 'de', 'fr'];
  if (!supportedLanguages.contains(languageCode)) {
    languageCode = 'en';
  }

  try {
    final snapshot = await FirebaseFirestore.instance
        .collection('faqs')
        .orderBy('order')
        .get()
        .timeout(const Duration(seconds: 4));

    final remoteFaqs = snapshot.docs
        .map((doc) => FaqModel.fromFirestore(doc, languageCode))
        .toList();

    if (remoteFaqs.isNotEmpty) {
      return remoteFaqs;
    }
  } catch (e) {
    debugPrint('[FAQ] Fallback locale usato (errore/offline Firestore): $e');
  }

  return getLocalFallbackFaqs(languageCode);
});

class FaqSearchNotifier extends StateNotifier<String> {
  Timer? _debounce;
  FaqSearchNotifier() : super('');

  void setSearchQuery(String query, {bool immediate = false}) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    if (immediate || query.isEmpty) {
      state = query;
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 250), () {
      state = query;
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}

final faqSearchNotifierProvider =
    StateNotifierProvider<FaqSearchNotifier, String>((ref) {
      return FaqSearchNotifier();
    });

final filteredFaqProvider = Provider<List<FaqModel>>((ref) {
  final allFaqs = ref.watch(faqListProvider).valueOrNull ?? [];
  final query = ref.watch(faqSearchNotifierProvider).toLowerCase().trim();

  if (query.isEmpty) {
    return allFaqs;
  }

  return allFaqs.where((faq) {
    final questionMatch = faq.question.toLowerCase().contains(query);
    final answerMatch = faq.answer.toLowerCase().contains(query);
    final keywordMatch = faq.keywords.any(
      (keyword) => keyword.toLowerCase().contains(query),
    );
    return questionMatch || answerMatch || keywordMatch;
  }).toList();
});
