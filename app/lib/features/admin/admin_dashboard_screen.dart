import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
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
  String _pendingFilter = 'ALL'; // ALL, USER, IMPORT
  final _service = AdminService();
  final _subPageVersion = ValueNotifier<int>(0);

  bool _loading = false;
  Map<String, dynamic> _stats = {};
  List<PlaceModel> _pendingPlaces = [];
  List<PlaceModel> _untaggedPlaces = [];
  List<Map<String, dynamic>> _reports = [];
  List<Map<String, dynamic>> _users = [];
  String _userSearchQuery = '';

  // Lengkapi Atribut Form State (Mockup Page 2)
  int _untaggedIndex = 0;
  String _attrType = 'makanan_berat';
  bool _attrKuah = false;
  bool _attrDingin = false;
  bool _attrHangat = false;
  bool _attrBerat = false;
  bool _attrRingan = false;
  int _attrPedas = 0;
  int _attrManis = 0;
  int _attrGurih = 0;
  bool _attrSarapan = false;
  bool _attrSiang = false;
  bool _attrMalam = false;
  bool _attrCamilan = false;
  int _attrPriceMin = 8000;
  int _attrPriceMax = 18000;
  List<String> _attrPhotos = [];
  bool _savingAttr = false;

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

  void _initUntaggedForm(int idx) {
    if (_untaggedPlaces.isEmpty) return;
    final clamped = idx.clamp(0, _untaggedPlaces.length - 1);
    final p = _untaggedPlaces[clamped];
    _untaggedIndex = clamped;
    _attrType = (p.type.isNotEmpty && ['makanan_berat', 'camilan', 'minuman'].contains(p.type))
        ? p.type
        : 'makanan_berat';
    _attrKuah = p.kuah;
    _attrDingin = p.dingin;
    _attrHangat = p.hangat;
    _attrBerat = p.berat;
    _attrRingan = p.ringan;
    _attrPedas = p.pedas.clamp(0, 3);
    _attrManis = p.manis.clamp(0, 3);
    _attrGurih = p.gurih.clamp(0, 3);
    _attrSarapan = p.mealSarapan;
    _attrSiang = p.mealSiang;
    _attrMalam = p.mealMalam;
    _attrCamilan = p.mealCamilan;
    _attrPriceMin = p.priceMin > 0 ? p.priceMin : 8000;
    _attrPriceMax = p.priceMax > 0 ? p.priceMax : 18000;
    _attrPhotos = List<String>.from(p.photoUrls);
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
          if (_untaggedPlaces.isNotEmpty) {
            _initUntaggedForm(_untaggedIndex);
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
        return 'Dashboard Admin';
      case 1:
        return 'Verifikasi tempat';
      case 2:
        return 'Lengkapi atribut';
      case 3:
        return 'Bobot skor rekomendasi';
      default:
        return 'Dashboard Admin';
    }
  }

  String get _currentSubtitle {
    switch (_currentIndex) {
      case 0:
        return 'Halo, Administrator';
      case 1:
        return '${_pendingPlaces.length} menunggu';
      case 2:
        return _untaggedPlaces.isEmpty
            ? '0 tempat'
            : '${_untaggedIndex + 1} dari ${_untaggedPlaces.length} tempat';
      case 3:
        return 'Total harus 100%';
      default:
        return '';
    }
  }

  BoxDecoration _elevatedCardDecoration({Color? color, List<Color>? gradientColors, Color? borderColor}) {
    return BoxDecoration(
      color: gradientColors == null ? (color ?? Colors.white) : null,
      gradient: gradientColors != null
          ? LinearGradient(
              colors: gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            )
          : null,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: borderColor ?? const Color(0xFFEDE6DC)),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF3E2723).withValues(alpha: 0.06),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  // ── Tab 0: Ringkasan & KPI (Sesuai Mockup) ──────────────────────────────────
  Widget _buildStatsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 4 Kartu KPI Pastel Gradasi & Timbul (2x2 Grid)
        Row(
          children: [
            _buildStatCard(
              label: 'Pengguna',
              value: '${_stats['totalUsers'] ?? 0}',
              sublabel: 'Akun terdaftar',
              icon: Icons.people_outline,
              accent: const Color(0xFF1D5FB8),
              gradientColors: const [Color(0xFFEAF3FE), Color(0xFFF6FAFF)],
              onTap: _openUsersPage,
            ),
            const SizedBox(width: 12),
            _buildStatCard(
              label: 'Tempat',
              value: '${_stats['totalPlaces'] ?? 0}',
              sublabel: 'Kuliner terdata',
              icon: Icons.location_on_outlined,
              accent: const Color(0xFF2E6B4D),
              gradientColors: const [Color(0xFFE8F5EE), Color(0xFFF5FBF7)],
              onTap: () => setState(() => _currentIndex = 2),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildStatCard(
              label: 'Ulasan',
              value: '${_stats['totalReviews'] ?? 0}',
              sublabel: '${_reports.length} dilaporkan',
              icon: Icons.chat_bubble_outline,
              accent: const Color(0xFF6B3FA0),
              gradientColors: const [Color(0xFFF3EEFA), Color(0xFFFAF8FD)],
              onTap: _openReportsPage,
            ),
            const SizedBox(width: 12),
            _buildStatCard(
              label: 'Menunggu',
              value: '${_stats['pendingPlaces'] ?? _pendingPlaces.length}',
              sublabel: 'Perlu verifikasi',
              icon: Icons.access_time,
              accent: const Color(0xFFC84825),
              gradientColors: const [Color(0xFFFDF0E9), Color(0xFFFFF8F4)],
              onTap: () => setState(() => _currentIndex = 1),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // ── Kartu "Perlu perhatian" (Timbul) ──────────────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: _elevatedCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Perlu perhatian',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2D2522)),
              ),
              const SizedBox(height: 12),
              _buildAttentionRow(
                icon: Icons.access_time,
                iconBg: const Color(0xFFFDF0E9),
                iconColor: const Color(0xFFC84825),
                title: 'Menunggu verifikasi',
                subtitle: 'Tempat baru dari pengguna dan import',
                count: _pendingPlaces.length,
                badgeColor: const Color(0xFFC84825),
                onTap: () => setState(() => _currentIndex = 1),
              ),
              const Divider(height: 18, color: Color(0xFFF2ECE4)),
              _buildAttentionRow(
                icon: Icons.local_offer_outlined,
                iconBg: const Color(0xFFF3EEFA),
                iconColor: const Color(0xFF6B3FA0),
                title: 'Atribut belum lengkap',
                subtitle: 'Berkuah, pedas, waktu cocok',
                count: _untaggedPlaces.length,
                badgeColor: const Color(0xFF6B3FA0),
                onTap: () => setState(() => _currentIndex = 2),
              ),
              const Divider(height: 18, color: Color(0xFFF2ECE4)),
              _buildAttentionRow(
                icon: Icons.flag_outlined,
                iconBg: const Color(0xFFFCECEC),
                iconColor: const Color(0xFFB92B27),
                title: 'Laporan ulasan',
                subtitle: 'Perlu dimoderasi',
                count: _reports.length,
                badgeColor: const Color(0xFFB92B27),
                onTap: _openReportsPage,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // ── Terpopuler minggu ini (Sesuai Mockup Page 1) ──────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: _elevatedCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Terpopuler minggu ini',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2D2522)),
              ),
              const SizedBox(height: 14),
              _buildPopularRow(
                rank: 1,
                name: 'Rawon Setan',
                city: 'Surabaya',
                count: 214,
                progress: 0.88,
                color: const Color(0xFFC84825),
              ),
              const SizedBox(height: 14),
              _buildPopularRow(
                rank: 2,
                name: 'Lontong Balap Rajawali',
                city: 'Surabaya',
                count: 187,
                progress: 0.74,
                color: const Color(0xFF1D5FB8),
              ),
              const SizedBox(height: 14),
              _buildPopularRow(
                rank: 3,
                name: 'Nasi Krawu Buk Marjani',
                city: 'Gresik',
                count: 152,
                progress: 0.60,
                color: const Color(0xFF2E6B4D),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // ── Kartu Aksi Cepat Import & Kelola ──────────────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: _elevatedCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Aksi Cepat',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF2D2522)),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFC84825),
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _openImportScreen,
                  icon: const Icon(Icons.cloud_download_outlined, size: 18),
                  label: const Text('Import Tempat (OpenStreetMap / Google)', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF2E6B4D),
                        side: const BorderSide(color: Color(0xFF2E6B4D)),
                        minimumSize: const Size.fromHeight(42),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _openUsersPage,
                      icon: const Icon(Icons.people_outline, size: 16),
                      label: const Text('Kelola Pengguna', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF6B3FA0),
                        side: const BorderSide(color: Color(0xFF6B3FA0)),
                        minimumSize: const Size.fromHeight(42),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _openReportsPage,
                      icon: const Icon(Icons.shield_outlined, size: 16),
                      label: const Text('Moderasi Ulasan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildAttentionRow({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required int count,
    required Color badgeColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF2D2522))),
                  Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF7A726D))),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$count',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPopularRow({
    required int rank,
    required String name,
    required String city,
    required int count,
    required double progress,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Center(
                child: Text(
                  '$rank',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: color),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF2D2522))),
                  Text(city, style: const TextStyle(fontSize: 11, color: Color(0xFF7A726D))),
                ],
              ),
            ),
            Text(
              '$count ulasan',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Color(0xFF4A423E)),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 5,
            color: color,
            backgroundColor: color.withValues(alpha: 0.12),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String label,
    required String value,
    required String sublabel,
    required IconData icon,
    required Color accent,
    required List<Color> gradientColors,
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: _elevatedCardDecoration(
            gradientColors: gradientColors,
            borderColor: accent.withValues(alpha: 0.15),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(label, style: const TextStyle(fontSize: 13, color: Color(0xFF4A423E), fontWeight: FontWeight.w600)),
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: accent,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: Colors.white, size: 16),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: accent, height: 1.1)),
              const SizedBox(height: 4),
              Text(sublabel, style: const TextStyle(fontSize: 11, color: Color(0xFF7A726D))),
            ],
          ),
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

  // ── Tab 1: Verifikasi Tempat (Sesuai Mockup Page 3) ─────────────────────────
  Widget _buildPendingTab() {
    final userCount = _pendingPlaces.where((p) => p.source != 'GOOGLE_PLACES').length;
    final googleCount = _pendingPlaces.where((p) => p.source == 'GOOGLE_PLACES').length;
    final filtered = _pendingPlaces.where((p) {
      if (_pendingFilter == 'USER') return p.source != 'GOOGLE_PLACES';
      if (_pendingFilter == 'IMPORT') return p.source == 'GOOGLE_PLACES';
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ── Filter Pills (Semua / Pengguna / Google Places) ──────────────
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterPill('Semua (${_pendingPlaces.length})', 'ALL'),
              const SizedBox(width: 8),
              _buildFilterPill('Pengguna ($userCount)', 'USER'),
              const SizedBox(width: 8),
              _buildFilterPill('Google / OSM ($googleCount)', 'IMPORT'),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
            decoration: _elevatedCardDecoration(),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle_outline, size: 56, color: Color(0xFF2E6B4D)),
                const SizedBox(height: 12),
                const Text('Semua Tempat Sudah Diverifikasi!', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                const Text('Tidak ada antrean tempat baru pada filter ini.', style: TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(height: 16),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFFC84825)),
                  onPressed: _openImportScreen,
                  icon: const Icon(Icons.cloud_download_outlined, size: 18),
                  label: const Text('Import Tempat Baru'),
                ),
              ],
            ),
          )
        else
          ...filtered.map((p) {
            final isGoogle = p.source == 'GOOGLE_PLACES';
            final hasAttrs = p.kuah || p.hangat || p.dingin || p.pedas > 0 || p.manis > 0 || p.gurih > 0;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: _elevatedCardDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          p.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2D2522)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: isGoogle ? const Color(0xFFE6F0FA) : const Color(0xFFE8F5EE),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          isGoogle ? 'Google / OSM' : 'Pengguna',
                          style: TextStyle(
                            color: isGoogle ? const Color(0xFF1D5FB8) : const Color(0xFF2E6B4D),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('${p.address}, ${p.city}', style: const TextStyle(fontSize: 13, color: Color(0xFF7A726D))),
                  const SizedBox(height: 6),
                  Text(
                    'Atribut: ${hasAttrs ? "lengkap" : "belum lengkap"} • ${p.priceRangeFormatted}',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF4A423E)),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFA62C22),
                            side: const BorderSide(color: Color(0xFFA62C22)),
                            minimumSize: const Size.fromHeight(42),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () => _rejectPlace(p.id),
                          child: const Text('Tolak', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF2E6B4D),
                            minimumSize: const Size.fromHeight(42),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () => _verifyPlace(p.id),
                          child: const Text('Verifikasi', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  Widget _buildFilterPill(String label, String value) {
    final selected = _pendingFilter == value;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : const Color(0xFF4A423E),
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
      selected: selected,
      showCheckmark: false,
      selectedColor: const Color(0xFFC84825),
      backgroundColor: Colors.white,
      side: BorderSide(color: selected ? const Color(0xFFC84825) : const Color(0xFFE5DDD3)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      onSelected: (_) => setState(() => _pendingFilter = value),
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

  // ── Tab 2: Lengkapi Atribut (Sesuai Mockup Page 2) ─────────────────────────
  Widget _buildUntaggedTab() {
    if (_untaggedPlaces.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  color: Color(0xFFE8F5EE),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_outline, size: 48, color: Color(0xFF2E6B4D)),
              ),
              const SizedBox(height: 16),
              const Text(
                'Semua Tempat Sudah Lengkap!',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2D2522)),
              ),
              const SizedBox(height: 8),
              const Text(
                'Seluruh tempat kuliner sudah memiliki tag tipe, sifat rasa, dan atribut waktu.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF7A726D), fontSize: 13),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFC84825),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => setState(() => _currentIndex = 0),
                icon: const Icon(Icons.dashboard_outlined),
                label: const Text('Kembali ke Statistik'),
              ),
            ],
          ),
        ),
      );
    }

    final safeIndex = _untaggedIndex.clamp(0, _untaggedPlaces.length - 1);
    final p = _untaggedPlaces[safeIndex];
    final progress = (_untaggedPlaces.isEmpty) ? 0.0 : (safeIndex + 1) / _untaggedPlaces.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        // ── Progress Bar Tipis Sesuai Mockup ─────────────────────────────────
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${safeIndex + 1} dari ${_untaggedPlaces.length} tempat',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFFC84825)),
            ),
            Text(
              '${(progress * 100).toInt()}% selesai',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Color(0xFF7A726D)),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            color: const Color(0xFFC84825),
            backgroundColor: const Color(0xFFEADFD4),
          ),
        ),
        const SizedBox(height: 16),

        // ── 1. Kartu Info Tempat ─────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: _elevatedCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      p.name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF2D2522)),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF3FE),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFF1D5FB8).withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.source_outlined, size: 12, color: Color(0xFF1D5FB8)),
                        const SizedBox(width: 4),
                        Text(
                          p.source == 'GOOGLE_PLACES'
                              ? 'Google'
                              : (p.source == 'OSM' ? 'OSM' : 'Pengguna'),
                          style: const TextStyle(color: Color(0xFF1D5FB8), fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 14, color: Color(0xFF7A726D)),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${p.address} • ${p.city}',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF7A726D)),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ── 2. Kartu Foto Tempat ─────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: _elevatedCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Foto tempat',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF2D2522)),
                  ),
                  Text(
                    '${_attrPhotos.length} foto',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF7A726D)),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Foto pertama akan dijadikan cover utama rekomendasi',
                style: TextStyle(fontSize: 11, color: Color(0xFF7A726D)),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ...List.generate(
                      _attrPhotos.length,
                      (idx) => Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: _buildPhotoThumbnail(_attrPhotos[idx], idx),
                      ),
                    ),
                    InkWell(
                      onTap: _pickAttrPhoto,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAF6F1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFC84825).withValues(alpha: 0.5),
                            style: BorderStyle.solid,
                          ),
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo_outlined, color: Color(0xFFC84825), size: 24),
                            SizedBox(height: 4),
                            Text(
                              '+ Unggah',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFC84825)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ── 3. Kartu Tipe Kuliner ─────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: _elevatedCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tipe',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF2D2522)),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildChoiceChip(
                    label: 'Makanan berat',
                    selected: _attrType == 'makanan_berat',
                    onSelected: (s) {
                      if (s) setState(() => _attrType = 'makanan_berat');
                    },
                  ),
                  _buildChoiceChip(
                    label: 'Camilan',
                    selected: _attrType == 'camilan',
                    onSelected: (s) {
                      if (s) setState(() => _attrType = 'camilan');
                    },
                  ),
                  _buildChoiceChip(
                    label: 'Minuman',
                    selected: _attrType == 'minuman',
                    onSelected: (s) {
                      if (s) setState(() => _attrType = 'minuman');
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ── 4. Kartu Sifat (Colorful Comel Sesuai Mockup) ─────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: _elevatedCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Sifat',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF2D2522)),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildColorFilterChip(
                    label: 'Berkuah',
                    selected: _attrKuah,
                    activeColor: const Color(0xFF00796B),
                    activeBgColor: const Color(0xFFE0F2F1),
                    onSelected: (v) => setState(() => _attrKuah = v),
                  ),
                  _buildColorFilterChip(
                    label: 'Dingin',
                    selected: _attrDingin,
                    activeColor: const Color(0xFF1D5FB8),
                    activeBgColor: const Color(0xFFE3F2FD),
                    onSelected: (v) => setState(() => _attrDingin = v),
                  ),
                  _buildColorFilterChip(
                    label: 'Hangat',
                    selected: _attrHangat,
                    activeColor: const Color(0xFFE65100),
                    activeBgColor: const Color(0xFFFFF3E0),
                    onSelected: (v) => setState(() => _attrHangat = v),
                  ),
                  _buildColorFilterChip(
                    label: 'Berat',
                    selected: _attrBerat,
                    activeColor: const Color(0xFFC84825),
                    activeBgColor: const Color(0xFFFBE9E7),
                    onSelected: (v) => setState(() => _attrBerat = v),
                  ),
                  _buildColorFilterChip(
                    label: 'Ringan',
                    selected: _attrRingan,
                    activeColor: const Color(0xFF2E6B4D),
                    activeBgColor: const Color(0xFFE8F5E9),
                    onSelected: (v) => setState(() => _attrRingan = v),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ── 5. Kartu Profil Rasa (Pedas, Manis, Gurih) ────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: _elevatedCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Profil rasa',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF2D2522)),
              ),
              const SizedBox(height: 4),
              const Text(
                'Skala 0 (tidak ada) sampai 3 (sangat dominan)',
                style: TextStyle(fontSize: 11, color: Color(0xFF7A726D)),
              ),
              const SizedBox(height: 14),
              _buildTasteSlider(
                title: 'Pedas',
                value: _attrPedas,
                subtitle: _getTasteLabel(_attrPedas, 'pedas'),
                onChanged: (v) => setState(() => _attrPedas = v),
              ),
              const SizedBox(height: 10),
              _buildTasteSlider(
                title: 'Manis',
                value: _attrManis,
                subtitle: _getTasteLabel(_attrManis, 'manis'),
                onChanged: (v) => setState(() => _attrManis = v),
              ),
              const SizedBox(height: 10),
              _buildTasteSlider(
                title: 'Gurih',
                value: _attrGurih,
                subtitle: _getTasteLabel(_attrGurih, 'gurih'),
                onChanged: (v) => setState(() => _attrGurih = v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ── 6. Kartu Cocok Untuk (Waktu Makan) ────────────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: _elevatedCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Cocok untuk',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF2D2522)),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildColorFilterChip(
                    label: 'Sarapan',
                    selected: _attrSarapan,
                    activeColor: const Color(0xFFF57F17),
                    activeBgColor: const Color(0xFFFFF8E1),
                    onSelected: (v) => setState(() => _attrSarapan = v),
                  ),
                  _buildColorFilterChip(
                    label: 'Siang',
                    selected: _attrSiang,
                    activeColor: const Color(0xFFE65100),
                    activeBgColor: const Color(0xFFFFF3E0),
                    onSelected: (v) => setState(() => _attrSiang = v),
                  ),
                  _buildColorFilterChip(
                    label: 'Malam',
                    selected: _attrMalam,
                    activeColor: const Color(0xFF512DA8),
                    activeBgColor: const Color(0xFFEDE7F6),
                    onSelected: (v) => setState(() => _attrMalam = v),
                  ),
                  _buildColorFilterChip(
                    label: 'Camilan',
                    selected: _attrCamilan,
                    activeColor: const Color(0xFF00796B),
                    activeBgColor: const Color(0xFFE0F2F1),
                    onSelected: (v) => setState(() => _attrCamilan = v),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ── 7. Rentang Harga Estimasi ────────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: _elevatedCardDecoration(),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5EE),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.payments_outlined, color: Color(0xFF2E6B4D), size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Rentang harga per porsi', style: TextStyle(fontSize: 11, color: Color(0xFF7A726D))),
                    const SizedBox(height: 2),
                    Text(
                      'Rp ${_formatRupiah(_attrPriceMin)} - Rp ${_formatRupiah(_attrPriceMax)}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF2D2522)),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFC84825),
                  side: const BorderSide(color: Color(0xFFC84825)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                ),
                onPressed: _showEditPriceDialog,
                icon: const Icon(Icons.edit, size: 14),
                label: const Text('Ubah', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // ── 8. Tombol Aksi Bawah (Lewati & Simpan dan Lanjut) ─────────────────
        Row(
          children: [
            Expanded(
              flex: 1,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF4A423E),
                  side: const BorderSide(color: Color(0xFFD4C8BC)),
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: _skipUntagged,
                child: const Text('Lewati', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFC84825),
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: _savingAttr ? null : () => _saveAndNextUntagged(p.id),
                icon: _savingAttr
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.check, size: 18),
                label: Text(
                  _savingAttr ? 'Menyimpan...' : 'Simpan dan lanjut',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildPhotoThumbnail(String url, int index) {
    Widget imgWidget;
    if (url.startsWith('data:image')) {
      try {
        final commaIdx = url.indexOf(',');
        final base64Str = commaIdx != -1 ? url.substring(commaIdx + 1) : url;
        imgWidget = Image.memory(
          base64Decode(base64Str),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
        );
      } catch (_) {
        imgWidget = const Center(child: Icon(Icons.broken_image, color: Colors.grey));
      }
    } else if (url.startsWith('http')) {
      imgWidget = Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
      );
    } else {
      imgWidget = const Center(child: Icon(Icons.restaurant, color: Colors.grey));
    }

    return Stack(
      children: [
        Container(
          width: 84,
          height: 84,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: index == 0 ? const Color(0xFFC84825) : const Color(0xFFE5DDD3),
              width: index == 0 ? 2 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: imgWidget,
        ),
        if (index == 0)
          Positioned(
            top: 4,
            left: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFC84825),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text('Utama', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
            ),
          ),
        Positioned(
          top: 2,
          right: 2,
          child: InkWell(
            onTap: () {
              setState(() {
                _attrPhotos.removeAt(index);
              });
            },
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 14),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickAttrPhoto() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Tambah Foto Tempat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Color(0xFFC84825)),
                title: const Text('Pilih dari Galeri'),
                onTap: () async {
                  Navigator.pop(ctx);
                  final picker = ImagePicker();
                  final picked = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1024, maxHeight: 1024, imageQuality: 80);
                  if (picked != null) {
                    final bytes = await picked.readAsBytes();
                    final b64 = 'data:image/jpeg;base64,${base64Encode(bytes)}';
                    setState(() => _attrPhotos.add(b64));
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Color(0xFFC84825)),
                title: const Text('Ambil dari Kamera'),
                onTap: () async {
                  Navigator.pop(ctx);
                  final picker = ImagePicker();
                  final picked = await picker.pickImage(source: ImageSource.camera, maxWidth: 1024, maxHeight: 1024, imageQuality: 80);
                  if (picked != null) {
                    final bytes = await picked.readAsBytes();
                    final b64 = 'data:image/jpeg;base64,${base64Encode(bytes)}';
                    setState(() => _attrPhotos.add(b64));
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChoiceChip({
    required String label,
    required bool selected,
    required ValueChanged<bool> onSelected,
  }) {
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : const Color(0xFF2D2522),
          fontWeight: selected ? FontWeight.bold : FontWeight.w500,
          fontSize: 13,
        ),
      ),
      selected: selected,
      showCheckmark: false,
      selectedColor: const Color(0xFFC84825),
      backgroundColor: Colors.white,
      side: BorderSide(
        color: selected ? const Color(0xFFC84825) : const Color(0xFFE5DDD3),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      onSelected: onSelected,
    );
  }

  Widget _buildColorFilterChip({
    required String label,
    required bool selected,
    required Color activeColor,
    required Color activeBgColor,
    required ValueChanged<bool> onSelected,
  }) {
    return FilterChip(
      label: Text(
        label,
        style: TextStyle(
          color: selected ? activeColor : const Color(0xFF4A423E),
          fontWeight: selected ? FontWeight.bold : FontWeight.w500,
          fontSize: 13,
        ),
      ),
      selected: selected,
      showCheckmark: selected,
      checkmarkColor: activeColor,
      selectedColor: activeBgColor,
      backgroundColor: Colors.white,
      side: BorderSide(
        color: selected ? activeColor : const Color(0xFFE5DDD3),
        width: selected ? 1.5 : 1,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      onSelected: onSelected,
    );
  }

  Widget _buildTasteSlider({
    required String title,
    required int value,
    required String subtitle,
    required ValueChanged<int> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF2D2522))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFFDF0E9),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFC84825).withValues(alpha: 0.3)),
              ),
              child: Text(
                '$value • $subtitle',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFC84825)),
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: const Color(0xFFC84825),
            inactiveTrackColor: const Color(0xFFF3EBE2),
            thumbColor: const Color(0xFFC84825),
            overlayColor: const Color(0xFFC84825).withValues(alpha: 0.15),
            trackHeight: 6,
          ),
          child: Slider(
            value: value.toDouble(),
            min: 0,
            max: 3,
            divisions: 3,
            onChanged: (v) => onChanged(v.toInt()),
          ),
        ),
      ],
    );
  }

  String _getTasteLabel(int val, String type) {
    switch (val) {
      case 0:
        return 'Tidak';
      case 1:
        return 'Sedikit';
      case 2:
        return 'Sedang';
      case 3:
        return type == 'pedas' ? 'Sangat pedas' : (type == 'manis' ? 'Sangat manis' : 'Sangat gurih');
      default:
        return '';
    }
  }

  void _showEditPriceDialog() {
    final minCtrl = TextEditingController(text: '$_attrPriceMin');
    final maxCtrl = TextEditingController(text: '$_attrPriceMax');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah Rentang Harga', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: minCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Harga Minimum (Rp)',
                prefixText: 'Rp ',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: maxCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Harga Maksimum (Rp)',
                prefixText: 'Rp ',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFC84825)),
            onPressed: () {
              final minV = int.tryParse(minCtrl.text) ?? _attrPriceMin;
              final maxV = int.tryParse(maxCtrl.text) ?? _attrPriceMax;
              setState(() {
                _attrPriceMin = minV;
                _attrPriceMax = maxV;
              });
              Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  String _formatRupiah(int amount) {
    if (amount <= 0) return '0';
    final s = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(s[i]);
    }
    return buffer.toString();
  }

  void _skipUntagged() {
    if (_untaggedPlaces.isEmpty) return;
    setState(() {
      _untaggedIndex = (_untaggedIndex + 1) % _untaggedPlaces.length;
      _initUntaggedForm(_untaggedIndex);
    });
  }

  Future<void> _saveAndNextUntagged(String placeId) async {
    setState(() => _savingAttr = true);
    try {
      await _service.updatePlaceTags(placeId, {
        'type': _attrType,
        'kuah': _attrKuah,
        'dingin': _attrDingin,
        'hangat': _attrHangat,
        'berat': _attrBerat,
        'ringan': _attrRingan,
        'pedas': _attrPedas,
        'manis': _attrManis,
        'gurih': _attrGurih,
        'mealSarapan': _attrSarapan,
        'mealSiang': _attrSiang,
        'mealMalam': _attrMalam,
        'mealCamilan': _attrCamilan,
        'priceMin': _attrPriceMin,
        'priceMax': _attrPriceMax,
        'photos': _attrPhotos,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Atribut tempat berhasil disimpan!'),
            backgroundColor: Color(0xFF2E6B4D),
            duration: Duration(seconds: 2),
          ),
        );
        // Refresh places from backend
        final u = await _service.getUntaggedPlaces();
        final s = await _service.getStats();
        if (mounted) {
          setState(() {
            _untaggedPlaces = u;
            _stats = s;
            if (_untaggedPlaces.isNotEmpty) {
              if (_untaggedIndex >= _untaggedPlaces.length) {
                _untaggedIndex = 0;
              }
              _initUntaggedForm(_untaggedIndex);
            }
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan atribut: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingAttr = false);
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
        // ── Kartu Bobot Skor (Timbul) ────────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: _elevatedCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWeightSlider('Selera', _wTaste, (v) => setState(() => _wTaste = v)),
              _buildWeightSlider('Cuaca', _wWeather, (v) => setState(() => _wWeather = v)),
              _buildWeightSlider('Waktu makan', _wTime, (v) => setState(() => _wTime = v)),
              _buildWeightSlider('Jarak', _wDistance, (v) => setState(() => _wDistance = v)),
              _buildWeightSlider('Budget', _wBudget, (v) => setState(() => _wBudget = v)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isTotalValid ? const Color(0xFFE8F5EE) : const Color(0xFFFCECEC),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Total ${(total * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: isTotalValid ? const Color(0xFF2E6B4D) : const Color(0xFFB92B27),
                  ),
                ),
              ),
              if (!isTotalValid) ...[
                const SizedBox(height: 6),
                const Text(
                  'Total bobot wajib tepat 100% agar dapat disimpan.',
                  style: TextStyle(color: Color(0xFFB92B27), fontSize: 12),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ── Kartu Aturan Cuaca (Sesuai Mockup Page 6) ────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: _elevatedCardDecoration(),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Aturan cuaca', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF2D2522))),
              SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Hujan atau mendung', style: TextStyle(fontSize: 13, color: Color(0xFF4A423E))),
                  Text('kuah dan hangat naik', style: TextStyle(fontSize: 13, color: Color(0xFF1D5FB8), fontWeight: FontWeight.w600)),
                ],
              ),
              Divider(height: 20, color: Color(0xFFF2ECE4)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Panas 32°C ke atas', style: TextStyle(fontSize: 13, color: Color(0xFF4A423E))),
                  Text('dingin naik', style: TextStyle(fontSize: 13, color: Color(0xFFC84825), fontWeight: FontWeight.w600)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFC84825),
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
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
          child: const Text('Simpan perubahan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          icon: const Icon(Icons.logout, color: Color(0xFFA62C22)),
          label: const Text('Keluar dari Akun Admin', style: TextStyle(color: Color(0xFFA62C22), fontWeight: FontWeight.w600)),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Color(0xFFA62C22)),
            minimumSize: const Size.fromHeight(46),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: () async {
            await ref.read(authControllerProvider.notifier).logout();
            if (mounted) context.go('/login');
          },
        ),
        const SizedBox(height: 24),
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
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF2D2522))),
            Text('${(value * 100).toStringAsFixed(0)}%', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF2D2522))),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: const Color(0xFFC84825),
            inactiveTrackColor: const Color(0xFFF3EBE2),
            thumbColor: const Color(0xFFC84825),
            trackHeight: 6,
          ),
          child: Slider(
            value: value,
            min: 0.0,
            max: 1.0,
            divisions: 20,
            onChanged: onChanged,
          ),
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
      backgroundColor: const Color(0xFFFAF6F1),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(76),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFC84825), Color(0xFF963218)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  if (Navigator.of(context).canPop())
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _currentTitle,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 19),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (_currentSubtitle.isNotEmpty)
                          Text(
                            _currentSubtitle,
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.people_outline, color: Colors.white),
                    tooltip: 'Kelola Pengguna',
                    onPressed: _openUsersPage,
                  ),
                  IconButton(
                    icon: Badge(
                      isLabelVisible: _reports.isNotEmpty,
                      label: Text('${_reports.length}'),
                      child: const Icon(Icons.shield_outlined, color: Colors.white),
                    ),
                    tooltip: 'Moderasi Laporan',
                    onPressed: _openReportsPage,
                  ),
                  IconButton(
                    icon: const Icon(Icons.cloud_download_outlined, color: Colors.white),
                    tooltip: 'Import Tempat',
                    onPressed: _openImportScreen,
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh, color: Colors.white),
                    tooltip: 'Segarkan Data',
                    onPressed: _loadAll,
                  ),
                ],
              ),
            ),
          ),
        ),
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
