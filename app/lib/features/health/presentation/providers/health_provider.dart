import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/health_service.dart';

/// Provider untuk service health check.
final healthServiceProvider = Provider<HealthService>((ref) => HealthService());

/// FutureProvider: memanggil GET /api/v1/health.
/// Untuk memicu ulang, panggil ref.invalidate(healthCheckProvider).
final healthCheckProvider = FutureProvider<HealthResult>((ref) async {
  final service = ref.watch(healthServiceProvider);
  return service.check();
});

