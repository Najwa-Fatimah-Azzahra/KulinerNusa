import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_controller.dart';
import '../../data/onboarding_prefs.dart';
import '../../data/onboarding_service.dart';

const kBudgetMax = 100000;
const kSpiceLabels = ['Tidak pedas', 'Sedikit', 'Pedas', 'Sangat pedas'];
const kSpiceOptions = ['Tidak', 'Sedang', 'Pedas', 'Sangat'];

/// key dikirim ke backend, label ditampilkan ke user
const kCuisines = <String, String>{
  'rawon': 'Rawon',
  'soto': 'Soto',
  'rujak_cingur': 'Rujak Cingur',
  'lontong_balap': 'Lontong Balap',
  'bakso': 'Bakso',
  'nasi_goreng': 'Nasi Goreng',
  'sate': 'Sate',
  'seafood': 'Seafood',
  'jajanan': 'Jajanan',
  'kopi': 'Kopi & Kafe',
  'dessert': 'Es & Dessert',
};

String rupiah(int v) {
  final s = v.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return 'Rp $b';
}

String _msg(Object e) {
  if (e is DioException) {
    final code = e.response?.statusCode;
    final d = e.response?.data;
    if (d is Map && d['error'] is Map && d['error']['message'] != null) {
      return '${d['error']['message']}${code != null ? ' ($code)' : ''}';
    }
    if (code != null) return 'Server membalas $code: $d';
    final detail = e.message?.trim();
    if (detail != null && detail.isNotEmpty) {
      return 'Gagal terhubung ke server ($detail)';
    }
    return 'Gagal terhubung ke server. Periksa koneksi lalu coba lagi.';
  }
  return 'Kesalahan: $e';
}

// ---------- Flag "sudah onboarding" (dibaca router) ----------

class OnboardingDoneNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final uid = ref.watch(authControllerProvider.select((s) => s.user?.id));
    if (uid == null) return false;
    return isOnboardingDone(uid);
  }

  Future<void> markDone() async {
    final uid = ref.read(authControllerProvider).user?.id;
    if (uid == null) return;
    await markOnboardingDone(uid);
    state = const AsyncData(true);
  }
}

final onboardingDoneProvider =
    AsyncNotifierProvider<OnboardingDoneNotifier, bool>(OnboardingDoneNotifier.new);

// ---------- State form ----------

class OnboardingState {
  final int step;
  final int spiceLevel;
  final Set<String> cuisines;
  final int budgetMin;
  final int budgetMax;
  final bool halalOnly;
  final bool useGps;
  final bool saving;
  final String? error;

  const OnboardingState({
    this.step = 0,
    this.spiceLevel = 1,
    this.cuisines = const <String>{'rawon', 'soto'},
    this.budgetMin = 10000,
    this.budgetMax = 35000,
    this.halalOnly = true,
    this.useGps = true,
    this.saving = false,
    this.error,
  });

  OnboardingState copyWith({
    int? step,
    int? spiceLevel,
    Set<String>? cuisines,
    int? budgetMin,
    int? budgetMax,
    bool? halalOnly,
    bool? useGps,
    bool? saving,
    String? error,
    bool clearError = false,
  }) =>
      OnboardingState(
        step: step ?? this.step,
        spiceLevel: spiceLevel ?? this.spiceLevel,
        cuisines: cuisines ?? this.cuisines,
        budgetMin: budgetMin ?? this.budgetMin,
        budgetMax: budgetMax ?? this.budgetMax,
        halalOnly: halalOnly ?? this.halalOnly,
        useGps: useGps ?? this.useGps,
        saving: saving ?? this.saving,
        error: clearError ? null : (error ?? this.error),
      );
}

final onboardingServiceProvider = Provider<OnboardingService>((_) => OnboardingService());

class OnboardingController extends AutoDisposeNotifier<OnboardingState> {
  @override
  OnboardingState build() => const OnboardingState();

  void setSpice(int v) => state = state.copyWith(spiceLevel: v, clearError: true);
  void setHalal(bool v) => state = state.copyWith(halalOnly: v);
  void setUseGps(bool v) => state = state.copyWith(useGps: v);
  void setBudget(int min, int max) =>
      state = state.copyWith(budgetMin: min, budgetMax: max);

  void toggleCuisine(String key) {
    final next = {...state.cuisines};
    if (!next.remove(key)) {
      if (next.length >= 10) {
        state = state.copyWith(error: 'Maksimal 10 masakan favorit');
        return;
      }
      next.add(key);
    }
    state = state.copyWith(cuisines: next, clearError: true);
  }

  void next() {
    if (state.step == 1 && state.cuisines.isEmpty) {
      state = state.copyWith(error: 'Pilih minimal 1 masakan favorit');
      return;
    }
    state = state.copyWith(step: state.step + 1, clearError: true);
  }

  void back() {
    if (state.step > 0) {
      state = state.copyWith(step: state.step - 1, clearError: true);
    }
  }

  /// Simpan lokasi + preferensi + flag. Return true jika sukses.
  Future<bool> submit({bool? useGps}) async {
    final withGps = useGps ?? state.useGps;
    if (state.cuisines.isEmpty) {
      state = state.copyWith(error: 'Pilih minimal 1 masakan favorit');
      return false;
    }
    state = state.copyWith(saving: true, clearError: true);
    try {
      final svc = ref.read(onboardingServiceProvider);
      final ({double lat, double lng, bool fromGps}) loc = withGps
          ? await svc.requestLocation()
          : (lat: kDefaultLat, lng: kDefaultLng, fromGps: false);
      await saveLastLocation(loc.lat, loc.lng, loc.fromGps);

      await svc.savePreferences(
        spiceLevel: state.spiceLevel,
        halalOnly: state.halalOnly,
        budgetMin: state.budgetMin,
        budgetMax: state.budgetMax,
        cuisines: state.cuisines.toList(),
      );
      await ref.read(onboardingDoneProvider.notifier).markDone();
      state = state.copyWith(saving: false);
      return true;
    } catch (e) {
      state = state.copyWith(saving: false, error: _msg(e));
      return false;
    }
  }
}

final onboardingControllerProvider =
    NotifierProvider.autoDispose<OnboardingController, OnboardingState>(
        OnboardingController.new);