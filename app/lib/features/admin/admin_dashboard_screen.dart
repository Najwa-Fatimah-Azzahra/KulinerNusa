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
        return '${_untaggedPlaces.length} tempat perlu dilengkapi';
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
