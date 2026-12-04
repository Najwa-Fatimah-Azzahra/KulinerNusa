import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_chips.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/app_text_field.dart';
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
    return Scaffold(
      backgroundColor: AppColors.background,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          AppHeader.back(title: 'Makan Apa Hari Ini?'),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total Budget (Rp)', style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600, fontSize: 13)),
                        const SizedBox(height: 8),
                        AppTextField(
                          controller: _budgetCtrl,
                          keyboardType: TextInputType.number,
                          hintText: '35000',
                          prefixIcon: Icons.payments_outlined,
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Untuk Berapa Orang?', style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600, fontSize: 13)),
                                const SizedBox(height: 2),
                                Text(
                                  'Rp ${(_budgetPerPerson / 1000).toStringAsFixed(0)}rb / orang',
                                  style: const TextStyle(fontSize: 13, color: AppColors.orangeText, fontWeight: FontWeight.w800),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                _StepperButton(
                                  icon: Icons.remove,
                                  bg: AppColors.cream,
                                  fg: AppColors.brownDark,
                                  onTap: _peopleCount > 1 ? () => setState(() => _peopleCount--) : null,
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 14),
                                  child: Text('$_peopleCount', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.ink)),
                                ),
                                _StepperButton(
                                  icon: Icons.add,
                                  bg: AppColors.brown,
                                  fg: Colors.white,
                                  onTap: _peopleCount < 10 ? () => setState(() => _peopleCount++) : null,
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text('Preferensi Rasa / Menu', style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600, fontSize: 13)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _quickPrefs.map((pref) {
                            final isSelected = (_selectedPref == null && pref == 'Semua') || _selectedPref == pref;
                            return AppChip(
                              label: pref,
                              selected: isSelected,
                              variant: AppChipVariant.whatToEat,
                              onSelected: (_) => setState(() => _selectedPref = pref == 'Semua' ? null : pref),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                        PrimaryButton(
                          label: 'Cari rekomendasi',
                          icon: Icons.search,
                          onPressed: _isLoading ? null : _fetchResults,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (_isLoading)
                  const Padding(padding: EdgeInsets.symmetric(vertical: 36), child: Center(child: CircularProgressIndicator()))
                else if (_isRandom && _randomResult != null) ...[
                  const Row(
                    children: [
                      Icon(Icons.auto_awesome, color: AppColors.yellow),
                      SizedBox(width: 8),
                      Text('Pilihan Keberuntunganmu Hari Ini!', style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800, fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  WhatToEatResultCard(item: _randomResult!, rankNumber: 1),
                  const SizedBox(height: 12),
                  _buildRandomButton(),
                ] else if (_results.isNotEmpty) ...[
                  const Text('3 Rekomendasi Terbaik', style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 12),
                  ..._results.take(3).toList().asMap().entries.map((e) => WhatToEatResultCard(item: e.value, rankNumber: e.key + 1)),
                  const SizedBox(height: 12),
                  _buildRandomButton(),
                ] else ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'Tekan "Cari rekomendasi" atau "Acak saja!" di bawah untuk menu hari ini.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.muted, fontSize: 13),
                    ),
                  ),
                  _buildRandomButton(),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRandomButton() {
    return AccentButton(
      label: 'Acak saja!',
      icon: Icons.casino_outlined,
      onPressed: _isLoading ? null : _pickRandom,
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final Color bg;
  final Color fg;
  final VoidCallback? onTap;

  const _StepperButton({required this.icon, required this.bg, required this.fg, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: onTap == null ? AppColors.creamSoft : bg,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, size: 18, color: onTap == null ? AppColors.muted : fg),
        ),
      ),
    );
  }
}
