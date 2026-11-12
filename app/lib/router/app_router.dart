import 'package:go_router/go_router.dart';
import '../features/health/splash_screen.dart';

/// Router KulinerNusa — go_router.
/// Rute lengkap ditambahkan setiap fitur baru dikerjakan.
final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'splash',
      builder: (context, state) => const SplashScreen(),
    ),
    // TODO (Fitur 02): /login, /register
    // TODO (Fitur 03): /onboarding
    // TODO (Fitur 04-08): /home, /explore, /what-to-eat, /place/:id
    // TODO (Fitur 10): /review/:placeId
    // TODO (Fitur 11): /taste-profile
    // TODO (Fitur 12): /admin
  ],
);

