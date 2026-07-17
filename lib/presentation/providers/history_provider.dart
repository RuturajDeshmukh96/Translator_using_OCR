import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/translation_repository.dart';

class HistoryState {
  final bool isLoading;
  final List<Map<String, dynamic>> items;
  final String? error;
  final int currentPage;
  final int totalItems;

  const HistoryState({
    this.isLoading = false,
    this.items = const [],
    this.error,
    this.currentPage = 1,
    this.totalItems = 0,
  });

  HistoryState copyWith({
    bool? isLoading,
    List<Map<String, dynamic>>? items,
    String? error,
    int? currentPage,
    int? totalItems,
  }) {
    return HistoryState(
      isLoading: isLoading ?? this.isLoading,
      items: items ?? this.items,
      error: error,
      currentPage: currentPage ?? this.currentPage,
      totalItems: totalItems ?? this.totalItems,
    );
  }
}

class HistoryNotifier extends StateNotifier<HistoryState> {
  final TranslationRepository _repository;

  HistoryNotifier(this._repository) : super(const HistoryState());

  Future<void> loadHistory({int page = 1}) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final data = await _repository.fetchHistory(page: page);
      final items = (data['items'] as List?)
              ?.map((e) => e as Map<String, dynamic>)
              .toList() ??
          [];

      state = state.copyWith(
        isLoading: false,
        items: page == 1 ? items : [...state.items, ...items],
        currentPage: page,
        totalItems: data['total'] as int? ?? items.length,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Failed to load history');
    }
  }

  Future<void> deleteItem(String historyId) async {
    try {
      await _repository.deleteHistory(historyId);
      state = state.copyWith(
        items: state.items
            .where((item) => item['history_id'] != historyId)
            .toList(),
        totalItems: state.totalItems - 1,
      );
    } catch (e) {
      state = state.copyWith(error: 'Failed to delete');
    }
  }

  void refresh() {
    loadHistory(page: 1);
  }
}

final historyProvider =
    StateNotifierProvider<HistoryNotifier, HistoryState>((ref) {
  return HistoryNotifier(ref.read(translationRepositoryProvider));
});
