import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../onboarding/data/onboarding_service.dart';
import '../../domain/recommendation_model.dart';
import '../providers/recommendation_providers.dart';
import '../widgets/what_to_eat_result_card.dart';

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
    'Semua', 'Kuah', 'Pedas', 'Cemilan Manis', 'Camilan', 'Rawon', 'Soto', 'Bebek',
  ];

  @override
  void initState() {
    super.initState();
    _spinCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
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
          SnackBar(content: Text('Gagal mencari rekomendasi: ${extractErrorMessage(e)}')),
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
          SnackBar(content: Text('Gagal mengacak tempat: ${extractErrorMessage(e)}')),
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
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                        onSelected: (_) {
                          setState(() {
                            _selectedPref = pref == 'Semua' ? null : pref;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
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
            WhatToEatResultCard(item: _randomResult!, rankNumber: 1),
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
              return WhatToEatResultCard(item: entry.value, rankNumber: entry.key + 1);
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
        backgroundColor: const Color(0xFF2E6B4D),
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      onPressed: _isLoading ? null : _pickRandom,
      icon: RotationTransition(turns: _spinCtrl, child: const Icon(Icons.casino_outlined, size: 20)),
      label: const Text('Acak saja!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
    );
  }
}
