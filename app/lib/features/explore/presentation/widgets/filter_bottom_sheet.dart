import 'package:flutter/material.dart';
import '../../../../core/widgets/app_chips.dart';
import '../../../onboarding/presentation/providers/onboarding_controller.dart';
import '../../domain/explore_filter.dart';

class FilterBottomSheet extends StatefulWidget {
  final ExploreFilter initialFilter;
  final ValueChanged<ExploreFilter> onApply;
  final VoidCallback onReset;

  const FilterBottomSheet({
    super.key,
    required this.initialFilter,
    required this.onApply,
    required this.onReset,
  });

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late String? _city;
  late String? _type;
  late String? _cuisine;
  late bool? _halal;
  late bool? _openNow;
  late double? _ratingMin;
  late double _radiusKm;
  late RangeValues _priceRange;

  @override
  void initState() {
    super.initState();
    final f = widget.initialFilter;
    _city = f.city;
    _type = f.type;
    _cuisine = f.cuisine;
    _halal = f.halal;
    _openNow = f.openNow;
    _ratingMin = f.ratingMin;
    _radiusKm = f.radiusKm.clamp(1.0, 25.0);
    _priceRange = RangeValues(
      (f.priceMin ?? 0).toDouble(),
      (f.priceMax ?? 100000).toDouble(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollCtrl) => Container(
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Handle bar
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filter Tempat Kuliner',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  TextButton(
                    onPressed: () {
                      widget.onReset();
                      Navigator.pop(context);
                    },
                    child: const Text('Reset'),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // Scrollable Content
            Expanded(
              child: ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                children: [
                  // ── 1. Kota ──────────────────────────────────────────
                  _sectionHeader('Kota'),
                  Wrap(
                    spacing: 8,
                    children: [
                      _choiceChip('Semua Kota', _city == null, () {
                        setState(() => _city = null);
                      }),
                      _choiceChip('Surabaya', _city == 'Surabaya', () {
                        setState(() => _city = 'Surabaya');
                      }),
                      _choiceChip('Sidoarjo', _city == 'Sidoarjo', () {
                        setState(() => _city = 'Sidoarjo');
                      }),
                      _choiceChip('Gresik', _city == 'Gresik', () {
                        setState(() => _city = 'Gresik');
                      }),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // ── 2. Tipe Tempat ───────────────────────────────────
                  _sectionHeader('Tipe Kuliner'),
                  Wrap(
                    spacing: 8,
                    children: [
                      _choiceChip('Semua', _type == null, () {
                        setState(() => _type = null);
                      }),
                      _choiceChip('Makanan Berat', _type == 'makanan_berat', () {
                        setState(() => _type = 'makanan_berat');
                      }),
                      _choiceChip('Camilan', _type == 'camilan', () {
                        setState(() => _type = 'camilan');
                      }),
                      _choiceChip('Minuman', _type == 'minuman', () {
                        setState(() => _type = 'minuman');
                      }),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // ── 3. Jenis Masakan ─────────────────────────────────
                  _sectionHeader('Jenis Masakan'),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _choiceChip('Semua Masakan', _cuisine == null, () {
                        setState(() => _cuisine = null);
                      }),
                      ...kCuisines.entries.map((e) {
                        return _choiceChip(e.value, _cuisine == e.key, () {
                          setState(() => _cuisine = _cuisine == e.key ? null : e.key);
                        });
                      }),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // ── 4. Status Halal & Buka Sekarang ──────────────────
                  _sectionHeader('Ketersediaan & Sertifikasi'),
                  SwitchListTile(
                    title: const Text('Hanya Tempat Halal'),
                    value: _halal ?? false,
                    contentPadding: EdgeInsets.zero,
                    onChanged: (v) => setState(() => _halal = v ? true : null),
                  ),
                  SwitchListTile(
                    title: const Text('Hanya yang Buka Sekarang'),
                    value: _openNow ?? false,
                    contentPadding: EdgeInsets.zero,
                    onChanged: (v) => setState(() => _openNow = v ? true : null),
                  ),
                  const SizedBox(height: 18),

                  // ── 5. Jarak Radius (1 - 25 km) ──────────────────────
                  _sectionHeader('Radius Maksimal: ${_radiusKm.round()} km'),
                  Slider(
                    value: _radiusKm.clamp(1.0, 25.0),
                    min: 1.0,
                    max: 25.0,
                    divisions: 24,
                    label: '${_radiusKm.round()} km',
                    onChanged: (v) => setState(() => _radiusKm = v),
                  ),
                  const SizedBox(height: 18),

                  // ── 6. Rating Minimum ────────────────────────────────
                  _sectionHeader('Rating Minimum'),
                  Wrap(
                    spacing: 8,
                    children: [
                      _choiceChip('Semua Rating', _ratingMin == null, () {
                        setState(() => _ratingMin = null);
                      }),
                      _choiceChip('★ 3.0+', _ratingMin == 3.0, () {
                        setState(() => _ratingMin = 3.0);
                      }),
                      _choiceChip('★ 4.0+', _ratingMin == 4.0, () {
                        setState(() => _ratingMin = 4.0);
                      }),
                      _choiceChip('★ 4.5+', _ratingMin == 4.5, () {
                        setState(() => _ratingMin = 4.5);
                      }),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // ── 7. Rentang Harga ─────────────────────────────────
                  _sectionHeader(
                    'Rentang Harga: ${rupiah(_priceRange.start.round())} - ${rupiah(_priceRange.end.round())}',
                  ),
                  RangeSlider(
                    values: _priceRange,
                    min: 0,
                    max: 100000,
                    divisions: 20,
                    labels: RangeLabels(
                      rupiah(_priceRange.start.round()),
                      rupiah(_priceRange.end.round()),
                    ),
                    onChanged: (v) => setState(() => _priceRange = v),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),

            // Tombol Terapkan
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () {
                  final applied = widget.initialFilter.copyWith(
                    city: _city,
                    type: _type,
                    cuisine: _cuisine,
                    halal: _halal,
                    openNow: _openNow,
                    radiusKm: _radiusKm,
                    ratingMin: _ratingMin,
                    priceMin: _priceRange.start > 0 ? _priceRange.start.round() : null,
                    priceMax: _priceRange.end < 100000 ? _priceRange.end.round() : null,
                    clearCity: _city == null,
                    clearType: _type == null,
                    clearCuisine: _cuisine == null,
                    clearHalal: _halal == null,
                    clearOpenNow: _openNow == null,
                    clearRating: _ratingMin == null,
                    clearPrice: _priceRange.start == 0 && _priceRange.end == 100000,
                  );
                  widget.onApply(applied);
                  Navigator.pop(context);
                },
                child: const Text('Terapkan Filter'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
      ),
    );
  }

  Widget _choiceChip(String label, bool isSelected, VoidCallback onSelected) {
    return AppChip(
      label: label,
      selected: isSelected,
      variant: AppChipVariant.form,
      onSelected: (_) => onSelected(),
    );
  }
}
