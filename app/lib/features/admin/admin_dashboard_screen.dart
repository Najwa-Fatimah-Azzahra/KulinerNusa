import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/place_model.dart';
import '../auth/auth_controller.dart';
import 'admin_service.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _service = AdminService();

  bool _loading = false;
  Map<String, dynamic> _stats = {};
  List<PlaceModel> _pendingPlaces = [];
  List<PlaceModel> _untaggedPlaces = [];
  List<Map<String, dynamic>> _reports = [];

  // Config weights
  double _wTaste = 0.35;
  double _wWeather = 0.20;
  double _wTime = 0.15;
  double _wDistance = 0.15;
  double _wBudget = 0.15;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _loadAll();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() => _loading = true);
    try {
      final s = await _service.getStats();
      final p = await _service.getPendingPlaces();
      final u = await _service.getUntaggedPlaces();
      final r = await _service.getReports();
      final c = await _service.getConfig();

      final w = (c['weights'] as Map<String, dynamic>?) ?? {};
      setState(() {
        _stats = s;
        _pendingPlaces = p;
        _untaggedPlaces = u;
        _reports = r;
        if (w.isNotEmpty) {
          _wTaste = (w['taste'] as num?)?.toDouble() ?? 0.35;
          _wWeather = (w['weather'] as num?)?.toDouble() ?? 0.20;
          _wTime = (w['time'] as num?)?.toDouble() ?? 0.15;
          _wDistance = (w['distance'] as num?)?.toDouble() ?? 0.15;
          _wBudget = (w['budget'] as num?)?.toDouble() ?? 0.15;
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat data admin: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ── Tab 1: Statistik ────────────────────────────────────────────────────────
  Widget _buildStatsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            _buildStatCard('Pengguna', '${_stats['totalUsers'] ?? 0}', Icons.people, Colors.blue),
            const SizedBox(width: 12),
            _buildStatCard('Total Tempat', '${_stats['totalPlaces'] ?? 0}', Icons.storefront, Colors.indigo),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildStatCard('Terverifikasi', '${_stats['verifiedPlaces'] ?? 0}', Icons.verified, Colors.green),
            const SizedBox(width: 12),
            _buildStatCard('Menunggu Verifikasi', '${_stats['pendingPlaces'] ?? 0}', Icons.pending_actions, Colors.orange),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildStatCard('Ditolak', '${_stats['rejectedPlaces'] ?? 0}', Icons.cancel_outlined, Colors.red),
            const SizedBox(width: 12),
            _buildStatCard('Laporan Masuk', '${_stats['openReports'] ?? 0}', Icons.report_problem, Colors.deepOrange),
          ],
        ),
        const SizedBox(height: 24),
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.grey.shade300),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Akses Cepat Admin', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.check_circle_outline, color: Colors.green),
                  title: const Text('Antrean Verifikasi Tempat Baru'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _tabController.animateTo(1),
                ),
                ListTile(
                  leading: const Icon(Icons.label_outline, color: Colors.blue),
                  title: const Text('Lengkapi Tag & Atribut Tempat'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _tabController.animateTo(2),
                ),
                ListTile(
                  leading: const Icon(Icons.shield_outlined, color: Colors.orange),
                  title: const Text('Moderasi Laporan Pengguna'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _tabController.animateTo(3),
                ),
                ListTile(
                  leading: const Icon(Icons.tune, color: Colors.purple),
                  title: const Text('Atur Bobot Mesin Rekomendasi'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _tabController.animateTo(4),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: color.withValues(alpha: 0.3)),
        ),
        color: color.withValues(alpha: 0.08),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
              const SizedBox(height: 4),
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.black87)),
            ],
          ),
        ),
      ),
    );
  }

  // ── Tab 2: Verifikasi Tempat ────────────────────────────────────────────────
  Widget _buildPendingTab() {
    if (_pendingPlaces.isEmpty) {
      return const Center(
        child: Text('Tidak ada antrean tempat baru yang menunggu verifikasi.', style: TextStyle(color: Colors.grey)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _pendingPlaces.length,
      itemBuilder: (_, idx) {
        final p = _pendingPlaces[idx];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 0.5,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text('${p.city} • ${p.address}', style: const TextStyle(fontSize: 13, color: Colors.black87)),
                Text('Harga: ${p.priceRangeFormatted}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton.icon(
                      icon: const Icon(Icons.close, color: Colors.red, size: 16),
                      label: const Text('Tolak', style: TextStyle(color: Colors.red)),
                      onPressed: () => _rejectPlace(p.id),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      icon: const Icon(Icons.check, size: 16),
                      label: const Text('Verifikasi'),
                      onPressed: () => _verifyPlace(p.id),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _verifyPlace(String id) async {
    try {
      await _service.verifyPlace(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tempat diverifikasi!')));
        _loadAll();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal verifikasi: $e')));
    }
  }

  Future<void> _rejectPlace(String id) async {
    try {
      await _service.rejectPlace(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tempat ditolak.')));
        _loadAll();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: $e')));
    }
  }

  // ── Tab 3: Lengkapi Atribut (Untagged) ───────────────────────────────────────
  Widget _buildUntaggedTab() {
    if (_untaggedPlaces.isEmpty) {
      return const Center(
        child: Text('Semua tempat sudah dilengkapi atribut!', style: TextStyle(color: Colors.grey)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _untaggedPlaces.length,
      itemBuilder: (_, idx) {
        final p = _untaggedPlaces[idx];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${p.city} • ${p.cuisine.join(', ')}'),
            trailing: FilledButton.tonal(
              onPressed: () => _openQuickTagDialog(p),
              child: const Text('Lengkapi'),
            ),
          ),
        );
      },
    );
  }

  void _openQuickTagDialog(PlaceModel p) {
    bool kuah = p.kuah;
    bool hangat = p.hangat;
    bool dingin = p.dingin;
    int pedas = p.pedas;
    int manis = p.manis;
    int gurih = p.gurih;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Lengkapi: ${p.name}'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SwitchListTile(
                  title: const Text('Berkuah'),
                  value: kuah,
                  onChanged: (v) => setDialogState(() => kuah = v),
                ),
                SwitchListTile(
                  title: const Text('Hangat'),
                  value: hangat,
                  onChanged: (v) => setDialogState(() => hangat = v),
                ),
                SwitchListTile(
                  title: const Text('Dingin / Es'),
                  value: dingin,
                  onChanged: (v) => setDialogState(() => dingin = v),
                ),
                const Divider(),
                Text('Tingkat Pedas: $pedas (0-3)'),
                Slider(
                  value: pedas.toDouble(),
                  min: 0,
                  max: 3,
                  divisions: 3,
                  onChanged: (v) => setDialogState(() => pedas = v.toInt()),
                ),
                Text('Tingkat Manis: $manis (0-3)'),
                Slider(
                  value: manis.toDouble(),
                  min: 0,
                  max: 3,
                  divisions: 3,
                  onChanged: (v) => setDialogState(() => manis = v.toInt()),
                ),
                Text('Tingkat Gurih: $gurih (0-3)'),
                Slider(
                  value: gurih.toDouble(),
                  min: 0,
                  max: 3,
                  divisions: 3,
                  onChanged: (v) => setDialogState(() => gurih = v.toInt()),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            FilledButton(
              onPressed: () async {
                Navigator.pop(ctx);
                try {
                  await _service.updatePlaceTags(p.id, {
                    'kuah': kuah,
                    'hangat': hangat,
                    'dingin': dingin,
                    'pedas': pedas,
                    'manis': manis,
                    'gurih': gurih,
                  });
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Tag berhasil disimpan!')),
                    );
                    _loadAll();
                  }
                } catch (e) {
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: $e')));
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  // ── Tab 4: Moderasi Laporan ─────────────────────────────────────────────────
  Widget _buildReportsTab() {
    if (_reports.isEmpty) {
      return const Center(
        child: Text('Tidak ada laporan terbuka saat ini.', style: TextStyle(color: Colors.grey)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _reports.length,
      itemBuilder: (_, idx) {
        final r = _reports[idx];
        final targetType = r['targetType'] as String? ?? 'REVIEW';
        final reason = r['reason'] as String? ?? '';
        final reporter = r['reporter'] as Map<String, dynamic>?;
        final review = r['review'] as Map<String, dynamic>?;
        final place = r['place'] as Map<String, dynamic>?;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Chip(
                      label: Text(targetType, style: const TextStyle(fontSize: 10, color: Colors.white)),
                      backgroundColor: Colors.deepOrange,
                      padding: EdgeInsets.zero,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Pelapor: ${reporter?['name'] ?? 'Pengguna'}',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Alasan: "$reason"', style: const TextStyle(fontWeight: FontWeight.w600)),
                if (review != null) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(6)),
                    child: Text('Ulasan: "${review['comment'] ?? '-'}" (⭐ ${review['rating']})'),
                  ),
                ],
                if (place != null) ...[
                  const SizedBox(height: 6),
                  Text('Tempat: ${place['name']} (${place['city']})'),
                ],
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (targetType == 'REVIEW' && review != null && review['status'] == 'VISIBLE')
                      OutlinedButton.icon(
                        icon: const Icon(Icons.visibility_off, size: 16),
                        label: const Text('Sembunyikan Ulasan'),
                        onPressed: () async {
                          await _service.hideReview(review['id']);
                          await _service.resolveReport(r['id']);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Ulasan disembunyikan dan laporan selesai')),
                            );
                            _loadAll();
                          }
                        },
                      ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () async {
                        await _service.resolveReport(r['id']);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Laporan diselesaikan')),
                          );
                          _loadAll();
                        }
                      },
                      child: const Text('Selesaikan'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Tab 5: Bobot Rekomendasi ────────────────────────────────────────────────
  Widget _buildConfigTab() {
    final total = _wTaste + _wWeather + _wTime + _wDistance + _wBudget;
    final isTotalValid = (total - 1.0).abs() <= 0.02;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Bobot Algoritma Rekomendasi',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 6),
        Text(
          'Total bobot harus bernilai 1.0 (100%). Atur proporsi masing-masing faktor di bawah:',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
        ),
        const SizedBox(height: 16),
        _buildWeightSlider('Selera & Preferensi (Taste)', _wTaste, (v) => setState(() => _wTaste = v)),
        _buildWeightSlider('Faktor Cuaca (Weather)', _wWeather, (v) => setState(() => _wWeather = v)),
        _buildWeightSlider('Waktu Makan (Time Context)', _wTime, (v) => setState(() => _wTime = v)),
        _buildWeightSlider('Jarak Lokasi (Distance)', _wDistance, (v) => setState(() => _wDistance = v)),
        _buildWeightSlider('Kesesuaian Budget', _wBudget, (v) => setState(() => _wBudget = v)),
        const Divider(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Total Bobot:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text(
              '${(total * 100).toStringAsFixed(1)}%',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: isTotalValid ? Colors.green : Colors.red,
              ),
            ),
          ],
        ),
        if (!isTotalValid) ...[
          const SizedBox(height: 4),
          const Text(
            'Peringatan: Total bobot harus tepat 100% untuk dapat disimpan.',
            style: TextStyle(color: Colors.red, fontSize: 12),
          ),
        ],
        const SizedBox(height: 24),
        FilledButton(
          onPressed: !isTotalValid
              ? null
              : () async {
                  try {
                    await _service.updateConfig({
                      'taste': _wTaste,
                      'weather': _wWeather,
                      'time': _wTime,
                      'distance': _wDistance,
                      'budget': _wBudget,
                    });
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Konfigurasi bobot berhasil disimpan!')),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Gagal menyimpan bobot: $e')),
                      );
                    }
                  }
                },
          child: const Text('Simpan Konfigurasi Bobot'),
        ),
      ],
    );
  }

  Widget _buildWeightSlider(String label, double value, ValueChanged<double> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
            Text('${(value * 100).toStringAsFixed(0)}%', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: value,
          min: 0.0,
          max: 1.0,
          divisions: 20,
          onChanged: onChanged,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.shield_outlined, size: 22),
            SizedBox(width: 8),
            Text('Dashboard Admin'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.storefront_outlined),
            tooltip: 'Lihat Tampilan Pengguna',
            onPressed: () => context.go('/home'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar',
            onPressed: () async {
              await ref.read(authControllerProvider.notifier).logout();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Statistik'),
            Tab(text: 'Verifikasi'),
            Tab(text: 'Lengkapi Atribut'),
            Tab(text: 'Laporan'),
            Tab(text: 'Bobot Rekomendasi'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildStatsTab(),
                _buildPendingTab(),
                _buildUntaggedTab(),
                _buildReportsTab(),
                _buildConfigTab(),
              ],
            ),
    );
  }
}
