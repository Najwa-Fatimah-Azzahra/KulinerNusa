import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import '../../../core/network/api_client.dart';

// Koordinat default: pusat Surabaya
const double kDefaultLat = -7.2575;
const double kDefaultLng = 112.7521;

class OnboardingService {
  final Dio _dio = ApiClient.instance.dio;

  /// Simpan preferensi ke backend (PUT /users/me/preferences).
  Future<void> savePreferences({
    required int spiceLevel,
    required bool halalOnly,
    required int budgetMin,
    required int budgetMax,
    required List<String> cuisines,
  }) async {
    await _dio.put('/users/me/preferences', data: {
      'spiceLevel': spiceLevel,
      'halalOnly': halalOnly,
      'budgetMin': budgetMin,
      'budgetMax': budgetMax,
      'cuisines': cuisines,
    });
  }

  /// Minta izin lokasi dan kembalikan posisi.
  /// Jika ditolak, kembalikan koordinat default Surabaya.
  Future<({double lat, double lng, bool fromGps})> requestLocation() async {
    try {
      var status = await Geolocator.checkPermission();
      if (status == LocationPermission.denied) {
        status = await Geolocator.requestPermission();
      }
      if (status == LocationPermission.denied ||
          status == LocationPermission.deniedForever) {
        return (lat: kDefaultLat, lng: kDefaultLng, fromGps: false);
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );
      return (lat: pos.latitude, lng: pos.longitude, fromGps: true);
    } catch (_) {
      return (lat: kDefaultLat, lng: kDefaultLng, fromGps: false);
    }
  }
}

