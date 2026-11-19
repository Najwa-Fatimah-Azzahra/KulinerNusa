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

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  int _currentIndex = 0;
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
    _loadAll();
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
      if (mounted) {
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
      }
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

  String get _currentTitle {
    switch (_currentIndex) {
      case 0:
        return 'Statistik & Ringkasan';
      case 1:
        return 'Verifikasi Tempat Baru';
      case 2:
        return 'Lengkapi Atribut Tempat';
      case 3:
        return 'Moderasi Laporan';
      case 4:
        return 'Pengaturan & Bobot';
      default:
        return 'Dashboard Admin';
    }
  }

  // ── Tab 0: Ringkasan & KPI ──────────────────────────────────────────────────
  Widget _buildStatsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            _buildStatCard('Total Pengguna', '${_stats['totalUsers'] ?? 0}', Icons.people, Colors.blue),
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
            _buildStatCard('Laporan Terbuka', '${_stats['openReports'] ?? 0}', Icons.report_problem, Colors.deepOrange),
          ],
        ),
        const SizedBox(height: 20),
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
                const Text('Tugas Admin Cepat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: Colors.orange.shade100,
                    child: const Icon(Icons.verified, color: Colors.orange),
                  ),
                  title: const Text('Antrean Verifikasi Tempat'),
                  subtitle: Text('${_pendingPlaces.length} tempat menunggu persetujuan'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => setState(() => _currentIndex = 1),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue.shade100,
                    child: const Icon(Icons.label, color: Colors.blue),
                  ),
                  title: const Text('Lengkapi Atribut Tempat'),
                  subtitle: Text('${_untaggedPlaces.length} tempat belum bertag lengkap'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => setState(() => _currentIndex = 2),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: Colors.deepOrange.shade100,
                    child: const Icon(Icons.shield, color: Colors.deepOrange),
                  ),
                  title: const Text('Moderasi Laporan Pengguna'),
                  subtitle: Text('${_reports.length} laporan memerlukan tindakan'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => setState(() => _currentIndex = 3),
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
          borderRadius: BorderRadius.circular(16),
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
              Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
              const SizedBox(height: 4),
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.black87, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }

  // ── Tab 1: Verifikasi Tempat ────────────────────────────────────────────────
  Widget _buildPendingTab() {
    if (_pendingPlaces.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline, size: 64, color: Colors.green.shade400),
            const SizedBox(height: 12),
            const Text('Semua Tempat Sudah Diverifikasi!', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text('Tidak ada antrean tempat baru dari pengguna saat ini.', style: TextStyle(color: Colors.grey)),
          ],
        ),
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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: Colors.orange.shade200),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: Colors.orange.shade100, borderRadius: BorderRadius.circular(8)),
                      child: const Text('PENDING', style: TextStyle(color: Colors.orange, fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text('${p.city} • ${p.address}', style: const TextStyle(fontSize: 13, color: Colors.black87)),
                Text('Kisaran Harga: ${p.priceRangeFormatted}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                if (p.signatureMenu.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text('Menu: ${p.signatureMenu.join(', ')}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                ],
                const SizedBox(height: 14),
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
                      label: const Text('Verifikasi & Terbitkan'),
                      style: FilledButton.styleFrom(backgroundColor: Colors.green),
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
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tempat berhasil diverifikasi dan terbit!')));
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
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menolak: $e')));
    }
  }

  // ── Tab 2: Lengkapi Atribut (Untagged) ───────────────────────────────────────
  Widget _buildUntaggedTab() {
    if (_untaggedPlaces.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.done_all, size: 64, color: Colors.blue.shade400),
            const SizedBox(height: 12),
            const Text('Semua Tempat Sudah Lengkap!', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text('Seluruh tempat kuliner sudah memiliki tag rasa dan atribut.', style: TextStyle(color: Colors.grey)),
          ],
        ),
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
            subtitle: Text('${p.city} • ${p.cuisine.isNotEmpty ? p.cuisine.join(', ') : 'Belum ada kategori'}'),
            trailing: FilledButton.tonalIcon(
              icon: const Icon(Icons.edit, size: 16),
              label: const Text('Lengkapi'),
              onPressed: () => _openQuickTagDialog(idx),
            ),
          ),
        );
      },
    );
  }

  void _openQuickTagDialog(int placeIndex) {
    if (placeIndex < 0 || placeIndex >= _untaggedPlaces.length) return;
    final p = _untaggedPlaces[placeIndex];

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
          title: Text('Atribut: ${p.name}', maxLines: 1, overflow: TextOverflow.ellipsis),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Berkuah'),
                  value: kuah,
                  onChanged: (v) => setDialogState(() => kuah = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Suhu Hangat / Panas'),
                  value: hangat,
                  onChanged: (v) => setDialogState(() => hangat = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Dingin / Es'),
                  value: dingin,
                  onChanged: (v) => setDialogState(() => dingin = v),
                ),
                const Divider(),
                Text('Tingkat Pedas: $pedas (0-3)', style: const TextStyle(fontWeight: FontWeight.bold)),
                Slider(
                  value: pedas.toDouble(),
                  min: 0,
                  max: 3,
                  divisions: 3,
                  label: '$pedas',
                  onChanged: (v) => setDialogState(() => pedas = v.toInt()),
                ),
                Text('Tingkat Manis: $manis (0-3)', style: const TextStyle(fontWeight: FontWeight.bold)),
                Slider(
                  value: manis.toDouble(),
                  min: 0,
                  max: 3,
                  divisions: 3,
                  label: '$manis',
                  onChanged: (v) => setDialogState(() => manis = v.toInt()),
                ),
                Text('Tingkat Gurih: $gurih (0-3)', style: const TextStyle(fontWeight: FontWeight.bold)),
                Slider(
                  value: gurih.toDouble(),
                  min: 0,
                  max: 3,
                  divisions: 3,
                  label: '$gurih',
                  onChanged: (v) => setDialogState(() => gurih = v.toInt()),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            FilledButton.tonal(
              onPressed: () async {
                Navigator.pop(ctx);
                await _saveTags(p.id, kuah, hangat, dingin, pedas, manis, gurih);
              },
              child: const Text('Simpan'),
            ),
            if (placeIndex + 1 < _untaggedPlaces.length)
              FilledButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  await _saveTags(p.id, kuah, hangat, dingin, pedas, manis, gurih);
                  if (mounted) _openQuickTagDialog(placeIndex + 1);
                },
                child: const Text('Simpan & Lanjut'),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveTags(String id, bool kuah, bool hangat, bool dingin, int pedas, int manis, int gurih) async {
    try {
      await _service.updatePlaceTags(id, {
        'kuah': kuah,
        'hangat': hangat,
        'dingin': dingin,
        'pedas': pedas,
        'manis': manis,
        'gurih': gurih,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Atribut tempat berhasil diperbarui!')));
        _loadAll();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
    }
  }

  // ── Tab 3: Moderasi Laporan ─────────────────────────────────────────────────
  Widget _buildReportsTab() {
    if (_reports.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.verified_user_outlined, size: 64, color: Colors.green.shade400),
            const SizedBox(height: 12),
            const Text('Tidak Ada Laporan Aktif', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text('Semua laporan pengguna sudah diselesaikan.', style: TextStyle(color: Colors.grey)),
          ],
        ),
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
                      label: Text(targetType, style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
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
                Text('Alasan Laporan: "$reason"', style: const TextStyle(fontWeight: FontWeight.bold)),
                if (review != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
                    child: Text('Isi Ulasan: "${review['comment'] ?? '-'}" (${review['rating']} ⭐)'),
                  ),
                ],
                if (place != null) ...[
                  const SizedBox(height: 6),
                  Text('Tempat Terkait: ${place['name']} (${place['city']})'),
                ],
                const SizedBox(height: 14),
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
                              const SnackBar(content: Text('Ulasan disembunyikan dari publik & laporan ditutup')),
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
                            const SnackBar(content: Text('Laporan ditandai selesai')),
                          );
                          _loadAll();
                        }
                      },
                      child: const Text('Tandai Selesai'),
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

  // ── Tab 4: Pengaturan Bobot & Akun ──────────────────────────────────────────
  Widget _buildConfigTab() {
    final total = _wTaste + _wWeather + _wTime + _wDistance + _wBudget;
    final isTotalValid = (total - 1.0).abs() <= 0.02;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Icon(Icons.tune, color: Colors.indigo),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Ubah konfigurasi bobot scoring rekomendasi kuliner secara real-time. Total seluruh bobot harus pas 100%.',
                    style: TextStyle(color: Colors.grey.shade800, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildWeightSlider('Selera & Preferensi Rasa (Taste)', _wTaste, (v) => setState(() => _wTaste = v)),
        _buildWeightSlider('Konteks Cuaca (Weather)', _wWeather, (v) => setState(() => _wWeather = v)),
        _buildWeightSlider('Waktu Makan (Time Context)', _wTime, (v) => setState(() => _wTime = v)),
        _buildWeightSlider('Jarak Lokasi (Distance)', _wDistance, (v) => setState(() => _wDistance = v)),
        _buildWeightSlider('Kesesuaian Budget', _wBudget, (v) => setState(() => _wBudget = v)),
        const Divider(height: 28),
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
            'Total bobot wajib tepat 100% agar dapat disimpan ke database.',
            style: TextStyle(color: Colors.red, fontSize: 12),
          ),
        ],
        const SizedBox(height: 20),
        FilledButton.icon(
          icon: const Icon(Icons.save),
          label: const Text('Simpan Konfigurasi Bobot'),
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
        ),
        const SizedBox(height: 36),
        const Divider(),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.logout, color: Colors.red),
          label: const Text('Keluar dari Akun Admin', style: TextStyle(color: Colors.red)),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Colors.red),
            minimumSize: const Size.fromHeight(48),
          ),
          onPressed: () async {
            await ref.read(authControllerProvider.notifier).logout();
            if (mounted) context.go('/login');
          },
        ),
        const SizedBox(height: 16),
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
        title: Text(_currentTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Segarkan Data',
            onPressed: _loadAll,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : IndexedStack(
              index: _currentIndex,
              children: [
                _buildStatsTab(),
                _buildPendingTab(),
                _buildUntaggedTab(),
                _buildReportsTab(),
                _buildConfigTab(),
              ],
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Statistik',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: _pendingPlaces.isNotEmpty,
              label: Text('${_pendingPlaces.length}'),
              child: const Icon(Icons.verified_outlined),
            ),
            selectedIcon: const Icon(Icons.verified),
            label: 'Verifikasi',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: _untaggedPlaces.isNotEmpty,
              label: Text('${_untaggedPlaces.length}'),
              child: const Icon(Icons.label_outline),
            ),
            selectedIcon: const Icon(Icons.label),
            label: 'Atribut',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: _reports.isNotEmpty,
              label: Text('${_reports.length}'),
              child: const Icon(Icons.shield_outlined),
            ),
            selectedIcon: const Icon(Icons.shield),
            label: 'Laporan',
          ),
          const NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune),
            label: 'Pengaturan',
          ),
        ],
      ),
    );
  }
}
