import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_chips.dart';
import '../../../../core/widgets/app_feedback_widgets.dart';
import 'admin_cards.dart';

class AdminAttrPhotoCard extends StatelessWidget {
  final List<String> photos;
  final ValueChanged<int> onRemovePhoto;
  final VoidCallback onAddPhoto;

  const AdminAttrPhotoCard({
    super.key,
    required this.photos,
    required this.onRemovePhoto,
    required this.onAddPhoto,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: adminElevatedCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Foto tempat', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.ink)),
              Text('${photos.length} foto', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            ],
          ),
          const SizedBox(height: 4),
          const Text('Foto pertama akan dijadikan cover utama rekomendasi', style: TextStyle(fontSize: 11, color: AppColors.muted)),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ...List.generate(
                  photos.length,
                  (idx) => Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: _buildPhotoThumbnail(photos[idx], idx),
                  ),
                ),
                InkWell(
                  onTap: onAddPhoto,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: 86,
                    height: 86,
                    decoration: BoxDecoration(
                      color: AppColors.cream,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.brown.withValues(alpha: 0.45)),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_a_photo_outlined, color: AppColors.brown, size: 22),
                        SizedBox(height: 4),
                        Text('+ Unggah', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.brown)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoThumbnail(String url, int index) {
    Widget imgWidget;
    if (url.startsWith('data:image')) {
      try {
        final commaIdx = url.indexOf(',');
        final base64Str = commaIdx != -1 ? url.substring(commaIdx + 1) : url;
        imgWidget = Image.memory(
          base64Decode(base64Str),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image, color: AppColors.muted)),
        );
      } catch (_) {
        imgWidget = const Center(child: Icon(Icons.broken_image, color: AppColors.muted));
      }
    } else if (url.startsWith('http')) {
      imgWidget = Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image, color: AppColors.muted)),
      );
    } else {
      imgWidget = const Center(child: Icon(Icons.restaurant, color: AppColors.muted));
    }

    return Stack(
      children: [
        Container(
          width: 86,
          height: 86,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: index == 0 ? AppColors.brown : AppColors.border, width: index == 0 ? 2 : 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: imgWidget,
        ),
        if (index == 0)
          Positioned(
            top: 4,
            left: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: AppColors.brown, borderRadius: BorderRadius.circular(6)),
              child: const Text('Utama', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
            ),
          ),
        Positioned(
          top: 2,
          right: 2,
          child: InkWell(
            onTap: () => onRemovePhoto(index),
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(color: AppColors.brownDark.withValues(alpha: 0.75), shape: BoxShape.circle),
              child: const Icon(Icons.close, color: Colors.white, size: 13),
            ),
          ),
        ),
      ],
    );
  }
}

class AdminAttrChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  const AdminAttrChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return AppChip(
      label: label,
      selected: selected,
      variant: AppChipVariant.form,
      onSelected: onSelected,
    );
  }
}

class AdminAttrColorChip extends StatelessWidget {
  final String label;
  final bool selected;
  final AppChipVariant variant;
  final ValueChanged<bool> onSelected;

  const AdminAttrColorChip({
    super.key,
    required this.label,
    required this.selected,
    this.variant = AppChipVariant.form,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return AppChip(
      label: label,
      selected: selected,
      variant: variant,
      onSelected: onSelected,
    );
  }
}

class AdminTasteSlider extends StatelessWidget {
  final String title;
  final int value;
  final String subtitle;
  final ValueChanged<int> onChanged;

  const AdminTasteSlider({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.ink)),
            TagPill(label: '$value · $subtitle', variant: TagPillVariant.cream),
          ],
        ),
        AppSlider(
          value: value.toDouble(),
          min: 0,
          max: 3,
          divisions: 3,
          onChanged: (v) => onChanged(v.toInt()),
        ),
      ],
    );
  }
}

String formatAdminRupiah(int amount) {
  if (amount <= 0) return '0';
  final s = amount.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buffer.write('.');
    buffer.write(s[i]);
  }
  return buffer.toString();
}
