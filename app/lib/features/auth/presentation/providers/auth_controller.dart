import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/user_model.dart';
import '../../data/auth_service.dart';
import 'auth_state.dart';
// AuthTokens is defined in auth_service.dart (public class)

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>(
  (ref) => AuthController(AuthService()),
);

class AuthController extends StateNotifier<AuthState> {
  final AuthService _service;

  AuthController(this._service) : super(const AuthState()) {
    _tryRestoreSession();
  }

  // ── Restore session saat app pertama dibuka ───────────────────────
    Future<void> _tryRestoreSession() async {
    try {
      final token = await TokenStorage.instance.getAccessToken();
      if (token == null) {
        if (mounted) state = state.copyWith(status: AuthStatus.unauthenticated);
        return;
      }
      final user = await _service.getMe().timeout(const Duration(seconds: 8));
      if (mounted) {
        state = state.copyWith(status: AuthStatus.authenticated, user: user);
      }
    } catch (_) {
      try {
        await TokenStorage.instance.clearTokens();
      } catch (_) {}
      if (mounted) state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  // ── Register ──────────────────────────────────────────────────────
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, clearErrors: true);
    try {
      final result = await _service.register(
          name: name, email: email, password: password);
      await TokenStorage.instance.saveTokens(
        accessToken: result.accessToken,
        refreshToken: result.refreshToken,
      );
      state = state.copyWith(
          status: AuthStatus.authenticated, user: result.user);
    } on DioException catch (e) {
      _handleDioError(e);
    } catch (e) {
      state = state.copyWith(
          status: AuthStatus.error, error: e.toString());
    }
  }

  // ── Login ─────────────────────────────────────────────────────────
  Future<void> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, clearErrors: true);
    try {
      final result =
          await _service.login(email: email, password: password);
      await TokenStorage.instance.saveTokens(
        accessToken: result.accessToken,
        refreshToken: result.refreshToken,
      );
      state = state.copyWith(
          status: AuthStatus.authenticated, user: result.user);
    } on DioException catch (e) {
      _handleDioError(e);
    } catch (e) {
      state = state.copyWith(
          status: AuthStatus.error, error: e.toString());
    }
  }

  // ── Update User Local State ──────────────────────────────────────
  void updateUser(UserModel updated) {
    state = state.copyWith(user: updated);
  }

  // ── Logout ────────────────────────────────────────────────────────
  Future<void> logout() async {
    final refreshToken = await TokenStorage.instance.getRefreshToken();
    if (refreshToken != null) {
      try {
        await _service.logout(refreshToken);
      } catch (_) {
        // Lanjutkan logout lokal meski request gagal
      }
    }
    await TokenStorage.instance.clearTokens();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  // ── Error handler ────────────────────────────────────────────────
  void _handleDioError(DioException e) {
    final body = e.response?.data;
    String? apiCode;
    String? apiMessage;

    if (body is Map<String, dynamic>) {
      final err = body['error'];
      if (err is Map<String, dynamic>) {
        apiCode = err['code'] as String?;
        apiMessage = err['message'] as String?;
      }
    }

    if (apiCode == 'EMAIL_TAKEN') {
      state = state.copyWith(
        status: AuthStatus.error,
        emailError: apiMessage ?? 'Email sudah terdaftar.',
      );
    } else if (apiCode == 'INVALID_CREDENTIALS') {
      state = state.copyWith(
        status: AuthStatus.error,
        error: 'Email atau password salah.',
      );
    } else {
      final msg = apiMessage ??
          e.message ??
          'Terjadi kesalahan. Periksa koneksi internet.';
      state = state.copyWith(status: AuthStatus.error, error: msg);
    }
  }

  void clearErrors() =>
      state = state.copyWith(clearErrors: true);
}
