import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/notification_service.dart';
import '../../models/context_model.dart';
import '../../models/place_model.dart';
import '../../models/recommendation_model.dart';
import '../auth/auth_controller.dart';
import '../onboarding/onboarding_service.dart';
import '../recommendation/what_to_eat_screen.dart';

final demoModeProvider = StateProvider<String>((_) => 'REALTIME');

final homeContextProvider = FutureProvider.autoDispose<ContextModel>((ref) async {
  final mode = ref.watch(demoModeProvider);
  final prefs = await SharedPreferences.getInstance();
  final lat = prefs.getDouble('last_lat') ?? kDefaultLat;
  final lng = prefs.getDouble('last_lng') ?? kDefaultLng;

  String? demoCondition;
  int? demoHour;

  if (mode == 'RAIN') {
    demoCondition = 'RAIN';
    demoHour = 12;
  } else if (mode == 'HOT') {
    demoCondition = 'HOT';
    demoHour = 15;
  } else if (mode == 'NIGHT') {
    demoCondition = 'CLEAR';
    demoHour = 19;
  }

  final svc = ref.read(recommendationServiceProvider);
  return svc.fetchContext(
    lat: lat,
    lng: lng,
    demoCondition: demoCondition,
    demoHour: demoHour,
  );
});

final homeRecommendationsProvider =
    FutureProvider.autoDispose<List<RecommendationModel>>((ref) async {
  final mode = ref.watch(demoModeProvider);
  final prefs = await SharedPreferences.getInstance();
  final lat = prefs.getDouble('last_lat') ?? kDefaultLat;
  final lng = prefs.getDouble('last_lng') ?? kDefaultLng;

  String? demoCondition;
  int? demoHour;

  if (mode == 'RAIN') {
    demoCondition = 'RAIN';
    demoHour = 12;
  } else if (mode == 'HOT') {
    demoCondition = 'HOT';
    demoHour = 15;
  } else if (mode == 'NIGHT') {
    demoCondition = 'CLEAR';
    demoHour = 19;
  }

  final svc = ref.read(recommendationServiceProvider);
  final recs = await svc.fetchRecommendations(
    lat: lat,
    lng: lng,
    limit: 6,
    demoCondition: demoCondition,
    demoHour: demoHour,
  );
  if (recs.isNotEmpty) {
    NotificationService.instance.saveLastRecommendation(recs.first.place.name, recs.first.place.city);
  }
  return recs;
});

