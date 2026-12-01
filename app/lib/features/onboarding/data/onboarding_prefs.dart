import 'package:shared_preferences/shared_preferences.dart';

/// Key untuk menyimpan flag "onboarding sudah selesai" per user.
const _kDone = 'onboarding_done_';

Future<bool> isOnboardingDone(String userId) async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool('$_kDone$userId') ?? false;
}

Future<void> markOnboardingDone(String userId) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('$_kDone$userId', true);
}

Future<void> saveLastLocation(double lat, double lng, bool fromGps) async {
  final p = await SharedPreferences.getInstance();
  await p.setDouble('last_lat', lat);
  await p.setDouble('last_lng', lng);
  await p.setBool('last_loc_gps', fromGps);
}