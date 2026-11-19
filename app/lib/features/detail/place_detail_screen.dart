import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/place_model.dart';
import 'detail_service.dart';

final _svcProvider = Provider<DetailService>((_) => DetailService());

final _favProvider = StateNotifierProvider.family
    .autoDispose<_FavNotifier, AsyncValue<bool>, String>(
  (ref, placeId) => _FavNotifier(ref.read(_svcProvider), placeId),
);

class _FavNotifier extends StateNotifier<AsyncValue<bool>> {
  final DetailService _svc;
  final String placeId;

  _FavNotifier(this._svc, this.placeId) : super(const AsyncLoading()) {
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
      state = AsyncData(cur); // rollback
    }
  }
}

class PlaceDetailScreen extends ConsumerStatefulWidget {
  final String placeId;
  const PlaceDetailScreen({super.key, required this.placeId});

  @override
  ConsumerState<PlaceDetailScreen> createState() => _PlaceDetailScreenState();
}

class _PlaceDetailScreenState extends ConsumerState<PlaceDetailScreen> {
  late Future<PlaceModel> _placeFuture;

  @override
  void initState() {
    super.initState();
    _placeFuture = ref.read(_svcProvider).fetchPlace(widget.placeId);
    // Catat VIEW
    ref.read(_svcProvider).logEvent(widget.placeId, 'VIEW');
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PlaceModel>(
      future: _placeFuture,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snap.hasError) {
          return Scaffold(
            appBar: AppBar(
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/explore');
                  }
                },
              ),
            ),
            body: Center(child: Text('Gagal memuat: ${snap.error}')),
          );
        }
        return _PlaceDetailView(place: snap.data!);
      },
    );
  }
}

class _PlaceDetailView extends ConsumerWidget {
  final PlaceModel place;
  const _PlaceDetailView({required this.place});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favState = ref.watch(_favProvider(place.id));
    final favNotifier = ref.read(_favProvider(place.id).notifier);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/explore');
            }
          },
        ),
        title: Text(place.name, overflow: TextOverflow.ellipsis),
        actions: [
          favState.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)),
            ),
            error: (_, __) => const SizedBox.shrink(),
            data: (isFav) => IconButton(
              icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
              color: isFav ? Colors.red : null,
              tooltip: isFav ? 'Hapus dari Favorit' : 'Simpan ke Favorit',
              onPressed: favNotifier.toggle,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.flag_outlined),
            tooltip: 'Laporkan',
            onPressed: () => _showReportDialog(context, ref),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Status buka / tutup ──────────────────────────────────
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: place.isOpen ? Colors.green : Colors.grey,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  place.isOpen ? 'Buka' : 'Tutup',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
              if (place.openTime != null) ...[
                const SizedBox(width: 8),
                Text('${place.openTime} – ${place.closeTime ?? '?'}',
                    style: const TextStyle(fontSize: 13)),
              ],
              const Spacer(),
              if (place.halal)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text('Halal', style: TextStyle(color: Colors.green, fontSize: 11)),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // ── Info ─────────────────────────────────────────────────
          _InfoRow(Icons.location_on_outlined, place.address),
          _InfoRow(Icons.location_city, '${place.city} • ${place.type}'),
          _InfoRow(Icons.attach_money,
              '${place.priceRangeFormatted} (${place.priceMin.toString()} – ${place.priceMax.toString()})'),
          if (place.ratingAvg > 0)
            _InfoRow(Icons.star_rate_rounded,
                '${place.ratingAvg.toStringAsFixed(1)} ⭐ (${place.ratingCount} ulasan)'),

          // ── Masakan / Tag ────────────────────────────────────────
          if (place.cuisine.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: place.cuisine
                  .map((c) => Chip(label: Text(c), padding: EdgeInsets.zero))
                  .toList(),
            ),
          ],

          // ── Menu Andalan ─────────────────────────────────────────
          if (place.signatureMenu.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Menu Andalan', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 6),
            ...place.signatureMenu.map((m) => Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Row(children: [
                    const Icon(Icons.restaurant_menu, size: 16),
                    const SizedBox(width: 6),
                    Text(m),
                  ]),
                )),
          ],

          const SizedBox(height: 24),
          // ── Tombol Aksi ──────────────────────────────────────────
          FilledButton.icon(
            icon: const Icon(Icons.map_outlined),
            label: const Text('Buka Rute di Maps'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(44)),
            onPressed: () => _openRoute(context, ref),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            icon: const Icon(Icons.delivery_dining),
            label: const Text('Pesan GoFood'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
            onPressed: () => _openGoFood(context),
          ),
        ],
      ),
    );
  }

  Future<void> _openRoute(BuildContext context, WidgetRef ref) async {
    final uri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=${place.lat},${place.lng}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      ref.read(_svcProvider).logEvent(place.id, 'ROUTE_OPENED');
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak dapat membuka aplikasi Maps')),
        );
      }
    }
  }

  Future<void> _openGoFood(BuildContext context) async {
    final q = Uri.encodeComponent(place.name);
    final uri = Uri.parse('https://gofood.co.id/surabaya/restaurants?search=$q');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _showReportDialog(BuildContext context, WidgetRef ref) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Laporkan Tempat'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            hintText: 'Alasan laporan...',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(
            onPressed: () async {
              if (ctrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              try {
                await ref.read(_svcProvider).reportPlace(place.id, ctrl.text.trim());
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Laporan terkirim, terima kasih')),
                  );
                }
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Gagal mengirim laporan')),
                  );
                }
              }
            },
            child: const Text('Kirim'),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoRow(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
