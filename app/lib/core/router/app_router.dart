import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/providers/auth_controller.dart';
import '../../features/auth/presentation/providers/auth_state.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/health/presentation/screens/splash_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/onboarding/presentation/providers/onboarding_controller.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/taste_profile_screen.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../../features/explore/presentation/screens/explore_screen.dart';
import '../../features/detail/presentation/screens/place_detail_screen.dart';
import '../../features/detail/presentation/screens/favorites_screen.dart';
import '../../features/detail/presentation/screens/history_screen.dart';
import '../../features/recommendation/presentation/screens/what_to_eat_screen.dart';
import '../../features/review/presentation/screens/review_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final listenable = _AuthListenable(ref);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: listenable,
    redirect: (context, state) {
      final status = ref.read(authControllerProvider).status;
      final loc = state.matchedLocation;

      // Masih cold-start: tunggu di splash
      if (status == AuthStatus.initial || status == AuthStatus.loading) {
        return loc == '/' ? null : '/';
      }

      final loggedIn = status == AuthStatus.authenticated;
      final onAuthPage = loc == '/login' || loc == '/register';

      // Belum login dan bukan halaman auth: paksa /login
      if (!loggedIn && !onAuthPage && loc != '/') return '/login';
      if (!loggedIn) return null;

      // Khusus role ADMIN: langsung masuk dan hanya akses /admin
      final user = ref.read(authControllerProvider).user;
      if (user?.role == 'ADMIN') {
        if (loc != '/admin') return '/admin';
        return null;
      }

      // Sudah login: cek flag onboarding
      final onb = ref.read(onboardingDoneProvider);
      if (onb.isLoading) return null; // router dievaluasi ulang saat selesai dibaca
      final done = onb.valueOrNull ?? false;

      if (!done) return loc == '/onboarding' ? null : '/onboarding';
      if (onAuthPage || loc == '/') return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/', name: 'splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login', name: 'login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', name: 'register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/onboarding', name: 'onboarding', builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: '/home', name: 'home', builder: (_, __) => const HomeScreen()),
      GoRoute(path: '/profile', name: 'profile', builder: (_, __) => const ProfileScreen()),
      GoRoute(path: '/explore', name: 'explore', builder: (_, __) => const ExploreScreen()),
      GoRoute(
        path: '/places/:id',
        name: 'place-detail',
        builder: (_, state) => PlaceDetailScreen(placeId: state.pathParameters['id']!),
      ),
      GoRoute(path: '/favorites', name: 'favorites', builder: (_, __) => const FavoritesScreen()),
      GoRoute(path: '/history', name: 'history', builder: (_, __) => const HistoryScreen()),
      GoRoute(path: '/what-to-eat', name: 'what-to-eat', builder: (_, __) => const WhatToEatScreen()),
      GoRoute(
        path: '/review/:id',
        name: 'review',
        builder: (_, state) {
          final placeId = state.pathParameters['id']!;
          final placeName = (state.extra as String?) ?? 'Ulasan Tempat';
          return ReviewScreen(placeId: placeId, placeName: placeName);
        },
      ),
      GoRoute(path: '/taste-profile', name: 'taste-profile', builder: (_, __) => const TasteProfileScreen()),
      GoRoute(path: '/admin', name: 'admin', builder: (_, __) => const AdminDashboardScreen()),
      // TODO (Fitur 04-08): /explore, /what-to-eat, /place/:id
      // TODO (Fitur 10): /review/:placeId
      // TODO (Fitur 11): /taste-profile
      // TODO (Fitur 12): /admin
    ],
  );
});

class _AuthListenable extends ChangeNotifier {
  _AuthListenable(Ref ref) {
    ref.listen<AuthState>(authControllerProvider, (_, __) => notifyListeners());
    ref.listen<AsyncValue<bool>>(onboardingDoneProvider, (_, __) => notifyListeners());
  }
}