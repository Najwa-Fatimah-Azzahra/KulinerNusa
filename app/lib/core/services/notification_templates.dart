import 'dart:math';

enum NotificationContext {
  breakfast,
  lunch,
  rain,
  hot,
  snack,
  dinner,
  lowBudget,
}

class NotificationTemplate {
  final String title;
  final String body;

  const NotificationTemplate({required this.title, required this.body});
}

/// Daftar template notifikasi pengingat makan bergaya santai & Gen Z
/// (sopan, tidak berlebihan, maksimal 1 emoji per pesan).
const Map<NotificationContext, List<NotificationTemplate>>
    kNotificationTemplates = {
  NotificationContext.breakfast: [
    NotificationTemplate(
      title: 'Pagi, perut udah bunyi nih',
      body: '{nama} cuma {jarak} dari kamu. Sarapan dulu, gas?',
    ),
    NotificationTemplate(
      title: 'Awali pagi biar nggak lemes',
      body: '{nama} udah siap nih, cuma {jarak} dari lokasimu. Sarapan yuk ☕',
    ),
    NotificationTemplate(
      title: 'Pagi! Jangan lupa sarapan',
      body: 'Mampir ke {nama} ({jarak}) sebelum aktivitas biar makin fokus.',
    ),
  ],
  NotificationContext.lunch: [
    NotificationTemplate(
      title: 'Jam makan siang, jangan skip ya',
      body: '{nama} lagi buka, {jarak} dari kamu. Isi tenaga dulu.',
    ),
    NotificationTemplate(
      title: 'Udah tengah hari nih',
      body: 'Istirahat bentar yuk, {nama} cuma {jarak} dari kamu 🍛',
    ),
    NotificationTemplate(
      title: 'Rehat makan siang dulu',
      body: '{nama} jaraknya {jarak} aja. Biar kerja atau kuliah lanjut lancar.',
    ),
  ],
  NotificationContext.rain: [
    NotificationTemplate(
      title: 'Hujan-hujan gini enaknya yang berkuah',
      body: '{nama} {jarak} dari kamu. Hangat-hangat, auto nyaman.',
    ),
    NotificationTemplate(
      title: 'Lagi gerimis? Cari yang hangat yuk',
      body: '{nama} cuma {jarak} dari kamu, pas banget buat cuaca adem 🍲',
    ),
    NotificationTemplate(
      title: 'Cuaca syahdu, perut jangan kosong',
      body: 'Cobain {nama} ({jarak}) buat menu hangat yang bikin rileks.',
    ),
  ],
  NotificationContext.hot: [
    NotificationTemplate(
      title: 'Panas banget hari ini',
      body: 'Mampir {nama} buat yang seger-seger, cuma {jarak}.',
    ),
    NotificationTemplate(
      title: 'Cuaca lagi terik nih',
      body: 'Ademin dulu di {nama}, jaraknya cuma {jarak} dari kamu 🧊',
    ),
    NotificationTemplate(
      title: 'Gerahnya kerasa banget ya',
      body: '{nama} ({jarak}) punya pilihan segar biar mood balik lagi.',
    ),
  ],
  NotificationContext.snack: [
    NotificationTemplate(
      title: 'Waktunya ngemil',
      body: '{nama} siap nemenin sore kamu, {jarak} aja.',
    ),
    NotificationTemplate(
      title: 'Sore santai paling pas ngemil',
      body: 'Cek {nama} yang cuma {jarak} dari kamu, lumayan buat ganjal perut ✨',
    ),
    NotificationTemplate(
      title: 'Jam rawan lapar sore nih',
      body: '{nama} ({jarak}) bisa jadi teman nongkrong atau nyemil sore.',
    ),
  ],
  NotificationContext.dinner: [
    NotificationTemplate(
      title: 'Laper malam-malam?',
      body: '{nama} masih buka lho, {jarak} dari kamu. Cuss!',
    ),
    NotificationTemplate(
      title: 'Waktunya makan malam santai',
      body: '{nama} cuma {jarak} dari kamu, pas buat nutup hari ini 🌙',
    ),
    NotificationTemplate(
      title: 'Malam ini mau makan apa?',
      body: '{nama} ({jarak}) siap nemenin makan malam kamu biar tidur nyenyak.',
    ),
  ],
  NotificationContext.lowBudget: [
    NotificationTemplate(
      title: 'Tanggal tua? Tenang',
      body: '{nama} cuma sekitar Rp{harga}. Dompet aman, perut senang.',
    ),
    NotificationTemplate(
      title: 'Hemat tapi tetap enak',
      body: 'Di {nama} mulai Rp{harga} aja, jaraknya {jarak} dari kamu 👌',
    ),
    NotificationTemplate(
      title: 'Cari makan ramah kantong?',
      body: '{nama} sekitar Rp{harga} aja nih, tetap kenyang tanpa bikin boncos.',
    ),
  ],
};

class NotificationTemplatePicker {
  static final Random _random = Random();

  static NotificationTemplate pick({
    required NotificationContext context,
    String? placeName,
    String? distance,
    int? price,
  }) {
    final list = kNotificationTemplates[context] ??
        kNotificationTemplates[NotificationContext.lunch]!;
    final template = list[_random.nextInt(list.length)];

    final safeName = (placeName != null && placeName.trim().isNotEmpty)
        ? placeName.trim()
        : 'Kuliner terdekat';
    final safeDistance = (distance != null && distance.trim().isNotEmpty)
        ? distance.trim()
        : 'dekat';
    final safePrice = _formatRupiah(price ?? 15000);

    return NotificationTemplate(
      title: template.title,
      body: template.body
          .replaceAll('{nama}', safeName)
          .replaceAll('{jarak}', safeDistance)
          .replaceAll('{harga}', safePrice),
    );
  }

  /// Tentukan konteks notifikasi berdasarkan jam, cuaca, dan budget tempat.
  static NotificationContext resolveContext({
    required int hour,
    String? weatherCondition,
    int? priceMin,
    NotificationContext? fallbackMeal,
  }) {
    final weather = weatherCondition?.toUpperCase() ?? '';
    if (weather == 'RAIN') return NotificationContext.rain;
    if (weather == 'HOT') return NotificationContext.hot;
    if (priceMin != null && priceMin > 0 && priceMin <= 18000 && _random.nextBool()) {
      return NotificationContext.lowBudget;
    }
    if (fallbackMeal != null) return fallbackMeal;
    if (hour >= 5 && hour < 11) return NotificationContext.breakfast;
    if (hour >= 11 && hour < 15) return NotificationContext.lunch;
    if (hour >= 15 && hour < 18) return NotificationContext.snack;
    return NotificationContext.dinner;
  }

  static String _formatRupiah(int value) {
    final str = value.toString();
    final buf = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      final posFromEnd = str.length - i;
      if (i > 0 && posFromEnd % 3 == 0) buf.write('.');
      buf.write(str[i]);
    }
    return buf.toString();
  }
}
