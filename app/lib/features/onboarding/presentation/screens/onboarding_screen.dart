import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../providers/onboarding_controller.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  Future<void> _handleStart(BuildContext context, OnboardingController c) async {
    final ok = await c.submit();
    if (!ok || !context.mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(onboardingControllerProvider);
    final c = ref.read(onboardingControllerProvider.notifier);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: context.canPop()
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: Color(0xFF2D2522)),
                onPressed: () => context.pop(),
              )
            : null,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header Preferensimu (Mockup 4) ────────────────────
              const Text(
                'Preferensimu',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D2522),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Agar rekomendasi pertama langsung pas',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF7A726D),
                ),
              ),
              const SizedBox(height: 24),

              // ── 1. Level Pedas ──────────────────────────────────
              _sectionTitle('Level pedas'),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < kSpiceOptions.length; i++) ...[
                      ChoiceChip(
                        label: Text(
                          kSpiceOptions[i],
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: s.spiceLevel == i ? FontWeight.bold : FontWeight.normal,
                            color: s.spiceLevel == i ? Colors.white : const Color(0xFF2D2522),
                          ),
                        ),
                        selected: s.spiceLevel == i,
                        selectedColor: const Color(0xFFC84825),
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: s.spiceLevel == i
                              ? const Color(0xFFC84825)
                              : const Color(0xFFEAE5DC),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        showCheckmark: false,
                        onSelected: (_) => c.setSpice(i),
                      ),
                      if (i < kSpiceOptions.length - 1) const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // ── 2. Masakan Favorit ──────────────────────────────
              _sectionTitle('Masakan favorit'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final e in kCuisines.entries) ...[
                    FilterChip(
                      label: Text(
                        e.value,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: s.cuisines.contains(e.key) ? FontWeight.bold : FontWeight.normal,
                          color: s.cuisines.contains(e.key) ? Colors.white : const Color(0xFF2D2522),
                        ),
                      ),
                      selected: s.cuisines.contains(e.key),
                      selectedColor: const Color(0xFFC84825),
                      backgroundColor: Colors.white,
                      side: BorderSide(
                        color: s.cuisines.contains(e.key)
                            ? const Color(0xFFC84825)
                            : const Color(0xFFEAE5DC),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      showCheckmark: false,
                      onSelected: (_) => c.toggleCuisine(e.key),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 22),

              // ── 3. Budget per Porsi ─────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _sectionTitle('Budget per porsi'),
                  Text(
                    '${rupiah(s.budgetMin)} - ${rupiah(s.budgetMax)}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFC84825),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: const Color(0xFFC84825),
                  thumbColor: const Color(0xFFC84825),
                  inactiveTrackColor: const Color(0xFFEAE5DC),
                  overlayColor: const Color(0xFFC84825).withValues(alpha: 0.15),
                ),
                child: RangeSlider(
                  values: RangeValues(s.budgetMin.toDouble(), s.budgetMax.toDouble()),
                  min: 0,
                  max: kBudgetMax.toDouble(),
                  divisions: kBudgetMax ~/ 5000,
                  onChanged: (r) => c.setBudget(r.start.round(), r.end.round()),
                ),
              ),
              const SizedBox(height: 16),

              // ── 4. Toggle: Halal Saja ───────────────────────────
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFEAE5DC)),
                ),
                child: SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                  title: const Text(
                    'Halal saja',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Color(0xFF2D2522),
                    ),
                  ),
                  activeTrackColor: const Color(0xFF2E6B4D),
                  value: s.halalOnly,
                  onChanged: c.setHalal,
                ),
              ),
              const SizedBox(height: 10),

              // ── 5. Toggle: Izinkan Lokasi (GPS) ─────────────────
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFEAE5DC)),
                ),
                child: SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                  title: const Text(
                    'Izinkan lokasi (GPS)',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Color(0xFF2D2522),
                    ),
                  ),
                  subtitle: const Text(
                    'Untuk menampilkan rekomendasi terdekat',
                    style: TextStyle(fontSize: 12, color: Color(0xFF7A726D)),
                  ),
                  activeTrackColor: const Color(0xFF2E6B4D),
                  value: s.useGps,
                  onChanged: c.setUseGps,
                ),
              ),
              const SizedBox(height: 20),

              // ── Pesan Error (jika ada) ──────────────────────────
              if (s.error != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: scheme.errorContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    s.error!,
                    style: TextStyle(color: scheme.onErrorContainer, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // ── Tombol Mulai (Mockup 4) ─────────────────────────
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFC84825),
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: s.saving ? null : () => _handleStart(context, c),
                child: s.saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text(
                        'Mulai',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: Color(0xFF2D2522),
      ),
    );
  }
}
