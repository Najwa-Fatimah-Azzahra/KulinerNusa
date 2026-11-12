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

