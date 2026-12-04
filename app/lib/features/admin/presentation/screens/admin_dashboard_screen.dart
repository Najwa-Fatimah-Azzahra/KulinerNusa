import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/models/place_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../data/admin_service.dart';
import '../tabs/admin_attributes_tab.dart';
import '../tabs/admin_config_tab.dart';
import '../tabs/admin_stats_tab.dart';
import '../tabs/admin_verify_tab.dart';
import '../widgets/admin_attributes_form.dart';
import '../widgets/admin_dashboard_chrome.dart';
import '../widgets/admin_dialogs.dart';
import 'import_places_screen.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  int _currentIndex = 0;
  String _pendingFilter = 'ALL';
  final _service = AdminService();
  final _subPageVersion = ValueNotifier<int>(0);

  bool _loading = false;
  Map<String, dynamic> _stats = {};
  List<PlaceModel> _pendingPlaces = [];
  List<PlaceModel> _untaggedPlaces = [];
  List<Map<String, dynamic>> _reports = [];
  List<Map<String, dynamic>> _users = [];
  String _userSearchQuery = '';

  int _untaggedIndex = 0;
  final _attrForm = AdminAttributesFormState();
  bool _savingAttr = false;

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
    _untaggedIndex = idx.clamp(0, _untaggedPlaces.length - 1);
    _attrForm.loadFromPlace(_untaggedPlaces[_untaggedIndex]);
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
          if (_untaggedPlaces.isNotEmpty) _initUntaggedForm(_untaggedIndex);
          _subPageVersion.value++;
        });
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memuat data admin: $e')));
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

  int get _taggedCount => (_stats['taggedPlaces'] as num?)?.toInt() ?? 0;
  int get _untaggedTotalCount => (_stats['untaggedPlaces'] as num?)?.toInt() ?? _untaggedPlaces.length;
  int get _totalPlacesCount => (_stats['totalPlaces'] as num?)?.toInt() ?? (_taggedCount + _untaggedPlaces.length);

  String get _currentTitle => switch (_currentIndex) {
        1 => 'Verifikasi tempat',
        2 => 'Lengkapi atribut',
        3 => 'Bobot skor rekomendasi',
        _ => 'Halo, ${ref.read(authControllerProvider).user?.name ?? 'Administrator'}',
      };

  String get _currentSubtitle => switch (_currentIndex) {
        0 => 'Dashboard Admin',
        1 => '${_pendingPlaces.length} menunggu',
        2 => _untaggedPlaces.isEmpty ? '0 tempat' : '$_taggedCount dari $_totalPlacesCount selesai',
        3 => 'Total harus 100%',
        _ => '',
      };

  Future<void> _openImportScreen() async {
    final imported = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const ImportPlacesScreen()));
    if (imported == true) _loadAll();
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

  Future<void> _saveAndNextUntagged(String placeId) async {
    setState(() => _savingAttr = true);
    try {
      await _service.updatePlaceTags(placeId, _attrForm.toPayload());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Atribut tempat berhasil disimpan!'), backgroundColor: Color(0xFF2E6B4D)));
        final u = await _service.getUntaggedPlaces();
        final s = await _service.getStats();
        if (mounted) {
          setState(() {
            _untaggedPlaces = u;
            _stats = s;
            if (_untaggedPlaces.isNotEmpty) {
              if (_untaggedIndex >= _untaggedPlaces.length) _untaggedIndex = 0;
              _initUntaggedForm(_untaggedIndex);
            }
          });
        }
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menyimpan atribut: $e')));
    } finally {
      if (mounted) setState(() => _savingAttr = false);
    }
  }

  Future<void> _saveConfig() async {
    try {
      await _service.updateConfig({'taste': _wTaste, 'weather': _wWeather, 'time': _wTime, 'distance': _wDistance, 'budget': _wBudget});
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Konfigurasi bobot berhasil disimpan!')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menyimpan bobot: $e')));
    }
  }

  void _openUsersPage() => openAdminUsersPage(
        context: context,
        service: _service,
        version: _subPageVersion,
        getUsers: () => _users,
        currentUserId: ref.read(authControllerProvider).user?.id,
        onSearchChanged: _searchUsers,
        onRefresh: _loadAll,
      );

  void _openReportsPage() => openAdminReportsPage(
        context: context,
        service: _service,
        version: _subPageVersion,
        getReports: () => _reports,
        onRefresh: _loadAll,
      );

  @override
  void dispose() {
    _subPageVersion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AdminDashboardAppBar(
        title: _currentTitle,
        subtitle: _currentSubtitle,
        reportsCount: _reports.length,
        onOpenUsers: _openUsersPage,
        onOpenReports: _openReportsPage,
        onOpenImport: _openImportScreen,
        onRefresh: _loadAll,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : IndexedStack(
              index: _currentIndex,
              children: [
                AdminStatsTab(
                  stats: _stats,
                  pendingCount: _pendingPlaces.length,
                  untaggedCount: _untaggedTotalCount,
                  reportsCount: _reports.length,
                  onSwitchTab: (idx) => setState(() => _currentIndex = idx),
                  onOpenUsers: _openUsersPage,
                  onOpenReports: _openReportsPage,
                  onOpenImport: _openImportScreen,
                ),
                AdminVerifyTab(
                  pendingPlaces: _pendingPlaces,
                  pendingFilter: _pendingFilter,
                  onFilterChanged: (v) => setState(() => _pendingFilter = v),
                  onVerifyPlace: _verifyPlace,
                  onRejectPlace: _rejectPlace,
                  onOpenImport: _openImportScreen,
                ),
                AdminAttributesTab(
                  untaggedPlaces: _untaggedPlaces,
                  untaggedIndex: _untaggedIndex,
                  taggedCount: _taggedCount,
                  totalCount: _totalPlacesCount,
                  form: _attrForm,
                  savingAttr: _savingAttr,
                  onChanged: () => setState(() {}),
                  onBackToStats: () => setState(() => _currentIndex = 0),
                  onAddPhoto: () => showPickAttrPhotoSheet(context: context, onPhotoPicked: (b64) => setState(() => _attrForm.photos.add(b64))),
                  onEditPrice: () => showEditPriceRangeDialog(
                    context: context,
                    priceMin: _attrForm.priceMin,
                    priceMax: _attrForm.priceMax,
                    onSave: (min, max) => setState(() {
                      _attrForm.priceMin = min;
                      _attrForm.priceMax = max;
                    }),
                  ),
                  onSkip: () {
                    if (_untaggedPlaces.isEmpty) return;
                    setState(() {
                      _untaggedIndex = (_untaggedIndex + 1) % _untaggedPlaces.length;
                      _initUntaggedForm(_untaggedIndex);
                    });
                  },
                  onSaveAndNext: _saveAndNextUntagged,
                ),
                AdminConfigTab(
                  wTaste: _wTaste,
                  wWeather: _wWeather,
                  wTime: _wTime,
                  wDistance: _wDistance,
                  wBudget: _wBudget,
                  onTasteChanged: (v) => setState(() => _wTaste = v),
                  onWeatherChanged: (v) => setState(() => _wWeather = v),
                  onTimeChanged: (v) => setState(() => _wTime = v),
                  onDistanceChanged: (v) => setState(() => _wDistance = v),
                  onBudgetChanged: (v) => setState(() => _wBudget = v),
                  onSaveConfig: _saveConfig,
                  onLogout: () async {
                    final router = GoRouter.of(context);
                    await ref.read(authControllerProvider.notifier).logout();
                    if (mounted) router.go('/login');
                  },
                ),
              ],
            ),
      bottomNavigationBar: AdminDashboardNavBar(
        currentIndex: _currentIndex,
        pendingCount: _pendingPlaces.length,
        untaggedCount: _untaggedTotalCount,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
      ),
    );
  }
}
