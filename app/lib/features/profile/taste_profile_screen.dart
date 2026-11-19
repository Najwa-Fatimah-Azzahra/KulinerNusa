import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'profile_service.dart';

class TasteProfileScreen extends StatefulWidget {
  const TasteProfileScreen({super.key});

  @override
  State<TasteProfileScreen> createState() => _TasteProfileScreenState();
}

class _TasteProfileScreenState extends State<TasteProfileScreen> {
  final _service = ProfileService();
  late Future<Map<String, dynamic>> _profileFuture;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _profileFuture = _service.getTasteProfileVisualization();
    });
  }

  Future<void> _handleReset() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Profil Selera?'),
        content: const Text(
          'Profil seleramu yang dipelajari dari riwayat interaksi akan dihapus dan kembali ke preferensi awal.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _service.resetTasteProfile();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profil selera berhasil direset')),
          );
          _load();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal mereset profil: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Seleraku'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Segarkan',
            onPressed: _load,
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _profileFuture,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Gagal memuat profil: ${snap.error}'),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: _load, child: const Text('Coba Lagi')),
                ],
              ),
            );
          }

          final data = snap.data ?? {};
          final attrs = (data['attributes'] as Map<String, dynamic>?) ?? {};
          final topCuisines = (data['topCuisines'] as List<dynamic>?) ?? [];

          final pedas = (attrs['pedas'] as num?)?.toDouble() ?? 0.33;
          final kuah = (attrs['kuah'] as num?)?.toDouble() ?? 0.50;
          final manis = (attrs['manis'] as num?)?.toDouble() ?? 0.50;
          final gurih = (attrs['gurih'] as num?)?.toDouble() ?? 0.70;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: theme.colorScheme.primary.withValues(alpha: 0.2)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Icon(Icons.auto_awesome, color: theme.colorScheme.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Profil seleramu beradaptasi otomatis setiap kali kamu melihat detail, memfavoritkan, atau memberi ulasan kuliner.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Karakteristik Rasa',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildTasteBar('Pedas', pedas, Colors.redAccent, Icons.whatshot),
              _buildTasteBar('Kuah / Segar', kuah, Colors.blueAccent, Icons.soup_kitchen),
              _buildTasteBar('Manis', manis, Colors.orangeAccent, Icons.cake),
              _buildTasteBar('Gurih / Umami', gurih, Colors.amber.shade800, Icons.restaurant),
              const SizedBox(height: 24),
              Text(
                'Kategori & Jenis Masakan Favorit',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              if (topCuisines.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Belum ada jenis masakan yang terdeteksi secara spesifik.',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: topCuisines.map((c) {
                    final map = c as Map<String, dynamic>;
                    final name = map['name'] as String? ?? '';
                    final weight = (map['weight'] as num?)?.toDouble() ?? 0.0;
                    final pct = (weight * 100).toInt();
                    return Chip(
                      avatar: CircleAvatar(
                        backgroundColor: theme.colorScheme.primary,
                        child: Text(
                          '$pct%',
                          style: const TextStyle(fontSize: 10, color: Colors.white),
                        ),
                      ),
                      label: Text(name),
                      backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    );
                  }).toList(),
                ),
              const SizedBox(height: 36),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.tune),
                      label: const Text('Edit Preferensi'),
                      onPressed: () {
                        context.push('/onboarding');
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      icon: const Icon(Icons.restart_alt, color: Colors.red),
                      label: const Text('Reset Profil', style: TextStyle(color: Colors.red)),
                      onPressed: _handleReset,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTasteBar(String label, double value, Color color, IconData icon) {
    final pct = (value * 100).toInt();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
              const Spacer(),
              Text('$pct%', style: TextStyle(fontWeight: FontWeight.bold, color: color)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: value.clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}
