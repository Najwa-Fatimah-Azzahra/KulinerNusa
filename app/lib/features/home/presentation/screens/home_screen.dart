import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_chips.dart';
import '../../../../core/widgets/app_feedback_widgets.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../providers/home_providers.dart';
import '../widgets/home_place_cards.dart';
import '../widgets/location_picker_sheet.dart';
import '../widgets/weather_context_banner.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _selectedType = 'all';

  @override
  Widget build(BuildContext context) {
    final userName = ref.watch(authControllerProvider.select((s) => s.user?.name));
    final userRole = ref.watch(authControllerProvider.select((s) => s.user?.role));
    final locationLabel = ref.watch(homeLocationLabelProvider).valueOrNull ?? 'Surabaya';
    final contextGreeting = ref.watch(homeContextProvider.select((s) => s.valueOrNull?.greeting));
    final recsAsync = ref.watch(homeRecommendationsProvider);

    final greetingName = userName?.split(' ').first ?? 'Kuliner';
    final greeting = contextGreeting ?? 'Halo, $greetingName';

    final filtered = recsAsync.whenOrNull(
      data: (recs) => _selectedType == 'all'
          ? recs
          : recs.where((r) => r.place.type == _selectedType).toList(),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(homeContextProvider);
          ref.invalidate(homeRecommendationsProvider);
          ref.invalidate(homeNearbyPlacesProvider);
        },
        child: CustomScrollView(
          scrollCacheExtent: const ScrollCacheExtent.pixels(600),
          slivers: [
            SliverToBoxAdapter(
              child: AppHeader.home(
                locationText: locationLabel,
                greeting: greeting,
                onLocationTap: () => showHomeLocationPicker(context, ref),
                onSearchTap: () => context.push('/explore'),
                trailing: IconButton(
                  icon: const Icon(Icons.favorite_border, color: AppColors.cream),
                  tooltip: 'Favorit Saya',
                  onPressed: () => context.push('/favorites'),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (userRole == 'ADMIN') ...[
                      InkWell(
                        onTap: () async {
                          await context.push('/admin');
                          ref.invalidate(homeRecommendationsProvider);
                          ref.invalidate(homeNearbyPlacesProvider);
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.cream,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.shield_outlined, color: AppColors.brown, size: 20),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Mode Admin Aktif · Buka Dashboard Admin',
                                  style: TextStyle(color: AppColors.brownDark, fontWeight: FontWeight.w600, fontSize: 13),
                                ),
                              ),
                              Icon(Icons.chevron_right, color: AppColors.brown, size: 18),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    const _HomeWeatherBannerSection(),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          AppChip(label: 'Semua', selected: _selectedType == 'all', onSelected: (_) => setState(() => _selectedType = 'all')),
                          const SizedBox(width: 8),
                          AppChip(label: 'Makanan Berat', selected: _selectedType == 'makanan_berat', onSelected: (_) => setState(() => _selectedType = 'makanan_berat')),
                          const SizedBox(width: 8),
                          AppChip(label: 'Camilan', selected: _selectedType == 'camilan', onSelected: (_) => setState(() => _selectedType = 'camilan')),
                          const SizedBox(width: 8),
                          AppChip(label: 'Minuman', selected: _selectedType == 'minuman', onSelected: (_) => setState(() => _selectedType = 'minuman')),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Rekomendasi untukmu',
                          style: TextStyle(color: AppColors.ink, fontSize: 17, fontWeight: FontWeight.w800),
                        ),
                        TextButton(
                          onPressed: () => context.push('/explore'),
                          child: const Text(
                            'Lihat semua',
                            style: TextStyle(color: AppColors.orangeText, fontWeight: FontWeight.w600, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                  ],
                ),
              ),
            ),
            if (recsAsync.isLoading)
              const SliverToBoxAdapter(
                child: Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator())),
              )
            else if (recsAsync.hasError)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Gagal memuat rekomendasi: ${recsAsync.error}', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                ),
              )
            else if (filtered == null || filtered.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: Text('Belum ada rekomendasi yang sesuai', style: TextStyle(color: AppColors.muted))),
                ),
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(
                  child: HomeFeaturedCard(key: ValueKey(filtered.first.place.id), item: filtered.first),
                ),
              ),
              if (filtered.length > 1)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList.builder(
                    itemCount: filtered.length - 1,
                    itemBuilder: (_, idx) {
                      final rec = filtered[idx + 1];
                      return HomeRecommendationTile(
                        key: ValueKey(rec.place.id),
                        item: rec,
                      );
                    },
                  ),
                ),
            ],
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 20, 16, 24),
              sliver: SliverToBoxAdapter(child: _HomeNearbySection()),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 0,
        items: const [
          AppBottomNavItem(label: 'Beranda', icon: Icons.home_outlined, activeIcon: Icons.home),
          AppBottomNavItem(label: 'Jelajah', icon: Icons.map_outlined, activeIcon: Icons.map),
          AppBottomNavItem(label: 'Makan Apa', icon: Icons.restaurant_outlined, activeIcon: Icons.restaurant),
          AppBottomNavItem(label: 'Profil', icon: Icons.person_outline, activeIcon: Icons.person),
        ],
        onTap: (idx) {
          switch (idx) {
            case 1:
              context.push('/explore');
            case 2:
              context.push('/what-to-eat');
            case 3:
              context.push('/profile');
          }
        },
      ),
    );
  }
}

class _HomeWeatherBannerSection extends ConsumerWidget {
  const _HomeWeatherBannerSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contextAsync = ref.watch(homeContextProvider);
    return contextAsync.when(
      loading: () => const SizedBox(
        height: 76,
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (ctx) => WeatherContextBanner(contextModel: ctx),
    );
  }
}

class _HomeNearbySection extends ConsumerWidget {
  const _HomeNearbySection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nearbyAsync = ref.watch(homeNearbyPlacesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Dekat kamu',
          style: TextStyle(color: AppColors.ink, fontSize: 17, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        nearbyAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
          data: (nearby) {
            if (nearby.isEmpty) return const SizedBox.shrink();
            return SizedBox(
              height: 132,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                scrollCacheExtent: const ScrollCacheExtent.pixels(400),
                itemCount: nearby.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (ctx, i) => HomeNearbyCard(
                  key: ValueKey(nearby[i].id),
                  place: nearby[i],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
