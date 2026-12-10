import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_chips.dart';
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

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: context.canPop()
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: AppColors.ink),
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
              const Text(
                'Preferensimu',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.ink),
              ),
              const SizedBox(height: 6),
              const Text(
                'Agar rekomendasi pertama langsung pas',
                style: TextStyle(fontSize: 14, color: AppColors.muted),
              ),
              const SizedBox(height: 24),
              _sectionTitle('Level pedas'),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < kSpiceOptions.length; i++) ...[
                      AppChip(
                        label: kSpiceOptions[i],
                        selected: s.spiceLevel == i,
                        variant: AppChipVariant.form,
                        onSelected: (_) => c.setSpice(i),
                      ),
                      if (i < kSpiceOptions.length - 1) const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 22),
              _sectionTitle('Masakan favorit'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final e in kCuisines.entries)
                    AppChip(
                      label: e.value,
                      selected: s.cuisines.contains(e.key),
                      variant: AppChipVariant.translucent,
                      onSelected: (_) => c.toggleCuisine(e.key),
                    ),
                ],
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _sectionTitle('Budget per porsi'),
                  Text(
                    '${rupiah(s.budgetMin)} - ${rupiah(s.budgetMax)}',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.orangeText),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: AppColors.brown,
                  thumbColor: AppColors.brown,
                  inactiveTrackColor: AppColors.creamSoft,
                  overlayColor: AppColors.brown.withValues(alpha: 0.15),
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
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                  title: const Text('Halal saja', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.ink)),
                  activeTrackColor: AppColors.orange,
                  activeThumbColor: AppColors.cream,
                  inactiveTrackColor: AppColors.creamSoft,
                  value: s.halalOnly,
                  onChanged: c.setHalal,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                  title: const Text('Izinkan lokasi (GPS)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.ink)),
                  subtitle: const Text('Untuk menampilkan rekomendasi terdekat', style: TextStyle(fontSize: 12, color: AppColors.muted)),
                  activeTrackColor: AppColors.orange,
                  activeThumbColor: AppColors.cream,
                  inactiveTrackColor: AppColors.creamSoft,
                  value: s.useGps,
                  onChanged: c.setUseGps,
                ),
              ),
              const SizedBox(height: 20),
              if (s.error != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
                  ),
                  child: Text(s.error!, style: const TextStyle(color: AppColors.danger, fontSize: 13)),
                ),
                const SizedBox(height: 16),
              ],
              PrimaryButton(
                label: 'Mulai',
                isLoading: s.saving,
                onPressed: () => _handleStart(context, c),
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
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.ink),
    );
  }
}
