import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

@immutable
class PurchaseFilterState {
  final String searchQuery;
  final DateTimeRange? dateRange;
  final bool onlyGlutenFree;

  const PurchaseFilterState({
    this.searchQuery = '',
    this.dateRange,
    this.onlyGlutenFree = false,
  });

  PurchaseFilterState copyWith({
    String? searchQuery,
    DateTimeRange? dateRange,
    bool clearDateRange = false,
    bool? onlyGlutenFree,
  }) {
    return PurchaseFilterState(
      searchQuery: searchQuery ?? this.searchQuery,
      dateRange: clearDateRange ? null : (dateRange ?? this.dateRange),
      onlyGlutenFree: onlyGlutenFree ?? this.onlyGlutenFree,
    );
  }
}

class PurchaseFilterNotifier extends StateNotifier<PurchaseFilterState> {
  Timer? _debounce;

  PurchaseFilterNotifier() : super(const PurchaseFilterState());

  void setSearchQuery(String query, {bool immediate = false}) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    if (immediate || query.isEmpty) {
      state = state.copyWith(searchQuery: query);
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 250), () {
      state = state.copyWith(searchQuery: query);
    });
  }

  void setDateRange(DateTimeRange? range) {
    state = state.copyWith(dateRange: range);
  }

  void clearDateRange() {
    state = state.copyWith(clearDateRange: true);
  }

  void toggleOnlyGlutenFree() {
    state = state.copyWith(onlyGlutenFree: !state.onlyGlutenFree);
  }

  void clearFilters() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    state = const PurchaseFilterState();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}

final purchaseFilterProvider =
    StateNotifierProvider<PurchaseFilterNotifier, PurchaseFilterState>((ref) {
      return PurchaseFilterNotifier();
    });
