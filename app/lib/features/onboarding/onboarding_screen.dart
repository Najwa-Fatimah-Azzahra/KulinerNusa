import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'onboarding_controller.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  Future<void> _finish(BuildContext context, OnboardingController c, bool gps) async {
    final ok = await c.submit(useGps: gps);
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
    final isLast = s.step == kOnboardingSteps - 1;

    return Scaffold(
      appBar: AppBar(title: Text('Langkah ${s.step + 1} dari $kOnboardingSteps')),
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(value: (s.step + 1) / kOnboardingSteps),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: switch (s.step) {
                  0 => _SpiceStep(s, c),
                  1 => _CuisineStep(s, c),
                  2 => _BudgetStep(s, c),
                  _ => _LocationStep(s, c, (gps) => _finish(context, c, gps)),
                },
              ),
            ),
            if (s.error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(s.error!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (s.step > 0)
                    OutlinedButton(
                      onPressed: s.saving ? null : c.back,
                      child: const Text('Kembali'),
                    ),
                  const Spacer(),
                  if (!isLast)
                    FilledButton(onPressed: c.next, child: const Text('Lanjut')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.title, this.subtitle);
  final String title, subtitle;
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(subtitle),
          const SizedBox(height: 24),
        ],
      );
}

class _SpiceStep extends StatelessWidget {
  const _SpiceStep(this.s, this.c);
  final OnboardingState s;
  final OnboardingController c;
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Title('Seberapa suka pedas?', 'Dipakai untuk menyaring rekomendasi.'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (var i = 0; i < kSpiceLabels.length; i++)
              ChoiceChip(
                label: Text('$i - ${kSpiceLabels[i]}'),
                selected: s.spiceLevel == i,
                onSelected: (_) => c.setSpice(i),
              ),
          ]),
        ],
      );
}

class _CuisineStep extends StatelessWidget {
  const _CuisineStep(this.s, this.c);
  final OnboardingState s;
  final OnboardingController c;
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Title('Masakan favoritmu', 'Pilih 1 sampai 10.'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final e in kCuisines.entries)
              FilterChip(
                label: Text(e.value),
                selected: s.cuisines.contains(e.key),
                onSelected: (_) => c.toggleCuisine(e.key),
              ),
          ]),
        ],
      );
}

class _BudgetStep extends StatelessWidget {
  const _BudgetStep(this.s, this.c);
  final OnboardingState s;
  final OnboardingController c;
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Title('Budget per porsi', 'Geser untuk mengatur kisaran harga.'),
          Center(
            child: Text('${rupiah(s.budgetMin)}  -  ${rupiah(s.budgetMax)}',
                style: Theme.of(context).textTheme.titleMedium),
          ),
          RangeSlider(
            values: RangeValues(s.budgetMin.toDouble(), s.budgetMax.toDouble()),
            min: 0,
            max: kBudgetMax.toDouble(),
            divisions: kBudgetMax ~/ 5000,
            labels: RangeLabels(rupiah(s.budgetMin), rupiah(s.budgetMax)),
            onChanged: (r) => c.setBudget(r.start.round(), r.end.round()),
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Hanya makanan halal'),
            value: s.halalOnly,
            onChanged: c.setHalal,
          ),
        ],
      );
}

class _LocationStep extends StatelessWidget {
  const _LocationStep(this.s, this.c, this.onFinish);
  final OnboardingState s;
  final OnboardingController c;
  final void Function(bool useGps) onFinish;
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Title('Lokasimu',
              'Dipakai untuk mencari tempat makan terdekat. Kalau tidak diizinkan, kami pakai pusat Kota Surabaya.'),
          FilledButton.icon(
            onPressed: s.saving ? null : () => onFinish(true),
            icon: const Icon(Icons.my_location),
            label: const Text('Izinkan lokasi dan selesai'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: s.saving ? null : () => onFinish(false),
            child: const Text('Lewati, pakai pusat Surabaya'),
          ),
          if (s.saving)
            const Padding(
              padding: EdgeInsets.only(top: 16),
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      );
}