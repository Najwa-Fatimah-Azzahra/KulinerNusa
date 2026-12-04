import 'package:flutter/material.dart';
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
    final user = ref.watch(authControllerProvider).user;
    final locationLabel = ref.watch(homeLocationLabelProvider).valueOrNull ?? 'Surabaya';
    final contextAsync = ref.watch(homeContextProvider);
    final recsAsync = ref.watch(homeRecommendationsProvider);
    final nearbyAsync = ref.watch(homeNearbyPlacesProvider);

    final greetingName = user?.name.split(' ').first ?? 'Kuliner';
    final greeting = contextAsync.valueOrNull?.greeting ?? 'Halo, $greetingName';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(homeContextProvider);
          ref.invalidate(homeRecommendationsProvider);
          ref.invalidate(homeNearbyPlacesProvider);
        },
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            AppHeader.home(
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
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (user?.role == 'ADMIN') ...[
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
                  contextAsync.when(
                    loading: () => const SizedBox(height: 76, child: Center(child: CircularProgressIndicator(strokeWidth: 2))),
                    error: (_, __) => const SizedBox.shrink(),
                    data: (ctx) => WeatherContextBanner(contextModel: ctx),
                  ),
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
                  recsAsync.when(
                    loading: () => const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator())),
                    error: (e, _) => Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text('Gagal memuat rekomendasi: $e', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                    ),
                    data: (recs) {
                      final filtered = _selectedType == 'all'
                          ? recs
                          : recs.where((r) => r.place.type == _selectedType).toList();
                      if (filtered.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: Text('Belum ada rekomendasi yang sesuai', style: TextStyle(color: AppColors.muted))),
                        );
                      }
                      return Column(
                        children: [
                          HomeFeaturedCard(item: filtered.first),
                          ...filtered.skip(1).map((rec) => HomeRecommendationTile(item: rec)),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 20),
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
                          itemCount: nearby.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 12),
                          itemBuilder: (ctx, i) => HomeNearbyCard(place: nearby[i]),
                        ),
                      );
                    },
                  ),
                ],
              ),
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
