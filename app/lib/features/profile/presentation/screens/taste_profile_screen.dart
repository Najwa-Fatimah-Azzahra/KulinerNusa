import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../onboarding/presentation/providers/onboarding_controller.dart';
import '../../data/profile_service.dart';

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

          final dingin = (attrs['dingin'] as num?)?.toDouble() ?? 0.40;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Seleraku',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2D2522),
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Profil belajar dari favorit dan ulasanmu',
                style: TextStyle(color: Color(0xFF7A726D), fontSize: 13),
              ),
              const SizedBox(height: 20),

              // Progress Bar Selera (Mockup 9: Seleraku)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEAE5DC)),
                ),
                child: Column(
                  children: [
                    _buildTasteBar('Pedas', pedas),
                    _buildTasteBar('Berkuah', kuah),
                    _buildTasteBar('Manis', manis),
                    _buildTasteBar('Gurih', gurih),
                    _buildTasteBar('Dingin', dingin),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              const Text(
                'Masakan Teratas',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF2D2522)),
              ),
              const SizedBox(height: 10),
              if (topCuisines.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text('Belum ada preferensi spesifik', style: TextStyle(color: Colors.grey, fontSize: 12)),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: topCuisines.map((c) {
                    final map = c as Map<String, dynamic>;
                    final rawName = map['name'] as String? ?? '';
                    final label = kCuisines[rawName] ?? rawName;
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFC84825),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        label,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 36),

              // Tombol Aksi
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () async {
                  await context.push('/onboarding');
                  _load();
                },
                child: const Text('Edit Preferensi', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: _handleReset,
                child: const Text('Reset Profil Selera', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTasteBar(String label, double value) {
    final pct = (value.clamp(0.0, 1.0) * 100).toInt();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF2D2522))),
              Text('$pct%', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFFC84825))),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: value.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: const Color(0xFFEFE8DE),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFC84825)),
            ),
          ),
        ],
      ),
    );
  }
}
