import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'notification_templates.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  static const String channelId = 'meal_reminders';
  static const String channelName = 'Pengingat Jam Makan';
  static const String channelDesc = 'Notifikasi jadwal sarapan, makan siang, dan makan malam kuliner lokal';

  // ID Notifikasi unik
  static const int idBreakfast = 101;
  static const int idLunch = 102;
  static const int idDinner = 103;
  static const int idInstantTest = 999;

  bool _initialized = false;

  /// Inisialisasi plugin notifikasi dan timezone
  Future<void> init() async {
    if (_initialized) return;

    try {
      tz.initializeTimeZones();
      // Set default timezone ke Asia/Jakarta (WIB)
      try {
        tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
      } catch (_) {
        // Fallback jika timezone lokal tidak ditemukan
      }

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinInit = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const initSettings = InitializationSettings(android: androidInit, iOS: darwinInit, macOS: darwinInit);

      await _plugin.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          debugPrint('Notifikasi diklik: ${response.payload}');
        },
      );

      // Buat notification channel untuk Android
      if (!kIsWeb && Platform.isAndroid) {
        final androidPlugin = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
        if (androidPlugin != null) {
          await androidPlugin.createNotificationChannel(
            const AndroidNotificationChannel(channelId, channelName, description: channelDesc, importance: Importance.high, playSound: true),
          );
        }
      }

      _initialized = true;

      // Jadwalkan ulang jika aktif di pengaturan
      final prefs = await SharedPreferences.getInstance();
      final enabled = prefs.getBool('notif_enabled') ?? true;
      if (enabled) {
        await rescheduleAll();
      }
    } catch (e) {
      debugPrint('Error init NotificationService: $e');
    }
  }

  /// Minta izin notifikasi (wajib di Android 13+ & iOS)
  Future<bool> requestPermission() async {
    try {
      if (!kIsWeb && Platform.isAndroid) {
        final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        final granted = await androidPlugin?.requestNotificationsPermission();
        return granted ?? false;
      } else if (!kIsWeb && Platform.isIOS) {
        final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        final granted = await iosPlugin?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }
      return true;
    } catch (e) {
      debugPrint('Error requestPermission: $e');
      return false;
    }
  }

  /// Simpan nama, jarak, harga, dan kondisi cuaca rekomendasi terakhir
  Future<void> saveLastRecommendation(
    String placeName,
    String city, {
    String? distanceText,
    int? priceMin,
    String? weatherCondition,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('last_rec_place', placeName);
      await prefs.setString('last_rec_city', city);
      if (distanceText != null && distanceText.isNotEmpty) {
        await prefs.setString('last_rec_distance', distanceText);
      }
      if (priceMin != null && priceMin > 0) {
        await prefs.setInt('last_rec_price', priceMin);
      }
      if (weatherCondition != null && weatherCondition.isNotEmpty) {
        await prefs.setString('last_weather_condition', weatherCondition);
      }
    } catch (_) {}
  }

  /// Simpan kondisi cuaca terakhir dari context Home
  Future<void> saveWeatherCondition(String condition) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('last_weather_condition', condition);
    } catch (_) {}
  }

  /// Pilih template notifikasi acak sesuai konteks (waktu makan, cuaca, budget)
  Future<NotificationTemplate> buildContextualMessage({
    required int hour,
    NotificationContext? fallbackMeal,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final placeName = prefs.getString('last_rec_place');
    final distance = prefs.getString('last_rec_distance');
    final priceMin = prefs.getInt('last_rec_price');
    final weather = prefs.getString('last_weather_condition');

    final ctx = NotificationTemplatePicker.resolveContext(
      hour: hour,
      weatherCondition: weather,
      priceMin: priceMin,
      fallbackMeal: fallbackMeal,
    );
    return NotificationTemplatePicker.pick(
      context: ctx,
      placeName: placeName,
      distance: distance,
      price: priceMin,
    );
  }

  Future<String?> getLastRecommendation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final p = prefs.getString('last_rec_place');
      final c = prefs.getString('last_rec_city');
      if (p != null && p.isNotEmpty) {
        return c != null ? '$p ($c)' : p;
      }
    } catch (_) {}
    return null;
  }

  /// Detail notifikasi umum
  NotificationDetails _notificationDetails({String? subText}) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDesc,
        importance: Importance.high,
        priority: Priority.high,
        subText: subText,
        styleInformation: const BigTextStyleInformation(''),
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }

  final List<void Function(String title, String body)> _listeners = [];

  void addListener(void Function(String title, String body) listener) {
    _listeners.add(listener);
  }

  void removeListener(void Function(String title, String body) listener) {
    _listeners.remove(listener);
  }

  void _notifyListeners(String title, String body) {
    for (final l in List.from(_listeners)) {
      try {
        l(title, body);
      } catch (_) {}
    }
  }

  /// Tampilkan notifikasi langsung (untuk uji coba)
  Future<void> showInstantNotification({
    required String title,
    required String body,
  }) async {
    await init();
    try {
      await _plugin.show(
        id: idInstantTest,
        title: title,
        body: body,
        notificationDetails: _notificationDetails(subText: 'Uji Coba Notifikasi'),
      );
    } catch (_) {}
    _notifyListeners(title, body);
  }

  /// Jadwalkan notifikasi uji coba (default 5 detik, atau bisa 60 detik / 1 menit)
  Future<void> scheduleTestNotification({int seconds = 5}) async {
    await init();
    final msg = await buildContextualMessage(hour: DateTime.now().hour);
    final title = msg.title;
    final body = msg.body;

    try {
      final scheduledDate = tz.TZDateTime.now(tz.local).add(Duration(seconds: seconds));
      await _plugin.zonedSchedule(
        id: idInstantTest,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: _notificationDetails(subText: 'Uji Notifikasi Terjadwal'),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (_) {}

    // Jalankan timer untuk in-app listener (berguna di Web dan foreground preview)
    Timer(Duration(seconds: seconds), () {
      _notifyListeners(title, body);
    });
  }

  /// Jadwalkan ulang ketiga jam makan (sarapan, siang, malam)
  Future<void> rescheduleAll() async {
    await init();
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool('notif_enabled') ?? true;

    if (!enabled) {
      await cancelAll();
      return;
    }

    final bHour = prefs.getInt('notif_breakfast_hour') ?? 7;
    final bMin = prefs.getInt('notif_breakfast_minute') ?? 0;

    final lHour = prefs.getInt('notif_lunch_hour') ?? 12;
    final lMin = prefs.getInt('notif_lunch_minute') ?? 0;

    final dHour = prefs.getInt('notif_dinner_hour') ?? 19;
    final dMin = prefs.getInt('notif_dinner_minute') ?? 0;

    // 1. Sarapan
    final bMsg = await buildContextualMessage(
      hour: bHour,
      fallbackMeal: NotificationContext.breakfast,
    );
    await _scheduleDaily(id: idBreakfast, hour: bHour, minute: bMin, title: bMsg.title, body: bMsg.body);

    // 2. Makan Siang
    final lMsg = await buildContextualMessage(
      hour: lHour,
      fallbackMeal: NotificationContext.lunch,
    );
    await _scheduleDaily(id: idLunch, hour: lHour, minute: lMin, title: lMsg.title, body: lMsg.body);

    // 3. Sore / Makan Malam
    final dMsg = await buildContextualMessage(
      hour: dHour,
      fallbackMeal: dHour < 18 ? NotificationContext.snack : NotificationContext.dinner,
    );
    await _scheduleDaily(id: idDinner, hour: dHour, minute: dMin, title: dMsg.title, body: dMsg.body);
  }

  /// Helper schedule berulang setiap hari pada jam:menit tertentu
  Future<void> _scheduleDaily({required int id, required int hour, required int minute, required String title, required String body}) async {
    try {
      final now = tz.TZDateTime.now(tz.local);
      var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);

      // Jika waktu hari ini sudah lewat, jadwalkan untuk besok
      if (scheduled.isBefore(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }

      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduled,
        notificationDetails: _notificationDetails(),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time, // Berulang setiap hari pada jam yang sama
      );
    } catch (e) {
      debugPrint('Gagal menjadwalkan notifikasi id=$id: $e');
    }
  }

  /// Batalkan semua jadwal notifikasi
  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }
}
