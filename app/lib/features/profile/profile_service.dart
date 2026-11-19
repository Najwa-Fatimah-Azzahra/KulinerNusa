import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/api_client.dart';
import '../../models/user_profile_model.dart';

const String _kRadiusKey = 'default_search_radius_km';

class ProfileService {
  final Dio _dio = ApiClient.instance.dio;

  /// Mengambil profil lengkap pengguna dari backend
  Future<UserProfileModel> getProfile() async {
    final res = await _dio.get('/users/me');
    final data = (res.data as Map<String, dynamic>)['data'] as Map<String, dynamic>;
    return UserProfileModel.fromJson(data);
  }

  /// Memperbarui nama atau preferensi notifikasi (PATCH /users/me)
  Future<UserProfileModel> updateProfile({
    String? name,
    bool? notificationsEnabled,
    String? photoUrl,
  }) async {
    final payload = <String, dynamic>{};
    if (name != null) payload['name'] = name;
    if (notificationsEnabled != null) payload['notificationsEnabled'] = notificationsEnabled;
    if (photoUrl != null) payload['photoUrl'] = photoUrl;

    final res = await _dio.patch('/users/me', data: payload);
    final data = (res.data as Map<String, dynamic>)['data'] as Map<String, dynamic>;
    return UserProfileModel.fromJson(data);
  }

  /// Reset profil selera kembali ke kosong/awal (POST /users/me/taste-profile/reset)
  Future<void> resetTasteProfile() async {
    await _dio.post('/users/me/taste-profile/reset');
  }

  /// Menghapus akun pengguna dari database (DELETE /users/me)
  Future<void> deleteAccount() async {
    await _dio.delete('/users/me');
  }

  /// Membaca radius pencarian default (dalam km) dari SharedPreferences
  Future<int> getSearchRadiusKm() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_kRadiusKey) ?? 5; // default 5 km
  }

  /// Menyimpan radius pencarian default (dalam km) ke SharedPreferences
  Future<void> setSearchRadiusKm(int radiusKm) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kRadiusKey, radiusKm);
  }
}
