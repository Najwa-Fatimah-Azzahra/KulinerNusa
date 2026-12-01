import 'package:flutter/material.dart';

class NotificationTestSection extends StatelessWidget {
  final VoidCallback onTestInstant;
  final VoidCallback onTestDelayed;

  const NotificationTestSection({
    super.key,
    required this.onTestInstant,
    required this.onTestDelayed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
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
                        onPressed: onTestInstant,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.tonalIcon(
                        icon: const Icon(Icons.timer, size: 16),
                        label: const Text('Uji 5 Detik', style: TextStyle(fontSize: 12)),
                        onPressed: onTestDelayed,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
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
    );
  }
}
