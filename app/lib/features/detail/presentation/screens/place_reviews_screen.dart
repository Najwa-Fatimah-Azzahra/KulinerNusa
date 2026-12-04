import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../../review/data/review_service.dart';
import '../../../review/domain/review_model.dart';
import '../widgets/place_review_card.dart';

/// Halaman daftar semua ulasan tempat dengan scroll dan muat bertahap.
class PlaceReviewsScreen extends ConsumerStatefulWidget {
  final String placeId;
  final String placeName;
  final double ratingAvg;
  final int ratingCount;

  const PlaceReviewsScreen({
    super.key,
    required this.placeId,
    required this.placeName,
    required this.ratingAvg,
    required this.ratingCount,
  });

  @override
  ConsumerState<PlaceReviewsScreen> createState() => _PlaceReviewsScreenState();
}

class _PlaceReviewsScreenState extends ConsumerState<PlaceReviewsScreen> {
  static const int _pageSize = 10;

  final _reviewSvc = ReviewService();
  final _scrollCtrl = ScrollController();

  List<ReviewModel> _allReviews = [];
  int _visibleCount = _pageSize;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _error;
  bool _hasSubmittedReview = false;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
    _loadReviews();
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadReviews() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final list = await _reviewSvc.getReviews(widget.placeId);
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      if (!mounted) return;
      setState(() {
        _allReviews = list;
        _visibleCount = list.length < _pageSize ? list.length : _pageSize;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal memuat ulasan. Periksa koneksi Anda.';
        _isLoading = false;
      });
    }
  }

  void _onScroll() {
    if (_isLoadingMore || _visibleCount >= _allReviews.length) return;
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 160) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    setState(() => _isLoadingMore = true);
    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (!mounted) return;
    setState(() {
      final next = _visibleCount + _pageSize;
      _visibleCount = next > _allReviews.length ? _allReviews.length : next;
      _isLoadingMore = false;
    });
  }

  Future<void> _openWriteReview() async {
    final result = await context.push<bool>(
      '/review/${widget.placeId}',
      extra: widget.placeName,
    );
    if (result == true) {
      _hasSubmittedReview = true;
      await _loadReviews();
    }
  }

  void _showReportDialog(ReviewModel review) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Laporkan Ulasan'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            hintText: 'Alasan: spam, kata kasar, tidak pantas...',
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              final reason = ctrl.text.trim();
              if (reason.isEmpty) return;
              Navigator.pop(ctx);
              try {
                await _reviewSvc.reportReview(review.id, reason);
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

  @override
  Widget build(BuildContext context) {
    final isAuthenticated = ref.watch(authControllerProvider).isAuthenticated;
    final visibleReviews = _allReviews.take(_visibleCount).toList();
    final hasMore = _visibleCount < _allReviews.length;

    final displayAvg = _allReviews.isNotEmpty && _hasSubmittedReview
        ? _allReviews.fold<int>(0, (sum, r) => sum + r.rating) /
            _allReviews.length
        : widget.ratingAvg;
    final displayCount =
        _hasSubmittedReview ? _allReviews.length : widget.ratingCount;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.of(context).pop(_hasSubmittedReview);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.ink,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(_hasSubmittedReview),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Semua Ulasan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              Text(
                widget.placeName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.muted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        body: RefreshIndicator(
          onRefresh: _loadReviews,
          color: AppColors.brownDark,
          child: ListView(
            controller: _scrollCtrl,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              displayAvg.toStringAsFixed(1),
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: AppColors.ink,
                                height: 1,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Padding(
                              padding: EdgeInsets.only(bottom: 3),
                              child: Text(
                                '/ 5',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.muted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ReviewStarRow(rating: displayAvg, size: 18),
                        const SizedBox(height: 4),
                        Text(
                          '$displayCount ulasan',
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    if (isAuthenticated)
                      AccentButton(
                        label: 'Tulis Ulasan',
                        icon: Icons.rate_review_outlined,
                        fullWidth: false,
                        onPressed: _openWriteReview,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (_isLoading)
                const PlaceReviewSkeletonList(count: 4)
              else if (_error != null)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: AppColors.danger,
                        size: 36,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.muted),
                      ),
                      const SizedBox(height: 12),
                      PrimaryButton(
                        label: 'Coba Lagi',
                        fullWidth: false,
                        onPressed: _loadReviews,
                      ),
                    ],
                  ),
                )
              else if (_allReviews.isEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 28,
                    horizontal: 16,
                  ),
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
                )
              else ...[
                ...visibleReviews.map(
                  (r) => PlaceReviewCard(
                    review: r,
                    onReport: () => _showReportDialog(r),
                  ),
                ),
                if (_isLoadingMore)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                else if (hasMore)
                  Center(
                    child: TextButton(
                      onPressed: _loadMore,
                      child: const Text('Muat lebih banyak'),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
