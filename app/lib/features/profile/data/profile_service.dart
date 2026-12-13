import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/network/api_client.dart';
import '../domain/user_profile_model.dart';

const String _kRadiusKey = 'default_search_radius_km';

class ProfileService {
  final Dio _dio = ApiClient.instance.dio;

  /// Mengambil profil lengkap pengguna dari backend
  Future<UserProfileModel> getProfile() async {
    final res = await _dio.get('/users/me');
    final data = (res.data as Map<String, dynamic>)['data'] as Map<String, dynamic>;
    return UserProfileModel.fromJson(data);
  }

  /// Memperbarui nama, preferensi notifikasi, atau foto profil (PATCH /users/me)
  Future<UserProfileModel> updateProfile({
    String? name,
    bool? notificationsEnabled,
    String? photoUrl,
    bool clearPhoto = false,
  }) async {
    final payload = <String, dynamic>{};
    if (name != null) payload['name'] = name;
    if (notificationsEnabled != null) payload['notificationsEnabled'] = notificationsEnabled;
    if (clearPhoto) {
      payload['photoUrl'] = null;
    } else if (photoUrl != null) {
      payload['photoUrl'] = photoUrl;
    }

    final res = await _dio.patch('/users/me', data: payload);
    final data = (res.data as Map<String, dynamic>)['data'] as Map<String, dynamic>;
    return UserProfileModel.fromJson(data);
  }

  /// Reset profil selera kembali ke kosong/awal (POST /users/me/taste-profile/reset)
  Future<void> resetTasteProfile() async {
    await _dio.post('/users/me/taste-profile/reset');
  }

  /// Mengambil visualisasi profil selera untuk layar 'Seleraku'
  Future<Map<String, dynamic>> getTasteProfileVisualization() async {
    final res = await _dio.get('/users/me/taste-profile');
    final raw = res.data;
    final data = (raw is Map<String, dynamic> && raw.containsKey('data'))
        ? raw['data'] as Map<String, dynamic>
        : raw as Map<String, dynamic>;
    return data;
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
