import '../../domain/user_model.dart';

/// Status siklus hidup operasi auth.
enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthState {
  final AuthStatus status;
  final UserModel? user;

  /// Error umum (login / logout / network).
  final String? error;

  /// Error khusus field email (mis. EMAIL_TAKEN).
  final String? emailError;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.error,
    this.emailError,
  });

  bool get isLoading => status == AuthStatus.loading;
  bool get isAuthenticated => status == AuthStatus.authenticated;

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    String? error,
    String? emailError,
    bool clearErrors = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      error: clearErrors ? null : error ?? this.error,
      emailError: clearErrors ? null : emailError ?? this.emailError,
    );
  }
}

