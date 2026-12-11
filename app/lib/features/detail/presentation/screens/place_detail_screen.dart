import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/models/place_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../admin/presentation/widgets/admin_dialogs.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../../explore/presentation/providers/explore_controller.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../../../review/data/review_service.dart';
import '../../../review/domain/review_model.dart';
import '../providers/detail_providers.dart';
import '../widgets/place_detail_header_section.dart';
import '../widgets/place_review_card.dart';
import 'place_reviews_screen.dart';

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

  void _onReviewSubmitted() {
    widget.onRefresh();
    _loadReviews();
    ref.invalidate(homeRecommendationsProvider);
    ref.invalidate(homeNearbyPlacesProvider);
    ref.invalidate(exploreControllerProvider);
  }

  @override
  Widget build(BuildContext context) {
    final favState = ref.watch(placeFavoriteProvider(widget.place.id));
    final favNotifier = ref.read(placeFavoriteProvider(widget.place.id).notifier);
    final isAuthenticated = ref.watch(authControllerProvider.select((s) => s.isAuthenticated));
    final isAdmin = ref.watch(authControllerProvider.select((s) => s.user?.role == 'ADMIN'));
    final heroHeight = MediaQuery.sizeOf(context).height * 0.28;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        scrollCacheExtent: const ScrollCacheExtent.pixels(600),
        slivers: [
          SliverToBoxAdapter(
            child: PlaceDetailHeroBanner(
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
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            sliver: SliverToBoxAdapter(
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PlaceDetailHeaderSection(
                  place: widget.place,
                  onOpenRoute: () => _openRoute(context),
                  onOpenGoFood: () => _openGoFood(context),
                ),
                if (isAdmin) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.brownDark,
                        backgroundColor: AppColors.creamSoft,
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                      ),
                      onPressed: () async {
                        final saved = await showEditPlacePhotosSheet(
                          context: context,
                          placeId: widget.place.id,
                          placeName: widget.place.name,
                          initialPhotos: widget.place.photoUrls,
                        );
                        if (saved) {
                          widget.onRefresh();
                          ref.invalidate(homeRecommendationsProvider);
                          ref.invalidate(homeNearbyPlacesProvider);
                          ref.invalidate(exploreControllerProvider);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Foto tempat berhasil diperbarui!')),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.photo_camera_outlined, size: 18),
                      label: const Text('Edit Foto Tempat (Admin)', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
                const Divider(height: 36, color: AppColors.border),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Ulasan',
                      style: TextStyle(color: AppColors.ink, fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                    if (isAuthenticated)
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
                            _onReviewSubmitted();
                          }
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Text(
                        widget.place.ratingAvg.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: AppColors.ink,
                          height: 1,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ReviewStarRow(rating: widget.place.ratingAvg, size: 18),
                          const SizedBox(height: 4),
                          Text(
                            '${widget.place.ratingCount} ulasan',
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                FutureBuilder<List<ReviewModel>>(
                  future: _reviewsFuture,
                  builder: (context, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const PlaceReviewSkeletonList(count: 3);
                    }
                    if (snap.hasError) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.error_outline, color: AppColors.danger, size: 32),
                            const SizedBox(height: 8),
                            const Text(
                              'Gagal memuat ulasan.',
                              style: TextStyle(color: AppColors.muted),
                            ),
                            const SizedBox(height: 10),
                            PrimaryButton(
                              label: 'Coba Lagi',
                              fullWidth: false,
                              onPressed: _loadReviews,
                            ),
                          ],
                        ),
                      );
                    }
                    final reviews = [...(snap.data ?? const <ReviewModel>[])]
                      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
                    if (reviews.isEmpty) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Center(
                          child: Text(
                            'Belum ada ulasan. Jadilah yang pertama!',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.muted),
                          ),
                        ),
                      );
                    }
                    final latestFive = reviews.take(5).toList();
                    return Column(
                      children: [
                        ...latestFive.map(
                          (r) => PlaceReviewCard(
                            key: ValueKey(r.id),
                            review: r,
                            onReport: () => _showReportDialog(
                              title: 'Laporkan Ulasan',
                              hint: 'Alasan: spam, kata kasar, tidak pantas...',
                              onSubmit: (reason) => _reviewSvc.reportReview(r.id, reason),
                              successMessage: 'Laporan ulasan terkirim',
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.brownDark,
                              side: const BorderSide(color: AppColors.border),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            onPressed: () async {
                              final changed = await Navigator.of(context).push<bool>(
                                MaterialPageRoute(
                                  builder: (_) => PlaceReviewsScreen(
                                    placeId: widget.place.id,
                                    placeName: widget.place.name,
                                    ratingAvg: widget.place.ratingAvg,
                                    ratingCount: widget.place.ratingCount,
                                  ),
                                ),
                              );
                              if (changed == true) {
                                _onReviewSubmitted();
                              }
                            },
                            icon: const Icon(Icons.forum_outlined, size: 18),
                            label: const Text(
                              'Lihat semua ulasan',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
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
