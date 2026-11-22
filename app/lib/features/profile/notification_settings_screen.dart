import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/notification_service.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  final _service = NotificationService.instance;

  bool _enabled = true;
  TimeOfDay _breakfastTime = const TimeOfDay(hour: 7, minute: 0);
  TimeOfDay _lunchTime = const TimeOfDay(hour: 12, minute: 0);
  TimeOfDay _dinnerTime = const TimeOfDay(hour: 19, minute: 0);
  String? _lastRecommendation;

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _service.addListener(_onNotificationReceived);
    _loadPreferences();
  }

  @override
  void dispose() {
    _service.removeListener(_onNotificationReceived);
    super.dispose();
  }

  void _onNotificationReceived(String title, String body) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const Icon(Icons.notifications_active, color: Colors.amber, size: 40),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(body, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: const Text('Notifikasi Lokal Terpicu!', style: TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final lastRec = await _service.getLastRecommendation();

    setState(() {
      _enabled = prefs.getBool('notif_enabled') ?? true;
      _breakfastTime = TimeOfDay(
        hour: prefs.getInt('notif_breakfast_hour') ?? 7,
        minute: prefs.getInt('notif_breakfast_minute') ?? 0,
      );
      _lunchTime = TimeOfDay(
        hour: prefs.getInt('notif_lunch_hour') ?? 12,
        minute: prefs.getInt('notif_lunch_minute') ?? 0,
      );
      _dinnerTime = TimeOfDay(
        hour: prefs.getInt('notif_dinner_hour') ?? 19,
        minute: prefs.getInt('notif_dinner_minute') ?? 0,
      );
      _lastRecommendation = lastRec;
      _loading = false;
    });
  }

  Future<void> _saveEnabled(bool val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notif_enabled', val);
    setState(() => _enabled = val);

    if (val) {
      final granted = await _service.requestPermission();
      if (!granted && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Izin notifikasi belum diaktifkan di pengaturan perangkat')),
        );
      }
      await _service.rescheduleAll();
    } else {
      await _service.cancelAll();
    }
  }

  Future<void> _pickTime({
    required String type, // 'breakfast' | 'lunch' | 'dinner'
    required TimeOfDay current,
    required String label,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: current,
      helpText: 'Pilih Waktu $label',
    );

    if (picked != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('notif_${type}_hour', picked.hour);
      await prefs.setInt('notif_${type}_minute', picked.minute);

      if (!mounted) return;

      setState(() {
        if (type == 'breakfast') _breakfastTime = picked;
        if (type == 'lunch') _lunchTime = picked;
        if (type == 'dinner') _dinnerTime = picked;
      });

      if (_enabled) {
        await _service.rescheduleAll();
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Jadwal $label diperbarui ke ${_formatTime(picked)}')),
      );
    }
  }

  String _formatTime(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m WIB';
  }

  Future<void> _testInstant() async {
    await _service.requestPermission();
    await _service.showInstantNotification(
      title: 'Uji Notifikasi KulinerNusa! 🍲',
      body: _lastRecommendation != null
          ? 'Halo! Waktunya makan. Terakhir kamu melihat rekomendasi $_lastRecommendation.'
          : 'Halo! Waktunya makan. Buka KulinerNusa untuk melihat rekomendasi kuliner lezat hari ini!',
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Notifikasi langsung dikirim ke bilah status!')),
      );
    }
  }

  Future<void> _testDelayed() async {
    await _service.requestPermission();
    await _service.scheduleTestNotification(seconds: 5);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notifikasi dijadwalkan! Akan muncul dalam 5 detik...'),
          duration: Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengingat Jam Makan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // ── Switch Utama ──────────────────────────────────────────────
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: Colors.grey.shade300),
                  ),
                  child: SwitchListTile(
                    title: const Text('Aktifkan Pengingat Makan', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text('Kirim notifikasi otomatis saat tiba waktu sarapan, siang, dan malam'),
                    value: _enabled,
                    activeThumbColor: scheme.primary,
                    onChanged: _saveEnabled,
                  ),
                ),
                const SizedBox(height: 16),

                // ── Waktu Jam Makan ───────────────────────────────────────────
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                        child: Text('Jadwal Harian', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      ),
                      ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Colors.amber,
                          child: Icon(Icons.wb_sunny_outlined, color: Colors.white),
                        ),
                        title: const Text('Sarapan Pagi'),
                        subtitle: Text(_formatTime(_breakfastTime)),
                        trailing: OutlinedButton(
                          onPressed: _enabled
                              ? () => _pickTime(
                                    type: 'breakfast',
                                    current: _breakfastTime,
                                    label: 'Sarapan',
                                  )
                              : null,
                          child: const Text('Ubah Jam'),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Colors.orange,
                          child: Icon(Icons.wb_cloudy_outlined, color: Colors.white),
                        ),
                        title: const Text('Makan Siang'),
                        subtitle: Text(_formatTime(_lunchTime)),
                        trailing: OutlinedButton(
                          onPressed: _enabled
                              ? () => _pickTime(
                                    type: 'lunch',
                                    current: _lunchTime,
                                    label: 'Makan Siang',
                                  )
                              : null,
                          child: const Text('Ubah Jam'),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Colors.indigo,
                          child: Icon(Icons.nightlight_outlined, color: Colors.white),
                        ),
                        title: const Text('Makan Malam'),
                        subtitle: Text(_formatTime(_dinnerTime)),
                        trailing: OutlinedButton(
                          onPressed: _enabled
                              ? () => _pickTime(
                                    type: 'dinner',
                                    current: _dinnerTime,
                                    label: 'Makan Malam',
                                  )
                              : null,
                          child: const Text('Ubah Jam'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ── Tombol Pengujian Langsung ─────────────────────────────────
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: Colors.grey.shade300),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Pengujian Notifikasi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        const SizedBox(height: 4),
                        const Text(
                          'Tekan "Uji 5 Detik" untuk simulasi pengingat makan. Di browser Chrome akan muncul pop-up dialog, sedangkan di HP Android akan masuk ke bilah status OS.',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.notifications_active, size: 16),
                                label: const Text('Kirim Langsung', style: TextStyle(fontSize: 12)),
                                onPressed: _testInstant,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: FilledButton.tonalIcon(
                                icon: const Icon(Icons.timer, size: 16),
                                label: const Text('Uji 5 Detik', style: TextStyle(fontSize: 12)),
                                onPressed: _testDelayed,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // ── Informasi Batasan Teknis (Bahan Artikel/Dokumentasi) ───────
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue.shade800, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Catatan Arsitektur (Tanpa Firebase/FCM)',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blue.shade900),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Fitur pengingat makan ini berjalan secara lokal di perangkat pengguna menggunakan alarm scheduler OS tanpa backend push notification server. Isi rekomendasi disinkronkan saat aplikasi dibuka.',
                              style: TextStyle(fontSize: 11, color: Colors.blue.shade900, height: 1.3),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
