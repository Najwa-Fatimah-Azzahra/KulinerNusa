import 'package:flutter/material.dart';
import 'admin_service.dart';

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
        // Otomatis fallback ke OpenStreetMap gratis bila GOOGLE_PLACES_API_KEY belum diisi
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
        // Otomatis centang yang bukan duplikat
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
    final selectedList = _items
        .where((item) => _selectedPlaceIds.contains(item['googlePlaceId']))
        .toList();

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
        Navigator.pop(context, true); // true = refresh antrean
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan hasil import: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _committing = false);
    }
  }

  void _selectAllNew() {
    setState(() {
      for (final item in _items) {
        if (item['isDuplicate'] != true) {
          _selectedPlaceIds.add(item['googlePlaceId'] as String);
        }
      }
    });
  }

  void _deselectAll() {
    setState(() {
      _selectedPlaceIds.clear();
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
          // ── Form Input Parameter Pencarian ──────────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedCity,
                        decoration: const InputDecoration(
                          labelText: 'Kota Target',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        ),
                        items: _cities
                            .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedCity = val);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: TextField(
                        controller: _keywordController,
                        decoration: const InputDecoration(
                          labelText: 'Kata Kunci Kuliner',
                          hintText: 'misal: nasi krawu, rawon',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        ),
                        onSubmitted: (_) => _fetchPreview(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _loadingPreview ? null : _fetchPreview,
                  icon: _loadingPreview
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.search),
                  label: Text(_loadingPreview ? 'Mencari ke Google Places...' : 'Cari & Pratinjau Tempat'),
                ),
              ],
            ),
          ),

          // ── Error / Info Alert ──────────────────────────────────────────────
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
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(fontSize: 13, color: Colors.amber.shade900),
                        ),
                      ),
                    ],
                  ),
                  if (_errorMessage!.contains('GOOGLE_PLACES_API_KEY')) ...[
                    const SizedBox(height: 12),
                    FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.amber.shade100,
                        foregroundColor: Colors.amber.shade900,
                      ),
                      onPressed: _loadingPreview ? null : () => _fetchPreview(demo: true),
                      icon: const Icon(Icons.play_circle_outline, size: 18),
                      label: const Text('Coba dengan Data Simulasi (Mode Demo)', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ],
              ),
            ),

          // ── Banner Mode OpenStreetMap (Gratis) ────────────────────────────
          if (_isOsmMode && _items.isNotEmpty)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5EE),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF2E6B4D).withValues(alpha: 0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.public, size: 16, color: Color(0xFF2E6B4D)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Terhubung otomatis ke OpenStreetMap (Gratis) — menampilkan tempat makan asli di area target.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF2E6B4D), fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),

          // ── Banner Mode Demo ────────────────────────────────────────────────
          if (_isDemoMode && _items.isNotEmpty)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.lightbulb_outline, size: 16, color: Colors.blue.shade800),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Mode Simulasi: Data Google Places disimulasikan agar dapat diuji tanpa API Key berbayar.',
                      style: TextStyle(fontSize: 11, color: Colors.blue.shade900),
                    ),
                  ),
                ],
              ),
            ),

          // ── Header Ringkasan Pratinjau ──────────────────────────────────────
          if (_items.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Ditemukan: $totalCount ($newCount baru, $dupCount duplikat)',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                  Row(
                    children: [
                      TextButton(
                        onPressed: _selectAllNew,
                        style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                        child: const Text('Pilih Baru', style: TextStyle(fontSize: 12)),
                      ),
                      TextButton(
                        onPressed: _deselectAll,
                        style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                        child: const Text('Batal Semua', style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          // ── Daftar Tempat Hasil Pencarian ───────────────────────────────────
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
                            const Text(
                              'Belum ada data pratinjau',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.grey),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Pilih kota dan kata kunci lalu tekan "Cari & Pratinjau".',
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        itemCount: _items.length,
                        itemBuilder: (context, index) {
                          final item = _items[index];
                          final id = item['googlePlaceId'] as String;
                          final name = item['name'] as String? ?? 'Tanpa Nama';
                          final address = item['address'] as String? ?? '-';
                          final isDup = item['isDuplicate'] == true;
                          final rating = item['googleRating'];
                          final suggestedTags = (item['suggestedTags'] as List<dynamic>? ?? []).cast<String>();
                          final isSelected = _selectedPlaceIds.contains(id);

                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            elevation: 0.5,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(
                                color: isDup ? Colors.red.shade200 : (isSelected ? Colors.indigo.shade300 : Colors.grey.shade300),
                                width: isSelected ? 1.5 : 1,
                              ),
                            ),
                            color: isDup ? Colors.grey.shade50 : (isSelected ? Colors.indigo.shade50.withValues(alpha: 0.3) : Colors.white),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Checkbox(
                                    value: isSelected,
                                    onChanged: isDup
                                        ? null
                                        : (bool? val) {
                                            setState(() {
                                              if (val == true) {
                                                _selectedPlaceIds.add(id);
                                              } else {
                                                _selectedPlaceIds.remove(id);
                                              }
                                            });
                                          },
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                name,
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 14,
                                                  color: isDup ? Colors.grey.shade700 : Colors.black87,
                                                ),
                                              ),
                                            ),
                                            if (isDup)
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: Colors.red.shade100,
                                                  borderRadius: BorderRadius.circular(6),
                                                ),
                                                child: const Text(
                                                  'Duplikat',
                                                  style: TextStyle(fontSize: 10, color: Colors.red, fontWeight: FontWeight.bold),
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          address,
                                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            if (rating != null) ...[
                                              const Icon(Icons.star, size: 13, color: Colors.amber),
                                              const SizedBox(width: 2),
                                              Text('$rating', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                              const SizedBox(width: 10),
                                            ],
                                            if (suggestedTags.isNotEmpty) ...[
                                              const Text('Usulan: ', style: TextStyle(fontSize: 11, color: Colors.grey)),
                                              Wrap(
                                                spacing: 4,
                                                children: suggestedTags
                                                    .map(
                                                      (tag) => Container(
                                                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                                        decoration: BoxDecoration(
                                                          color: Colors.teal.shade50,
                                                          borderRadius: BorderRadius.circular(4),
                                                          border: Border.all(color: Colors.teal.shade200),
                                                        ),
                                                        child: Text(
                                                          tag,
                                                          style: TextStyle(fontSize: 9, color: Colors.teal.shade800),
                                                        ),
                                                      ),
                                                    )
                                                    .toList(),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),

          // ── Bottom Action Button: Commit Import ─────────────────────────────
          if (_items.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, -2)),
                ],
              ),
              child: SafeArea(
                child: SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: Colors.green.shade700),
                    onPressed: _committing || _selectedPlaceIds.isEmpty ? null : _commitSelected,
                    icon: _committing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.save_alt),
                    label: Text(
                      _committing
                          ? 'Mengimpor Tempat...'
                          : 'Impor ${_selectedPlaceIds.length} Tempat Terpilih',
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
