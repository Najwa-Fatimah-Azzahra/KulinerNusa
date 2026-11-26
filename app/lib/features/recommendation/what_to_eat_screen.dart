import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/recommendation_model.dart';
import '../onboarding/onboarding_service.dart';
import 'recommendation_service.dart';

final recommendationServiceProvider =
    Provider<RecommendationService>((_) => RecommendationService());

class WhatToEatScreen extends ConsumerStatefulWidget {
  const WhatToEatScreen({super.key});

  @override
  ConsumerState<WhatToEatScreen> createState() => _WhatToEatScreenState();
}

class _WhatToEatScreenState extends ConsumerState<WhatToEatScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _budgetCtrl = TextEditingController(text: '35000');
  int _peopleCount = 1;
  String? _selectedPref;
  bool _isLoading = false;
  bool _isRandom = false;
  List<RecommendationModel> _results = [];
  RecommendationModel? _randomResult;

  late AnimationController _spinCtrl;

  final List<String> _quickPrefs = [
    'Semua',
    'Kuah',
    'Pedas',
    'Cemilan Manis',
    'Camilan',
    'Rawon',
    'Soto',
    'Bebek',
  ];

  @override
  void initState() {
    super.initState();
    _spinCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  @override
  void dispose() {
    _budgetCtrl.dispose();
    _spinCtrl.dispose();
    super.dispose();
  }

  int get _budgetPerPerson {
    final total = int.tryParse(_budgetCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 35000;
    return (total / _peopleCount).round();
  }

  Future<void> _fetchResults() async {
    setState(() {
      _isLoading = true;
      _isRandom = false;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final lat = prefs.getDouble('last_lat') ?? kDefaultLat;
      final lng = prefs.getDouble('last_lng') ?? kDefaultLng;

      final total = int.tryParse(_budgetCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 35000;
      final svc = ref.read(recommendationServiceProvider);

      final list = await svc.whatToEat(
        budget: total,
        peopleCount: _peopleCount,
        lat: lat,
        lng: lng,
        preference: _selectedPref == 'Semua' ? null : _selectedPref,
      );

      setState(() {
        _results = list;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mencari rekomendasi: $e')),
        );
      }
    }
  }

  Future<void> _pickRandom() async {
    _spinCtrl.forward(from: 0.0);
    setState(() {
      _isLoading = true;
      _isRandom = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final lat = prefs.getDouble('last_lat') ?? kDefaultLat;
      final lng = prefs.getDouble('last_lng') ?? kDefaultLng;

      final total = int.tryParse(_budgetCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 35000;
      final svc = ref.read(recommendationServiceProvider);

      final pick = await svc.getRandomRecommendation(
        budget: total,
        peopleCount: _peopleCount,
        lat: lat,
        lng: lng,
      );

      setState(() {
        _randomResult = pick;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengacak tempat: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Makan Apa Hari Ini?'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Kartu Input Filter Cepat ──────────────────────────────
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Budget Total
                  Text('Total Budget (Rp)', style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _budgetCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      prefixText: 'Rp ',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 16),

                  // Jumlah Orang
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Untuk Berapa Orang?', style: Theme.of(context).textTheme.titleSmall),
                          Text(
                            'Rp ${(_budgetPerPerson / 1000).toStringAsFixed(0)}rb / orang',
                            style: TextStyle(fontSize: 12, color: scheme.primary, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          IconButton.outlined(
                            icon: const Icon(Icons.remove, size: 18),
                            onPressed: _peopleCount > 1
                                ? () => setState(() => _peopleCount--)
                                : null,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              '$_peopleCount',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                          IconButton.outlined(
                            icon: const Icon(Icons.add, size: 18),
                            onPressed: _peopleCount < 10
                                ? () => setState(() => _peopleCount++)
                                : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Preferensi Cepat
                  Text('Preferensi Rasa / Menu', style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: _quickPrefs.map((pref) {
                      final isSelected = (_selectedPref == null && pref == 'Semua') ||
                          _selectedPref == pref;
                      return ChoiceChip(
                        label: Text(pref),
                        selected: isSelected,
                        onSelected: (val) {
                          setState(() {
                            _selectedPref = pref == 'Semua' ? null : pref;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // Tombol Cari Rekomendasi (Mockup 8)
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFC84825),
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: _isLoading ? null : _fetchResults,
                    icon: const Icon(Icons.search),
                    label: const Text('Cari rekomendasi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // ── Hasil Rekomendasi (Numbered List 1, 2, 3) ────────────
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_isRandom && _randomResult != null) ...[
            Row(
              children: [
                const Icon(Icons.auto_awesome, color: Colors.amber),
                const SizedBox(width: 8),
                Text(
                  'Pilihan Keberuntunganmu Hari Ini! 🎲',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildRecommendationCard(context, _randomResult!, rankNumber: 1),
            const SizedBox(height: 16),
            _buildRandomButton(),
          ] else if (_results.isNotEmpty) ...[
            Text(
              '3 Rekomendasi Terbaik',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D2522),
                  ),
            ),
            const SizedBox(height: 12),
            ..._results.take(3).toList().asMap().entries.map((entry) {
              return _buildRecommendationCard(context, entry.value, rankNumber: entry.key + 1);
            }),
            const SizedBox(height: 16),
            _buildRandomButton(),
          ] else ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'Tekan "Cari rekomendasi" atau "Acak saja!" di bawah untuk menu hari ini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF7A726D), fontSize: 13),
                ),
              ),
            ),
            _buildRandomButton(),
          ],
        ],
      ),
    );
  }

  Widget _buildRandomButton() {
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFF2E6B4D), // Forest green sesuai mockup 8
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      onPressed: _isLoading ? null : _pickRandom,
      icon: RotationTransition(turns: _spinCtrl, child: const Icon(Icons.casino_outlined, size: 20)),
      label: const Text('Acak saja!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
    );
  }

  Widget _buildRecommendationCard(
    BuildContext context,
    RecommendationModel item, {
    int? rankNumber,
  }) {
    final place = item.place;
    const greenAccent = Color(0xFF2E6B4D);
    const greenLight = Color(0xFFE8F5EE);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFEAE5DC)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => context.push('/places/${place.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Thumbnail foto tempat ────────────────────────────
            if (place.photoUrls.isNotEmpty)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                child: Image.network(
                  place.photoUrls.first,
                  height: 130,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              )
            else
              Container(
                height: 100,
                decoration: const BoxDecoration(
                  color: Color(0xFFFBEDDF),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.restaurant_menu, color: Color(0xFFC84825), size: 36),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        place.signatureMenu.take(2).join(' • '),
                        style: const TextStyle(color: Color(0xFFC84825), fontSize: 12, fontWeight: FontWeight.w500),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Nomor Urut Lingkaran
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: const Color(0xFFC84825),
                        child: Text(
                          '${rankNumber ?? 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              place.name,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF2D2522)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Text(
                                  place.priceRangeFormatted,
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF7A726D)),
                                ),
                                if (place.distanceFormatted.isNotEmpty) ...[
                                  const Text(' • ', style: TextStyle(color: Colors.grey)),
                                  Text(
                                    place.distanceFormatted,
                                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
                    ],
                  ),
                  if (item.explanation.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    // ── Hint keterangan: warna hijau ──────────────
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: greenLight,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: greenAccent.withValues(alpha: 0.25)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.eco_outlined, size: 16, color: greenAccent),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              item.explanation,
                              style: const TextStyle(fontSize: 12, color: greenAccent, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
