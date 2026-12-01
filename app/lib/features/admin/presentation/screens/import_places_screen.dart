import 'package:flutter/material.dart';
import '../../data/admin_service.dart';
import '../widgets/import_places_widgets.dart';

class ImportPlacesScreen extends StatefulWidget {
  const ImportPlacesScreen({super.key});

  @override
  State<ImportPlacesScreen> createState() => _ImportPlacesScreenState();
}

class _ImportPlacesScreenState extends State<ImportPlacesScreen> {
  final _service = AdminService();
  final _keywordController = TextEditingController(text: 'nasi krawu');
  String _selectedCity = 'Gresik';
  final List<String> _cities = ['Surabaya', 'Sidoarjo', 'Gresik'];

  bool _loadingPreview = false;
  bool _committing = false;
  bool _isDemoMode = false;
  bool _isOsmMode = false;
  String? _errorMessage;

  List<Map<String, dynamic>> _items = [];
  final Set<String> _selectedPlaceIds = {};

  @override
  void dispose() {
    _keywordController.dispose();
    super.dispose();
  }

  Future<void> _fetchPreview({bool demo = false, String? source}) async {
    final keyword = _keywordController.text.trim();
    if (keyword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan kata kunci pencarian kuliner')),
      );
      return;
    }

    setState(() {
      _loadingPreview = true;
      _errorMessage = null;
      _items = [];
      _selectedPlaceIds.clear();
      _isDemoMode = demo;
      _isOsmMode = source == 'osm';
    });

    try {
      Map<String, dynamic> res;
      try {
        res = await _service.previewImportPlaces(
          city: _selectedCity,
          keywords: [keyword],
          demo: demo,
          source: source,
        );
      } catch (e) {
        if (!demo && source == null && (e.toString().contains('503') || e.toString().contains('GOOGLE_PLACES_API_KEY'))) {
          res = await _service.previewImportPlaces(
            city: _selectedCity,
            keywords: [keyword],
            source: 'osm',
          );
        } else {
          rethrow;
        }
      }

      final rawItems = (res['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();

      setState(() {
        _items = rawItems;
        _isDemoMode = res['isDemo'] == true || demo;
        _isOsmMode = res['source'] == 'osm';
        if (_items.isEmpty && _isOsmMode) {
          _errorMessage = 'Tidak ditemukan tempat "$keyword" di $_selectedCity pada OpenStreetMap. Coba kata kunci yang lebih umum (misal: bebek, soto, bakso, rawon, cafe).';
        }
        for (final item in _items) {
          if (item['isDuplicate'] != true) {
            _selectedPlaceIds.add(item['googlePlaceId'] as String);
          }
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().contains('503') || e.toString().contains('GOOGLE_PLACES_API_KEY')
            ? 'GOOGLE_PLACES_API_KEY belum dikonfigurasi di file .env backend server.'
            : 'Gagal mengambil data tempat: $e';
      });
    } finally {
      if (mounted) setState(() => _loadingPreview = false);
    }
  }

  Future<void> _commitSelected() async {
    final selectedList = _items.where((item) => _selectedPlaceIds.contains(item['googlePlaceId'])).toList();
    if (selectedList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih minimal 1 tempat untuk diimpor')),
      );
      return;
    }

    setState(() => _committing = true);
    try {
      final keyword = _keywordController.text.trim();
      final res = await _service.commitImportPlaces(
        city: _selectedCity,
        keywords: [keyword],
        selectedItems: selectedList,
      );
      final imported = res['imported'] ?? selectedList.length;
      final skipped = res['skipped'] ?? 0;

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green.shade700,
            content: Text('Sukses: $imported tempat berhasil diimpor! ($skipped dilewati karena duplikat)'),
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menyimpan hasil import: $e')));
      }
    } finally {
      if (mounted) setState(() => _committing = false);
    }
  }

  void _selectAllNew() {
    setState(() {
      for (final item in _items) {
        if (item['isDuplicate'] != true) _selectedPlaceIds.add(item['googlePlaceId'] as String);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalCount = _items.length;
    final dupCount = _items.where((i) => i['isDuplicate'] == true).length;
    final newCount = totalCount - dupCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Import Google Places', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
      ),
      body: Column(
        children: [
          ImportSearchForm(
            selectedCity: _selectedCity,
            cities: _cities,
            keywordController: _keywordController,
            loadingPreview: _loadingPreview,
            onCityChanged: (val) => setState(() => _selectedCity = val),
            onSearch: _fetchPreview,
          ),
          if (_errorMessage != null)
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.amber.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline, color: Colors.amber.shade900),
                      const SizedBox(width: 10),
                      Expanded(child: Text(_errorMessage!, style: TextStyle(fontSize: 13, color: Colors.amber.shade900))),
                    ],
                  ),
                  if (_errorMessage!.contains('GOOGLE_PLACES_API_KEY')) ...[
                    const SizedBox(height: 12),
                    FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(backgroundColor: Colors.amber.shade100, foregroundColor: Colors.amber.shade900),
                      onPressed: _loadingPreview ? null : () => _fetchPreview(demo: true),
                      icon: const Icon(Icons.play_circle_outline, size: 18),
                      label: const Text('Coba dengan Data Simulasi (Mode Demo)', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ],
              ),
            ),
          if (_items.isNotEmpty) ImportSourceBanners(isOsmMode: _isOsmMode, isDemoMode: _isDemoMode),
          if (_items.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text('Ditemukan: $totalCount ($newCount baru, $dupCount duplikat)',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
                  Row(
                    children: [
                      TextButton(onPressed: _selectAllNew, style: TextButton.styleFrom(visualDensity: VisualDensity.compact), child: const Text('Pilih Baru', style: TextStyle(fontSize: 12))),
                      TextButton(onPressed: () => setState(() => _selectedPlaceIds.clear()), style: TextButton.styleFrom(visualDensity: VisualDensity.compact), child: const Text('Batal Semua', style: TextStyle(fontSize: 12))),
                    ],
                  ),
                ],
              ),
            ),
          Expanded(
            child: _loadingPreview
                ? const Center(child: CircularProgressIndicator())
                : _items.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.cloud_download_outlined, size: 56, color: Colors.grey.shade400),
                            const SizedBox(height: 12),
                            const Text('Belum ada data pratinjau', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.grey)),
                            const SizedBox(height: 4),
                            const Text('Pilih kota dan kata kunci lalu tekan "Cari & Pratinjau".', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        itemCount: _items.length,
                        itemBuilder: (_, index) {
                          final item = _items[index];
                          final id = item['googlePlaceId'] as String;
                          return ImportPreviewItemCard(
                            item: item,
                            isSelected: _selectedPlaceIds.contains(id),
                            onChanged: (val) {
                              setState(() {
                                if (val == true) {
                                  _selectedPlaceIds.add(id);
                                } else {
                                  _selectedPlaceIds.remove(id);
                                }
                              });
                            },
                          );
                        },
                      ),
          ),
          if (_items.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, -2))],
              ),
              child: SafeArea(
                child: SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: Colors.green.shade700),
                    onPressed: _committing || _selectedPlaceIds.isEmpty ? null : _commitSelected,
                    icon: _committing
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.save_alt),
                    label: Text(
                      _committing ? 'Mengimpor Tempat...' : 'Impor ${_selectedPlaceIds.length} Tempat Terpilih',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
