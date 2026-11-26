import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/place_model.dart';
import '../auth/auth_controller.dart';
import 'admin_service.dart';
import 'import_places_screen.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  int _currentIndex = 0;
  final _service = AdminService();
  final _subPageVersion = ValueNotifier<int>(0);

  bool _loading = false;
  Map<String, dynamic> _stats = {};
  List<PlaceModel> _pendingPlaces = [];
  List<PlaceModel> _untaggedPlaces = [];
  List<Map<String, dynamic>> _reports = [];
  List<Map<String, dynamic>> _users = [];
  String _userSearchQuery = '';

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
      final usr = await _service.getUsers(_userSearchQuery);

      final w = (c['weights'] as Map<String, dynamic>?) ?? {};
      if (mounted) {
        setState(() {
          _stats = s;
          _pendingPlaces = p;
          _untaggedPlaces = u;
          _reports = r;
          _users = usr;
          if (w.isNotEmpty) {
            _wTaste = (w['taste'] as num?)?.toDouble() ?? 0.35;
            _wWeather = (w['weather'] as num?)?.toDouble() ?? 0.20;
            _wTime = (w['time'] as num?)?.toDouble() ?? 0.15;
            _wDistance = (w['distance'] as num?)?.toDouble() ?? 0.15;
            _wBudget = (w['budget'] as num?)?.toDouble() ?? 0.15;
          }
          _subPageVersion.value++;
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

  Future<void> _searchUsers(String q) async {
    _userSearchQuery = q;
    try {
      final res = await _service.getUsers(q);
      if (mounted) {
        setState(() {
          _users = res;
          _subPageVersion.value++;
        });
      }
    } catch (_) {}
  }

  String get _currentTitle {
    switch (_currentIndex) {
      case 0:
        return 'Statistik & Ringkasan';
      case 1:
        return 'Verifikasi Tempat';
      case 2:
        return 'Lengkapi Atribut';
      case 3:
        return 'Pengaturan & Bobot';
      default:
        return 'Dashboard Admin';
    }
  }

  // ── Tab 0: Ringkasan & KPI (Mockup 10) ──────────────────────────────────────
  Widget _buildStatsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 4 Kartu KPI Ringkas (2x2 Grid)
        Row(
          children: [
            _buildStatCard('Pengguna', '${_stats['totalUsers'] ?? 0}', Icons.people_outline, const Color(0xFFC84825)),
            const SizedBox(width: 12),
            _buildStatCard('Tempat', '${_stats['totalPlaces'] ?? 0}', Icons.storefront_outlined, const Color(0xFF2E6B4D)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildStatCard('Ulasan', '${_stats['totalReviews'] ?? 0}', Icons.rate_review_outlined, Colors.indigo),
            const SizedBox(width: 12),
            _buildStatCard('Menunggu', '${_stats['pendingPlaces'] ?? 0}', Icons.pending_actions_outlined, Colors.orange.shade800),
          ],
        ),
        const SizedBox(height: 24),

        // ── Bagian: Perlu Dilengkapi ──────────────────────────────────
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Perlu Dilengkapi',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2D2522)),
            ),
            TextButton(
              onPressed: () => setState(() => _currentIndex = 2),
              child: const Text('Lihat Semua'),
            ),
          ],
        ),
        const SizedBox(height: 8),

        if (_untaggedPlaces.isEmpty && _pendingPlaces.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEAE5DC)),
            ),
            child: const Center(
              child: Text('Semua data tempat sudah lengkap & terverifikasi!', style: TextStyle(color: Colors.grey)),
            ),
          )
        else
          ..._untaggedPlaces.take(3).map((p) => Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: Color(0xFFEAE5DC)),
                ),
                child: ListTile(
                  title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: Text('${p.city} • ${p.address}', style: const TextStyle(fontSize: 12, color: Colors.grey), maxLines: 1),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.amber.shade300),
                    ),
                    child: const Text('Tag kosong', style: TextStyle(fontSize: 11, color: Colors.amber, fontWeight: FontWeight.bold)),
                  ),
                  onTap: () => setState(() => _currentIndex = 2),
                ),
              )),

        const SizedBox(height: 16),

        // ── Tombol Aksi Utama (Sesuai Mockup 10) ──────────────────────────
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFC84825),
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: () => setState(() => _currentIndex = 1),
          icon: const Icon(Icons.verified, size: 18),
          label: const Text('Verifikasi dan Lengkapi Tempat', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _openReportsPage,
                icon: const Icon(Icons.shield_outlined, size: 16),
                label: const Text('Moderasi Ulasan', style: TextStyle(fontSize: 12)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _openImportScreen,
                icon: const Icon(Icons.cloud_download_outlined, size: 16),
                label: const Text('Import Google', style: TextStyle(fontSize: 12)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFEAE5DC)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF7A726D), fontWeight: FontWeight.w500)),
                Icon(icon, color: color, size: 18),
              ],
            ),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }

  // ── Tab 1: Kelola Pengguna ───────────────────────────────────────────────────
  Widget _buildUsersTab() {
    final currentUserId = ref.read(authControllerProvider).user?.id;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Cari nama atau email pengguna...',
              prefixIcon: const Icon(Icons.search),
              isDense: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: Colors.grey.shade100,
            ),
            onChanged: _searchUsers,
          ),
        ),
        Expanded(
          child: _users.isEmpty
              ? const Center(
                  child: Text('Tidak ada pengguna ditemukan.', style: TextStyle(color: Colors.grey)),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _users.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, idx) {
                    final u = _users[idx];
                    final userId = u['id'] as String;
                    final name = u['name'] as String? ?? 'Pengguna';
                    final email = u['email'] as String? ?? '-';
                    final role = u['role'] as String? ?? 'USER';
                    final isAdmin = role == 'ADMIN';
                    final isSelf = userId == currentUserId;

                    return Card(
                      elevation: 0.5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isAdmin ? Colors.green.shade300 : Colors.grey.shade200,
                          width: isAdmin ? 1.5 : 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: isAdmin ? Colors.green.shade100 : Colors.blue.shade100,
                              child: Text(
                                name.isNotEmpty ? name[0].toUpperCase() : 'U',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isAdmin ? Colors.green.shade900 : Colors.blue.shade900,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          name,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (isSelf) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                          decoration: BoxDecoration(
                                            color: Colors.blue.shade50,
                                            borderRadius: BorderRadius.circular(6),
                                            border: Border.all(color: Colors.blue.shade200),
                                          ),
                                          child: const Text('Anda', style: TextStyle(fontSize: 10, color: Colors.blue)),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(email, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (isSelf)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  'ADMIN',
                                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 11),
                                ),
                              )
                            else if (!isAdmin)
                              FilledButton.tonalIcon(
                                icon: const Icon(Icons.arrow_upward, size: 14),
                                label: const Text('Jadikan Admin', style: TextStyle(fontSize: 12)),
                                style: FilledButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  visualDensity: VisualDensity.compact,
                                ),
                                onPressed: () => _confirmChangeRole(userId, name, 'ADMIN'),
                              )
                            else
                              OutlinedButton.icon(
                                icon: const Icon(Icons.arrow_downward, size: 14, color: Colors.orange),
                                label: const Text('Cabut Admin', style: TextStyle(fontSize: 12, color: Colors.orange)),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  visualDensity: VisualDensity.compact,
                                  side: const BorderSide(color: Colors.orange),
                                ),
                                onPressed: () => _confirmChangeRole(userId, name, 'USER'),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _confirmChangeRole(String userId, String userName, String targetRole) {
    final isPromote = targetRole == 'ADMIN';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isPromote ? 'Jadikan Administrator?' : 'Cabut Hak Akses Admin?'),
        content: Text(
          isPromote
              ? 'Pengguna "$userName" akan memiliki hak akses penuh ke Dashboard Admin (verifikasi tempat, moderasi laporan, konfigurasi skor, dan kelola pengguna).'
              : 'Hak akses admin untuk "$userName" akan dicabut dan kembali menjadi pengguna biasa.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: isPromote ? Colors.green : Colors.orange,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await _service.updateUserRole(userId, targetRole);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isPromote
                            ? 'Sukses! $userName sekarang telah menjadi ADMIN.'
                            : 'Hak admin $userName telah dicabut.',
                      ),
                    ),
                  );
                  _loadAll();
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal mengubah role: $e')),
                  );
                }
              }
            },
            child: Text(isPromote ? 'Ya, Jadikan Admin' : 'Ya, Cabut Admin'),
          ),
        ],
      ),
    );
  }

  Future<void> _openImportScreen() async {
    final imported = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const ImportPlacesScreen()),
    );
    if (imported == true) {
      _loadAll();
    }
  }

  // ── Tab 2: Verifikasi Tempat ────────────────────────────────────────────────
  Widget _buildPendingTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Banner Import Google Places
        Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.blue.shade200),
          ),
          color: Colors.blue.shade50.withValues(alpha: 0.5),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(Icons.cloud_download, color: Colors.blue.shade700, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Import Tempat Otomatis', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 2),
                      Text('Tarik data kuliner via Google Places API', style: TextStyle(fontSize: 11, color: Colors.grey.shade700)),
                    ],
                  ),
                ),
                FilledButton.tonalIcon(
                  icon: const Icon(Icons.add, size: 14),
                  label: const Text('Import', style: TextStyle(fontSize: 12)),
                  onPressed: _openImportScreen,
                ),
              ],
            ),
          ),
        ),

        if (_pendingPlaces.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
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
            ),
          )
        else
          ..._pendingPlaces.map((p) {
            final isGoogle = p.source == 'GOOGLE_PLACES';
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              elevation: 0.5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: isGoogle ? Colors.blue.shade200 : Colors.orange.shade200),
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
                        Row(
                          children: [
                            if (isGoogle) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                margin: const EdgeInsets.only(right: 6),
                                decoration: BoxDecoration(color: Colors.blue.shade100, borderRadius: BorderRadius.circular(6)),
                                child: const Text('GOOGLE', style: TextStyle(color: Colors.blue, fontSize: 10, fontWeight: FontWeight.bold)),
                              ),
                            ],
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(color: Colors.orange.shade100, borderRadius: BorderRadius.circular(8)),
                              child: const Text('PENDING', style: TextStyle(color: Colors.orange, fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                          ],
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
          }),
      ],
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

  // ── Tab 3: Lengkapi Atribut (Untagged) ───────────────────────────────────────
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

  // ── Tab 4: Moderasi Laporan ─────────────────────────────────────────────────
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

  // ── Tab 5: Pengaturan Bobot & Akun ──────────────────────────────────────────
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

  void _openUsersPage() => _openSubPage('Kelola Pengguna', _buildUsersTab);

  void _openReportsPage() => _openSubPage('Moderasi Laporan', _buildReportsTab);

  void _openSubPage(String title, Widget Function() bodyBuilder) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'Segarkan Data',
                onPressed: _loadAll,
              ),
            ],
          ),
          body: ValueListenableBuilder<int>(
            valueListenable: _subPageVersion,
            builder: (_, __, ___) => bodyBuilder(),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _subPageVersion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_currentTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        actions: [
          IconButton(
            icon: const Icon(Icons.people_outline),
            tooltip: 'Kelola Pengguna',
            onPressed: _openUsersPage,
          ),
          IconButton(
            icon: Badge(
              isLabelVisible: _reports.isNotEmpty,
              label: Text('${_reports.length}'),
              child: const Icon(Icons.shield_outlined),
            ),
            tooltip: 'Moderasi Laporan',
            onPressed: _openReportsPage,
          ),
          if (_currentIndex == 1)
            IconButton(
              icon: const Icon(Icons.cloud_download_outlined),
              tooltip: 'Import dari Google Places',
              onPressed: _openImportScreen,
            ),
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
