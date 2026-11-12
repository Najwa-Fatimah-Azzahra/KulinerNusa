import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/auth_controller.dart';
import '../features/auth/auth_state.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/health/splash_screen.dart';
import '../features/home/home_screen.dart';

/// GoRouter dibuat sekali. Redirect dipicu ulang lewat [_AuthListenable]
/// setiap kali [authControllerProvider] berubah.
final routerProvider = Provider<GoRouter>((ref) {
  final listenable = _AuthListenable(ref);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: listenable,
    redirect: (context, state) {
      final authState = ref.read(authControllerProvider);
      final status = authState.status;

      // Masih cold-start → tunggu di splash
      if (status == AuthStatus.initial || status == AuthStatus.loading) {
        return state.matchedLocation == '/' ? null : '/';
      }

      final loggedIn = status == AuthStatus.authenticated;
      final loc = state.matchedLocation;
      final onAuthPage = loc == '/login' || loc == '/register';

      // Belum login & bukan halaman auth → paksa /login
      if (!loggedIn && !onAuthPage && loc != '/') return '/login';

      // Sudah login tapi di splash/auth → langsung /home
      if (loggedIn && (onAuthPage || loc == '/')) return '/home';

      return null; // tidak redirect
    },
    routes: [
      GoRoute(
        path: '/',
        name: 'splash',
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (_, __) => const HomeScreen(),
      ),
      // TODO (Fitur 03): /onboarding
      // TODO (Fitur 04–08): /explore, /what-to-eat, /place/:id
      // TODO (Fitur 10): /review/:placeId
      // TODO (Fitur 11): /taste-profile
      // TODO (Fitur 12): /admin
    ],
  );
});

/// Mengubah perubahan Riverpod [authControllerProvider] menjadi
/// [Listenable] yang bisa dibaca GoRouter untuk memicu redirect ulang.
class _AuthListenable extends ChangeNotifier {
  _AuthListenable(Ref ref) {
    ref.listen<AuthState>(
      authControllerProvider,
      (_, __) => notifyListeners(),
    );
  }
}
