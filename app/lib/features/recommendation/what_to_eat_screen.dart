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
    'Manis',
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

                  // Tombol Aksi
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _isLoading ? null : _fetchResults,
                          icon: const Icon(Icons.search),
                          label: const Text('Cari 3 Pilihan'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      RotationTransition(
                        turns: _spinCtrl,
                        child: IconButton.filledTonal(
                          tooltip: 'Acak Pilihan',
                          icon: const Icon(Icons.casino_outlined),
                          onPressed: _isLoading ? null : _pickRandom,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // ── Hasil Rekomendasi ────────────────────────────────────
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
            _buildRecommendationCard(context, _randomResult!, isTop: true),
          ] else if (_results.isNotEmpty) ...[
            Text(
              '3 Pilihan Terbaik Untukmu',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ..._results.asMap().entries.map((entry) {
              return _buildRecommendationCard(context, entry.value, isTop: entry.key == 0);
            }),
          ] else
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text(
                  'Tekan "Cari 3 Pilihan" atau tombol dadu 🎲 untuk rekomendasi instan!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRecommendationCard(
    BuildContext context,
    RecommendationModel item, {
    bool isTop = false,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final place = item.place;

    return Card(
      elevation: isTop ? 3 : 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: isTop ? BorderSide(color: scheme.primary, width: 1.5) : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/places/${place.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Placeholder Foto / Ikon
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.restaurant, color: scheme.onPrimaryContainer, size: 30),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          place.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              place.distanceFormatted,
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            if (item.travelTimeFormatted.isNotEmpty) ...[
                              const Text(' • ', style: TextStyle(color: Colors.grey)),
                              Text(
                                item.travelTimeFormatted,
                                style: TextStyle(fontSize: 12, color: scheme.primary, fontWeight: FontWeight.bold),
                              ),
                            ],
                            const Text(' • ', style: TextStyle(color: Colors.grey)),
                            Text(
                              place.isOpen ? 'Buka' : 'Tutup',
                              style: TextStyle(
                                fontSize: 12,
                                color: place.isOpen ? Colors.green : Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          place.priceRangeFormatted,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (item.explanation.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.lightbulb_outline, size: 16, color: scheme.primary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          item.explanation,
                          style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
