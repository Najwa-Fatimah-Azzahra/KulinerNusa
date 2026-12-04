import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/models/place_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../review/data/review_service.dart';
import '../../../review/domain/review_model.dart';
import '../providers/detail_providers.dart';
import '../widgets/place_detail_header_section.dart';
import '../widgets/place_review_card.dart';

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
    ref.read(detailServiceProvider).logEvent(widget.placeId, 'VIEW');
  }

  void _load() {
    setState(() {
      _placeFuture = ref.read(detailServiceProvider).fetchPlace(widget.placeId);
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
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: AppColors.danger),
                  const SizedBox(height: 12),
                  Text('Gagal memuat: ${snap.error}', style: const TextStyle(color: AppColors.muted)),
                  const SizedBox(height: 12),
                  PrimaryButton(label: 'Coba Lagi', fullWidth: false, onPressed: _load),
                ],
              ),
            ),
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
    _reviewsFuture = _reviewSvc.getReviews(widget.place.id);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final favState = ref.watch(placeFavoriteProvider(widget.place.id));
    final favNotifier = ref.read(placeFavoriteProvider(widget.place.id).notifier);
    final heroHeight = MediaQuery.sizeOf(context).height * 0.28;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          PlaceDetailHeroBanner(
            place: widget.place,
            height: heroHeight,
            onBack: () => context.canPop() ? context.pop() : context.go('/explore'),
            onReport: () => _showReportDialog(
              title: 'Laporkan Tempat',
              hint: 'Alasan laporan...',
              onSubmit: (reason) => ref.read(detailServiceProvider).reportPlace(widget.place.id, reason),
              successMessage: 'Laporan terkirim, terima kasih',
            ),
            favoriteAction: favState.when(
              loading: () => const SizedBox(
                width: 44,
                height: 44,
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ),
              error: (_, __) => const SizedBox.shrink(),
              data: (isFav) => HeroCircleIconButton(
                icon: isFav ? Icons.favorite : Icons.favorite_border,
                iconColor: isFav ? AppColors.danger : AppColors.ink,
                tooltip: isFav ? 'Hapus dari Favorit' : 'Simpan ke Favorit',
                onTap: favNotifier.toggle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PlaceDetailHeaderSection(
                  place: widget.place,
                  onOpenRoute: () => _openRoute(context),
                  onOpenGoFood: () => _openGoFood(context),
                ),
                const Divider(height: 36, color: AppColors.border),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Ulasan (${widget.place.ratingCount})',
                      style: const TextStyle(color: AppColors.ink, fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                    AccentButton(
                      label: 'Tulis Ulasan',
                      icon: Icons.rate_review_outlined,
                      fullWidth: false,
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
                            style: TextStyle(color: AppColors.muted),
                          ),
                        ),
                      );
                    }
                    return Column(
                      children: reviews
                          .map(
                            (r) => PlaceReviewCard(
                              review: r,
                              onReport: () => _showReportDialog(
                                title: 'Laporkan Ulasan',
                                hint: 'Alasan: spam, kata kasar, tidak pantas...',
                                onSubmit: (reason) => _reviewSvc.reportReview(r.id, reason),
                                successMessage: 'Laporan ulasan terkirim',
                              ),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showReportDialog({
    required String title,
    required String hint,
    required Future<void> Function(String reason) onSubmit,
    required String successMessage,
  }) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          decoration: InputDecoration(hintText: hint),
          maxLines: 3,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(
            onPressed: () async {
              if (ctrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              try {
                await onSubmit(ctrl.text.trim());
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(successMessage)));
                }
              } catch (_) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal mengirim laporan')));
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
      'https://www.google.com/maps/dir/?api=1&destination=${widget.place.lat},${widget.place.lng}',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      ref.read(detailServiceProvider).logEvent(widget.place.id, 'ROUTE_OPENED');
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tidak dapat membuka aplikasi Maps')));
    }
  }

  Future<void> _openGoFood(BuildContext context) async {
    final q = Uri.encodeComponent(widget.place.name);
    final uri = Uri.parse('https://gofood.co.id/surabaya/restaurants?search=$q');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
