import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_chips.dart';
import '../../../../core/widgets/app_text_field.dart';

class ImportSearchForm extends StatelessWidget {
  final String selectedCity;
  final List<String> cities;
  final TextEditingController keywordController;
  final bool loadingPreview;
  final ValueChanged<String> onCityChanged;
  final VoidCallback onSearch;

  const ImportSearchForm({
    super.key,
    required this.selectedCity,
    required this.cities,
    required this.keywordController,
    required this.loadingPreview,
    required this.onCityChanged,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                flex: 5,
                child: DropdownButtonFormField<String>(
                  initialValue: selectedCity,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Kota Target',
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 14),
                  ),
                  items: cities
                      .map(
                        (c) => DropdownMenuItem(
                          value: c,
                          child: Text(c, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) onCityChanged(val);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 6,
                child: AppTextField(
                  controller: keywordController,
                  labelText: 'Kata Kunci Kuliner',
                  hintText: 'misal: nasi krawu, rawon',
                  onSubmitted: (_) => onSearch(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AccentButton(
            label: loadingPreview ? 'Mencari ke Google Places...' : 'Cari & Pratinjau Tempat',
            icon: Icons.search,
            isLoading: loadingPreview,
            onPressed: onSearch,
          ),
        ],
      ),
    );
  }
}

class ImportSourceBanners extends StatelessWidget {
  final bool isOsmMode;
  final bool isDemoMode;

  const ImportSourceBanners({
    super.key,
    required this.isOsmMode,
    required this.isDemoMode,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (isOsmMode)
          const _InfoBanner(
            icon: Icons.public,
            text: 'Terhubung otomatis ke OpenStreetMap (Gratis) — menampilkan tempat makan asli di area target.',
          ),
        if (isDemoMode)
          const _InfoBanner(
            icon: Icons.lightbulb_outline,
            text: 'Mode Simulasi: Data Google Places disimulasikan agar dapat diuji tanpa API Key berbayar.',
          ),
      ],
    );
  }
}

class _InfoBanner extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoBanner({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.brown),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12, color: AppColors.brownDark, fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}

class ImportPreviewItemCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final bool isSelected;
  final ValueChanged<bool?> onChanged;

  const ImportPreviewItemCard({
    super.key,
    required this.item,
    required this.isSelected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final name = item['name'] as String? ?? 'Tanpa Nama';
    final address = item['address'] as String? ?? '-';
    final isDup = item['isDuplicate'] == true;
    final rating = item['googleRating'];
    final suggestedTags = (item['suggestedTags'] as List<dynamic>? ?? []).cast<String>();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDup ? AppColors.creamSoft : AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDup ? AppColors.danger.withValues(alpha: 0.4) : (isSelected ? AppColors.brown : AppColors.border),
          width: isSelected ? 1.5 : 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: isSelected,
            activeColor: AppColors.brown,
            onChanged: isDup ? null : onChanged,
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
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: isDup ? AppColors.muted : AppColors.ink,
                        ),
                      ),
                    ),
                    if (isDup) const TagPill(label: 'Duplikat', variant: TagPillVariant.outlined),
                  ],
                ),
                const SizedBox(height: 2),
                Text(address, style: const TextStyle(fontSize: 12, color: AppColors.muted), maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (rating != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star_rounded, size: 14, color: AppColors.yellow),
                          const SizedBox(width: 2),
                          Text('$rating', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.ink)),
                        ],
                      ),
                    if (suggestedTags.isNotEmpty) ...[
                      const Text('Usulan:', style: TextStyle(fontSize: 11, color: AppColors.muted)),
                      ...suggestedTags.map((tag) => TagPill(label: tag, variant: TagPillVariant.cream)),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
