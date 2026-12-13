import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/config/api_config.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../providers/health_provider.dart';
import '../../data/health_service.dart';

/// Layar Splash — memanggil GET /api/v1/health saat dibuka.
/// Menampilkan status berhasil / gagal + tombol Coba Lagi.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final healthAsync = ref.watch(healthCheckProvider);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: scheme.primary,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Logo KulinerNusa ───────────────────────────
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.22),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.18),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(26),
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 120,
                      height: 120,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Kuliner lokal, rekomendasi cerdas.',
                  style: text.bodyLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),

                // ── Status Koneksi ────────────────────────────────
                healthAsync.when(
                  loading: () => _buildLoading(scheme),
                  data: (result) => _buildResult(context, ref, result, scheme, text),
                  error: (e, _) => _buildError(
                    context, ref,
                    'Error tidak terduga: $e',
                    scheme, text,
                  ),
                ),

                const SizedBox(height: 24),
                Text(
                  'API: $kApiBaseUrl',
                  style: text.labelSmall?.copyWith(
                    color: scheme.onPrimary.withAlpha(140),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoading(ColorScheme scheme) {
    return Column(
      children: [
        CircularProgressIndicator(color: scheme.onPrimary),
        const SizedBox(height: 12),
        Text('Memeriksa koneksi server…',
            style: TextStyle(color: scheme.onPrimary)),
      ],
    );
  }

  Widget _buildResult(
    BuildContext context,
    WidgetRef ref,
    HealthResult result,
    ColorScheme scheme,
    TextTheme text,
  ) {
    if (result.status == HealthStatus.ok) {
      // Otomatis pindah ke login/home setelah 1.5 detik
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (context.mounted) {
            final auth = ref.read(authControllerProvider);
            if (auth.isAuthenticated) {
              context.go('/home');
            } else {
              context.go('/login');
            }
          }
        });
      });

      return Column(
        children: [
          Icon(Icons.check_circle_rounded,
              size: 48, color: scheme.onPrimary),
          const SizedBox(height: 8),
          Text('Server aktif ✓',
              style: text.titleMedium?.copyWith(
                  color: scheme.onPrimary, fontWeight: FontWeight.bold)),
          if (result.serverTime != null) ...[
            const SizedBox(height: 4),
            Text(
              'Waktu server: ${result.serverTime}',
              style: text.bodySmall?.copyWith(
                  color: scheme.onPrimary.withAlpha(200)),
              textAlign: TextAlign.center,
            ),
          ],
          if (result.version != null) ...[
            Text('v${result.version}',
                style: text.labelSmall?.copyWith(
                    color: scheme.onPrimary.withAlpha(180))),
          ],
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              final auth = ref.read(authControllerProvider);
              if (auth.isAuthenticated) {
                context.go('/home');
              } else {
                context.go('/login');
              }
            },
            icon: const Icon(Icons.arrow_forward_rounded),
            label: const Text('Mulai / Masuk'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: scheme.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      );
    } else {
      return _buildError(context, ref, result.errorMessage ?? 'Koneksi gagal', scheme, text);
    }
  }

  Widget _buildError(
    BuildContext context,
    WidgetRef ref,
    String message,
    ColorScheme scheme,
    TextTheme text,
  ) {
    return Column(
      children: [
        Icon(Icons.cloud_off_rounded, size: 48, color: scheme.errorContainer),
        const SizedBox(height: 8),
        Text('Tidak dapat terhubung',
            style: text.titleMedium?.copyWith(
                color: scheme.onPrimary, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(
          message,
          style: text.bodySmall?.copyWith(
              color: scheme.onPrimary.withAlpha(200)),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () => ref.invalidate(healthCheckProvider),
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Coba Lagi'),
          style: OutlinedButton.styleFrom(
            foregroundColor: scheme.onPrimary,
            side: BorderSide(color: scheme.onPrimary),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ],
    );
  }
}

