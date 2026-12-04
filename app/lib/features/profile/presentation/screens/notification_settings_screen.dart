import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/notification_test_card.dart';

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
                color: AppColors.cream,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.border),
              ),
              child: const Text('Notifikasi Lokal Terpicu!', style: TextStyle(color: AppColors.brownDark, fontSize: 11, fontWeight: FontWeight.w800)),
            ),
          ],
        ),
        actions: [
          FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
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
    required String type,
    required TimeOfDay current,
    required String label,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: current,
      helpText: 'Pilih Waktu $label',
    );
    if (picked == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('notif_${type}_hour', picked.hour);
    await prefs.setInt('notif_${type}_minute', picked.minute);
    if (!mounted) return;
    setState(() {
      if (type == 'breakfast') _breakfastTime = picked;
      if (type == 'lunch') _lunchTime = picked;
      if (type == 'dinner') _dinnerTime = picked;
    });
    if (_enabled) await _service.rescheduleAll();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Jadwal $label diperbarui ke ${_formatTime(picked)}')),
    );
  }

  String _formatTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')} WIB';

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

  Widget _buildMealTile({
    required Color avatarColor,
    required IconData icon,
    required String title,
    required TimeOfDay time,
    required String type,
    required String label,
  }) {
    return ListTile(
      leading: CircleAvatar(backgroundColor: avatarColor, child: Icon(icon, color: Colors.white)),
      title: Text(title),
      subtitle: Text(_formatTime(time)),
      trailing: OutlinedButton(
        onPressed: _enabled ? () => _pickTime(type: type, current: time, label: label) : null,
        child: const Text('Ubah Jam'),
      ),
    );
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
                      _buildMealTile(
                        avatarColor: Colors.amber,
                        icon: Icons.wb_sunny_outlined,
                        title: 'Sarapan Pagi',
                        time: _breakfastTime,
                        type: 'breakfast',
                        label: 'Sarapan',
                      ),
                      const Divider(height: 1),
                      _buildMealTile(
                        avatarColor: Colors.orange,
                        icon: Icons.wb_cloudy_outlined,
                        title: 'Makan Siang',
                        time: _lunchTime,
                        type: 'lunch',
                        label: 'Makan Siang',
                      ),
                      const Divider(height: 1),
                      _buildMealTile(
                        avatarColor: Colors.indigo,
                        icon: Icons.nightlight_outlined,
                        title: 'Makan Malam',
                        time: _dinnerTime,
                        type: 'dinner',
                        label: 'Makan Malam',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                NotificationTestSection(
                  onTestInstant: _testInstant,
                  onTestDelayed: _testDelayed,
                ),
              ],
            ),
    );
  }
}
