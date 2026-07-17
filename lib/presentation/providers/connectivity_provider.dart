import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/translation_repository.dart';

enum OfflineStatus { ready, checking, initializing }

class ConnectivityState {
  final OfflineStatus status;
  final bool ocrReady;
  final bool translationReady;

  const ConnectivityState({
    this.status = OfflineStatus.ready,
    this.ocrReady = true,
    this.translationReady = true,
  });

  ConnectivityState copyWith({
    OfflineStatus? status,
    bool? ocrReady,
    bool? translationReady,
  }) {
    return ConnectivityState(
      status: status ?? this.status,
      ocrReady: ocrReady ?? this.ocrReady,
      translationReady: translationReady ?? this.translationReady,
    );
  }
}

class ConnectivityNotifier extends StateNotifier<ConnectivityState> {
  final TranslationRepository _repository;

  ConnectivityNotifier(this._repository)
      : super(const ConnectivityState()) {
    _checkModelStatus();
  }

  Future<void> _checkModelStatus() async {
    state = state.copyWith(status: OfflineStatus.checking);

    try {
      // OCR is always ready (bundled with ML Kit)
      // Check if translation models are downloaded
      final nepaliReady = await _repository.isModelDownloaded('nepali');

      state = ConnectivityState(
        status: OfflineStatus.ready,
        ocrReady: true,
        translationReady: nepaliReady,
      );
    } catch (_) {
      state = const ConnectivityState(
        status: OfflineStatus.ready,
        ocrReady: true,
        translationReady: false,
      );
    }
  }

  Future<void> checkConnection() async {
    await _checkModelStatus();
  }

  Future<bool> downloadModels(String language) async {
    state = state.copyWith(status: OfflineStatus.initializing);
    final success = await _repository.downloadModel(language);
    state = state.copyWith(
      status: OfflineStatus.ready,
      translationReady: success,
    );
    return success;
  }
}

final connectivityProvider =
    StateNotifierProvider<ConnectivityNotifier, ConnectivityState>((ref) {
  return ConnectivityNotifier(ref.read(translationRepositoryProvider));
});
