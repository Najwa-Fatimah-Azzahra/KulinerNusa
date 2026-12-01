import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../providers/home_providers.dart';
import '../widgets/home_place_cards.dart';
import '../widgets/weather_context_banner.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final contextAsync = ref.watch(homeContextProvider);
    final recsAsync = ref.watch(homeRecommendationsProvider);
    final nearbyAsync = ref.watch(homeNearbyPlacesProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Image.asset('assets/images/logo.jpg', height: 40, fit: BoxFit.contain),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border),
            tooltip: 'Favorit Saya',
            onPressed: () => context.push('/favorites'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(homeContextProvider);
          ref.invalidate(homeRecommendationsProvider);
          ref.invalidate(homeNearbyPlacesProvider);
        },
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          children: [
            if (user?.role == 'ADMIN') ...[
              InkWell(
                onTap: () => context.push('/admin'),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: scheme.primary),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.shield_outlined, color: scheme.primary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Mode Admin Aktif • Buka Dashboard Admin',
                          style: TextStyle(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Icon(Icons.chevron_right, color: scheme.primary, size: 18),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            contextAsync.when(
              loading: () => Container(
                height: 70,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ),
              error: (_, __) => const SizedBox.shrink(),
              data: (ctx) => WeatherContextBanner(contextModel: ctx),
            ),
            const SizedBox(height: 20),
            Text(
              'Rekomendasi Untukmu ✨',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            recsAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Gagal memuat rekomendasi: $e', style: const TextStyle(fontSize: 12)),
                ),
              ),
              data: (recs) {
                if (recs.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Belum ada rekomendasi yang sesuai'),
                    ),
                  );
                }
                return Column(
                  children: recs.map((rec) => HomeRecommendationCard(item: rec)).toList(),
                );
              },
            ),
            const SizedBox(height: 24),
            Text(
              'Dekat Kamu 📍',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            nearbyAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
              data: (nearby) {
                if (nearby.isEmpty) return const SizedBox.shrink();
                return SizedBox(
                  height: 140,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: nearby.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (ctx, i) => HomeNearbyCard(place: nearby[i]),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (idx) {
          switch (idx) {
            case 0:
              break;
            case 1:
              context.push('/explore');
              break;
            case 2:
              context.push('/what-to-eat');
              break;
            case 3:
              context.push('/profile');
              break;
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.map_outlined), selectedIcon: Icon(Icons.map), label: 'Jelajah'),
          NavigationDestination(icon: Icon(Icons.lunch_dining_outlined), selectedIcon: Icon(Icons.lunch_dining), label: 'Makan Apa'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}
