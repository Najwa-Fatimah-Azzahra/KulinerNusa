import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../auth/domain/user_model.dart';
import '../../domain/user_profile_model.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../data/profile_service.dart';

final profileServiceProvider = Provider<ProfileService>((_) => ProfileService());

class ProfileState {
  final AsyncValue<UserProfileModel> profile;
  final int searchRadiusKm;
  final bool isSaving;
  final String? message;

  const ProfileState({
    required this.profile,
    this.searchRadiusKm = 5,
    this.isSaving = false,
    this.message,
  });

  ProfileState copyWith({
    AsyncValue<UserProfileModel>? profile,
    int? searchRadiusKm,
    bool? isSaving,
    String? message,
    bool clearMessage = false,
  }) =>
      ProfileState(
        profile: profile ?? this.profile,
        searchRadiusKm: searchRadiusKm ?? this.searchRadiusKm,
        isSaving: isSaving ?? this.isSaving,
        message: clearMessage ? null : (message ?? this.message),
      );
}

class ProfileController extends AutoDisposeNotifier<ProfileState> {
  @override
  ProfileState build() {
    // Jalankan inisialisasi async saat pertama kali provider dibaca
    Future.microtask(() => load());
    return const ProfileState(profile: AsyncLoading());
  }

  Future<void> load() async {
    state = state.copyWith(profile: const AsyncLoading(), clearMessage: true);
    try {
      final svc = ref.read(profileServiceProvider);
      final profile = await svc.getProfile();
      final radius = await svc.getSearchRadiusKm();
      state = state.copyWith(
        profile: AsyncData(profile),
        searchRadiusKm: radius,
      );
    } catch (e, st) {
      state = state.copyWith(profile: AsyncError(e, st));
    }
  }

  Future<bool> updateName(String newName) async {
    final current = state.profile.valueOrNull;
    if (current == null) return false;

    state = state.copyWith(isSaving: true, clearMessage: true);
    try {
      final svc = ref.read(profileServiceProvider);
      final updated = await svc.updateProfile(name: newName);
      state = state.copyWith(
        profile: AsyncData(updated),
        isSaving: false,
        message: 'Nama berhasil diperbarui',
      );

      // Sinkronkan ke authControllerProvider agar nama di AppBar/Home ikut ter-update
      ref.read(authControllerProvider.notifier).updateUser(
            UserModel(
              id: updated.id,
              name: updated.name,
              email: updated.email,
              role: updated.role,
              photoUrl: updated.photoUrl,
            ),
          );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        message: 'Gagal memperbarui nama: $e',
      );
      return false;
    }
  }

  /// Memilih foto dari galeri & menyimpannya sebagai base64 ke backend
  Future<bool> uploadPhoto() async {
    final picker = ImagePicker();
    final XFile? picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 75,
    );
    if (picked == null) return false;

    state = state.copyWith(isSaving: true, clearMessage: true);
    try {
      final bytes = await picked.readAsBytes();
      final base64Str = 'data:image/jpeg;base64,${base64Encode(bytes)}';

      final svc = ref.read(profileServiceProvider);
      final updated = await svc.updateProfile(photoUrl: base64Str);

      state = state.copyWith(
        profile: AsyncData(updated),
        isSaving: false,
        message: 'Foto profil berhasil diperbarui',
      );

      ref.read(authControllerProvider.notifier).updateUser(
            UserModel(
              id: updated.id,
              name: updated.name,
              email: updated.email,
              role: updated.role,
              photoUrl: updated.photoUrl,
            ),
          );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        message: 'Gagal mengganti foto profil: $e',
      );
      return false;
    }
  }

  Future<void> setRadius(int km) async {
    final svc = ref.read(profileServiceProvider);
    await svc.setSearchRadiusKm(km);
    state = state.copyWith(searchRadiusKm: km);
  }

  Future<bool> resetTasteProfile() async {
    state = state.copyWith(isSaving: true, clearMessage: true);
    try {
      final svc = ref.read(profileServiceProvider);
      await svc.resetTasteProfile();
      final reloaded = await svc.getProfile();
      state = state.copyWith(
        profile: AsyncData(reloaded),
        isSaving: false,
        message: 'Profil selera berhasil direset',
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        message: 'Gagal mereset profil selera: $e',
      );
      return false;
    }
  }

  Future<bool> deleteAccount() async {
    state = state.copyWith(isSaving: true, clearMessage: true);
    try {
      final svc = ref.read(profileServiceProvider);
      await svc.deleteAccount();
      await ref.read(authControllerProvider.notifier).logout();
      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        message: 'Gagal menghapus akun: $e',
      );
      return false;
    }
  }
}

final profileControllerProvider =
    AutoDisposeNotifierProvider<ProfileController, ProfileState>(
  ProfileController.new,
);
