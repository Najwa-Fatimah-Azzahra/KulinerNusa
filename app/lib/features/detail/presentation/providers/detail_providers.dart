import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/place_model.dart';
import '../../data/detail_service.dart';

final detailServiceProvider = Provider<DetailService>((_) => DetailService());

final placeFavoriteProvider = StateNotifierProvider.family
    .autoDispose<PlaceFavoriteNotifier, AsyncValue<bool>, String>(
  (ref, placeId) => PlaceFavoriteNotifier(ref.read(detailServiceProvider), placeId),
);

class PlaceFavoriteNotifier extends StateNotifier<AsyncValue<bool>> {
  final DetailService _svc;
  final String placeId;

  PlaceFavoriteNotifier(this._svc, this.placeId) : super(const AsyncLoading()) {
    _load();
  }

  Future<void> _load() async {
    try {
      final v = await _svc.getFavoriteStatus(placeId);
      state = AsyncData(v);
    } catch (_) {
      state = const AsyncData(false);
    }
  }

  Future<void> toggle() async {
    final cur = state.valueOrNull ?? false;
    state = AsyncData(!cur);
    try {
      final next = await _svc.toggleFavorite(placeId, cur);
      state = AsyncData(next);
    } catch (_) {
      state = AsyncData(cur);
    }
  }
}

final favoritesProvider = FutureProvider.autoDispose<List<PlaceModel>>((ref) {
  return ref.read(detailServiceProvider).getFavorites();
});

final historyProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
  return ref.read(detailServiceProvider).getHistory();
});