final homeNearbyPlacesProvider =
    FutureProvider.autoDispose<List<PlaceModel>>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  final lat = prefs.getDouble('last_lat') ?? kDefaultLat;
  final lng = prefs.getDouble('last_lng') ?? kDefaultLng;

  final svc = ref.read(recommendationServiceProvider);
  return svc.fetchNearbyPlaces(lat: lat, lng: lng, limit: 5);
});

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
          PopupMenuButton<String>(
            icon: const Icon(Icons.tune_outlined, size: 20),
            tooltip: 'Mode Simulasi',
            onSelected: (mode) => ref.read(demoModeProvider.notifier).state = mode,
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'REALTIME', child: Text('⚡ Cuaca Asli')),
              const PopupMenuItem(value: 'RAIN', child: Text('🌧️ Simulasi Hujan')),
              const PopupMenuItem(value: 'HOT', child: Text('☀️ Simulasi Panas')),
              const PopupMenuItem(value: 'NIGHT', child: Text('🌙 Simulasi Malam')),
            ],
          ),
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

            // ── Banner Khusus Admin ────────────────────────────────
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

            // ── Header Konteks Cuaca & Waktu (Fitur 09) ─────────────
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
              data: (ctx) => _buildContextHeader(context, ctx),
            ),
            const SizedBox(height: 16),

            // ── Banner 'Makan Apa Hari Ini?' (compact, sesuai mockup) ────
            const SizedBox(height: 4),

            // ── Bagian: Rekomendasi Untukmu ─────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Rekomendasi Untukmu ✨',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () => context.push('/explore'),
                  child: const Text('Lihat Peta'),
                ),
              ],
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
                  children: recs.map((rec) => _buildRecommendationItem(context, rec)).toList(),
                );
              },
            ),

            const SizedBox(height: 24),

            // ── Bagian: Dekat Lokasimu ──────────────────────────────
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
                    itemBuilder: (ctx, i) {
                      final place = nearby[i];
                      return _buildNearbyCard(context, place);
                    },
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
              break; // Sudah di Beranda
            case 1:
              context.push('/explore');
              break;
            case 2:
              context.push('/what-to-eat');
              break;
            case 3:
              context.push('/favorites');
              break;
            case 4:
              context.push('/profile');
              break;
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.map_outlined), selectedIcon: Icon(Icons.map), label: 'Jelajah'),
          NavigationDestination(icon: Icon(Icons.lunch_dining_outlined), selectedIcon: Icon(Icons.lunch_dining), label: 'Makan Apa'),
          NavigationDestination(icon: Icon(Icons.favorite_outline), selectedIcon: Icon(Icons.favorite), label: 'Favorit'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }

  Widget _buildContextHeader(
    BuildContext context,
    ContextModel ctx,
  ) {
    final w = ctx.weather;

    final IconData weatherIcon = switch (w.condition) {
      'RAIN' => Icons.thunderstorm,
      'HOT' => Icons.wb_sunny,
      'CLOUDY' => Icons.cloud,
      _ => Icons.wb_sunny_outlined,
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFC84825), // Terracotta hangat sesuai Mockup 5
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFC84825).withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(weatherIcon, color: Colors.white, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${w.description.isNotEmpty ? w.description : 'Cerah'}, ${w.temp}°C — ${ctx.greeting}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Rekomendasi untuk kamu sekarang',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (w.isFallback)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('Offline', style: TextStyle(fontSize: 10, color: Colors.white)),
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildRecommendationItem(BuildContext context, RecommendationModel item) {
    final place = item.place;
    const greenAccent = Color(0xFF2E6B4D);
    const greenLight = Color(0xFFE8F5EE);

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/places/${place.id}'),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Thumbnail gambar / icon fallback ──────────────
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: place.photoUrls.isNotEmpty
                        ? Image.network(
                            place.photoUrls.first,
                            width: 72,
                            height: 72,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _placeholderIcon(),
                          )
                        : _placeholderIcon(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          place.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            if (place.distanceFormatted.isNotEmpty) ...[
                              Text(place.distanceFormatted, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                              if (item.travelTimeFormatted.isNotEmpty) ...[
                                const Text(' • ', style: TextStyle(color: Colors.grey)),
                                Text(
                                  item.travelTimeFormatted,
                                  style: const TextStyle(fontSize: 12, color: Color(0xFFC84825), fontWeight: FontWeight.bold),
                                ),
                              ],
                              const Text(' • ', style: TextStyle(color: Colors.grey)),
                            ],
                            Text(
                              place.isOpen ? 'Buka' : 'Tutup',
                              style: TextStyle(
                                fontSize: 12,
                                color: place.isOpen ? greenAccent : Colors.grey,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          place.priceRangeFormatted,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (item.explanation.isNotEmpty) ...[
                const SizedBox(height: 8),
                // ── Hint keterangan: warna hijau ───────────────────
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: greenLight,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: greenAccent.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.eco_outlined, size: 15, color: greenAccent),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          item.explanation,
                          style: const TextStyle(fontSize: 11, color: greenAccent, fontWeight: FontWeight.w500),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholderIcon() {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: const Color(0xFFFBEDDF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.restaurant_menu, color: Color(0xFFC84825), size: 32),
    );
  }

  Widget _buildNearbyCard(BuildContext context, PlaceModel place) {
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: 160,
      child: Card(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => context.push('/places/${place.id}'),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.place, size: 16, color: scheme.primary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        place.distanceFormatted.isNotEmpty ? place.distanceFormatted : place.city,
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                Text(
                  place.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  place.priceRangeFormatted,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
