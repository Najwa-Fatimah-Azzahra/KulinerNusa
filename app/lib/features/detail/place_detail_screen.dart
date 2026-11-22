import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/place_model.dart';
import '../../models/review_model.dart';
import '../review/review_service.dart';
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
    _load();
    // Catat VIEW
    ref.read(_svcProvider).logEvent(widget.placeId, 'VIEW');
  }

  void _load() {
    setState(() {
      _placeFuture = ref.read(_svcProvider).fetchPlace(widget.placeId);
    });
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
        return _PlaceDetailView(place: snap.data!, onRefresh: _load);
      },
    );
  }
}

class _PlaceDetailView extends ConsumerStatefulWidget {
  final PlaceModel place;
  final VoidCallback onRefresh;
  const _PlaceDetailView({required this.place, required this.onRefresh});

  @override
  ConsumerState<_PlaceDetailView> createState() => _PlaceDetailViewState();
}

class _PlaceDetailViewState extends ConsumerState<_PlaceDetailView> {
  final _reviewSvc = ReviewService();
  late Future<List<ReviewModel>> _reviewsFuture;

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  void _loadReviews() {
    setState(() {
      _reviewsFuture = _reviewSvc.getReviews(widget.place.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final favState = ref.watch(_favProvider(widget.place.id));
    final favNotifier = ref.read(_favProvider(widget.place.id).notifier);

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
        title: Text(widget.place.name, overflow: TextOverflow.ellipsis),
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
            onPressed: () => _showReportDialog(context),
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
                  color: widget.place.isOpen ? Colors.green : Colors.grey,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  widget.place.isOpen ? 'Buka' : 'Tutup',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
              if (widget.place.openTime != null) ...[
                const SizedBox(width: 8),
                Text('${widget.place.openTime} – ${widget.place.closeTime ?? '?'}',
                    style: const TextStyle(fontSize: 13)),
              ],
              const Spacer(),
              if (widget.place.halal)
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
          _InfoRow(Icons.location_on_outlined, widget.place.address),
          _InfoRow(Icons.location_city, '${widget.place.city} • ${widget.place.type}'),
          _InfoRow(Icons.attach_money,
              '${widget.place.priceRangeFormatted} (${widget.place.priceMin.toString()} – ${widget.place.priceMax.toString()})'),
          if (widget.place.ratingAvg > 0)
            _InfoRow(Icons.star_rate_rounded,
                '${widget.place.ratingAvg.toStringAsFixed(1)} ⭐ (${widget.place.ratingCount} ulasan)'),

          // ── Masakan / Tag ────────────────────────────────────────
          if (widget.place.cuisine.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: widget.place.cuisine
                  .map((c) => Chip(label: Text(c), padding: EdgeInsets.zero))
                  .toList(),
            ),
          ],

          // ── Menu Andalan ─────────────────────────────────────────
          if (widget.place.signatureMenu.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Menu Andalan', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 6),
            ...widget.place.signatureMenu.map((m) => Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Row(children: [
                    const Icon(Icons.restaurant_menu, size: 16),
                    const SizedBox(width: 6),
                    Text(m),
                  ]),
                )),
          ],

          const SizedBox(height: 24),
          // ── Tombol Aksi (Mockup 7: Rute & Pesan Online) ──────────
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  icon: const Icon(Icons.near_me_outlined, size: 18),
                  label: const Text('Buka Rute', style: TextStyle(fontWeight: FontWeight.bold)),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFC84825),
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => _openRoute(context),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  icon: const Icon(Icons.delivery_dining, size: 18),
                  label: const Text('Pesan Online', style: TextStyle(fontWeight: FontWeight.bold)),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF2E6B4D),
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => _openGoFood(context),
                ),
              ),
            ],
          ),

          const Divider(height: 36),

          // ── Ulasan & Penilaian ──────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Ulasan (${widget.place.ratingCount})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              FilledButton.tonalIcon(
                icon: const Icon(Icons.rate_review_outlined, size: 18),
                label: const Text('Tulis Ulasan'),
                onPressed: () async {
                  final result = await context.push<bool>(
                    '/review/${widget.place.id}',
                    extra: widget.place.name,
                  );
                  if (result == true) {
                    widget.onRefresh();
                    _loadReviews();
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          FutureBuilder<List<ReviewModel>>(
            future: _reviewsFuture,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()),
                );
              }
              final reviews = snap.data ?? [];
              if (reviews.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'Belum ada ulasan. Jadilah yang pertama mengulas!',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                );
              }
              return Column(
                children: reviews.map((r) => _buildReviewCard(r)).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(ReviewModel review) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: Text(
                    review.userName.isNotEmpty ? review.userName[0].toUpperCase() : 'U',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(review.userName, style: const TextStyle(fontWeight: FontWeight.bold)),
                      Row(
                        children: List.generate(
                          5,
                          (i) => Icon(
                            i < review.rating ? Icons.star_rounded : Icons.star_outline_rounded,
                            size: 16,
                            color: Colors.amber,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.flag_outlined, size: 18),
                  tooltip: 'Laporkan Ulasan',
                  onPressed: () => _showReportReviewDialog(review.id),
                ),
              ],
            ),
            if (review.comment != null && review.comment!.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(review.comment!),
            ],
            if (review.photos.isNotEmpty) ...[
              const SizedBox(height: 8),
              SizedBox(
                height: 72,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: review.photos.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    final photo = review.photos[idx];
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        photo.fullUrl,
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 72,
                          height: 72,
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.broken_image, size: 24, color: Colors.grey),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showReportReviewDialog(String reviewId) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Laporkan Ulasan'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            hintText: 'Alasan: spam, kata kasar, tidak pantas...',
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
                await _reviewSvc.reportReview(reviewId, ctrl.text.trim());
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Laporan ulasan terkirim')),
                  );
                }
              } catch (_) {
                if (mounted) {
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

  Future<void> _openRoute(BuildContext context) async {
    final uri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=${widget.place.lat},${widget.place.lng}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      ref.read(_svcProvider).logEvent(widget.place.id, 'ROUTE_OPENED');
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak dapat membuka aplikasi Maps')),
        );
      }
    }
  }

  Future<void> _openGoFood(BuildContext context) async {
    final q = Uri.encodeComponent(widget.place.name);
    final uri = Uri.parse('https://gofood.co.id/surabaya/restaurants?search=$q');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _showReportDialog(BuildContext context) {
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
                await ref.read(_svcProvider).reportPlace(widget.place.id, ctrl.text.trim());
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
