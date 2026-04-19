import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/content.dart';
import 'network/api_client.dart';
import 'network/content_repository.dart';
import 'storage/local_store.dart';

final localStoreProvider = Provider<LocalStore>((ref) => LocalStore.instance);

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(ref.watch(localStoreProvider));
});

final contentRepositoryProvider = Provider<ContentRepository>((ref) {
  return ContentRepository(ref.watch(apiClientProvider));
});

final categoriesProvider = FutureProvider<List<CategoryEntity>>((ref) async {
  return ref.watch(contentRepositoryProvider).categories();
});

final homeProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return ref.watch(contentRepositoryProvider).home();
});

final favoritesProvider = StateNotifierProvider<FavoritesNotifier, List<Map<String, dynamic>>>((ref) {
  return FavoritesNotifier(ref.watch(localStoreProvider));
});

class FavoritesNotifier extends StateNotifier<List<Map<String, dynamic>>> {
  FavoritesNotifier(this._store) : super(_store.favorites());
  final LocalStore _store;

  bool isFavorite(String type, int id) => _store.isFavorite(type, id);

  Future<void> toggle(String type, int id, Map<String, dynamic> data) async {
    await _store.toggleFavorite(type, id, data);
    state = _store.favorites();
  }

  void reload() => state = _store.favorites();
}

final downloadsProvider = StateNotifierProvider<DownloadsNotifier, List<Map<String, dynamic>>>((ref) {
  return DownloadsNotifier(ref.watch(localStoreProvider));
});

class DownloadsNotifier extends StateNotifier<List<Map<String, dynamic>>> {
  DownloadsNotifier(this._store) : super(_store.downloads());
  final LocalStore _store;

  Future<void> record(Map<String, dynamic> rec) async {
    await _store.recordDownload(rec);
    state = _store.downloads();
  }

  void reload() => state = _store.downloads();
}

final preferencesProvider = StateNotifierProvider<PreferencesNotifier, Map<String, dynamic>>((ref) {
  return PreferencesNotifier(ref.watch(localStoreProvider), ref.watch(contentRepositoryProvider));
});

class PreferencesNotifier extends StateNotifier<Map<String, dynamic>> {
  PreferencesNotifier(this._store, this._repo) : super(_store.preferences);
  final LocalStore _store;
  final ContentRepository _repo;

  Future<void> update(Map<String, dynamic> next) async {
    state = next;
    await _store.setPreferences(next);
    try {
      await _repo.updatePreferences(next);
    } catch (_) {
      // Offline is fine — we re-sync on next app start.
    }
  }

  void reload() => state = _store.preferences;
}
