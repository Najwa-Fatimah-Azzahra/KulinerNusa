import 'dart:convert';
import 'package:flutter/material.dart';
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
              const Text('Foto tempat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF2D2522))),
              Text('${photos.length} foto', style: const TextStyle(fontSize: 12, color: Color(0xFF7A726D))),
            ],
          ),
          const SizedBox(height: 4),
          const Text('Foto pertama akan dijadikan cover utama rekomendasi', style: TextStyle(fontSize: 11, color: Color(0xFF7A726D))),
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
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAF6F1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFC84825).withValues(alpha: 0.5)),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_a_photo_outlined, color: Color(0xFFC84825), size: 24),
                        SizedBox(height: 4),
                        Text('+ Unggah', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFC84825))),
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
          errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
        );
      } catch (_) {
        imgWidget = const Center(child: Icon(Icons.broken_image, color: Colors.grey));
      }
    } else if (url.startsWith('http')) {
      imgWidget = Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
      );
    } else {
      imgWidget = const Center(child: Icon(Icons.restaurant, color: Colors.grey));
    }

    return Stack(
      children: [
        Container(
          width: 84,
          height: 84,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: index == 0 ? const Color(0xFFC84825) : const Color(0xFFE5DDD3),
              width: index == 0 ? 2 : 1,
            ),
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
              decoration: BoxDecoration(color: const Color(0xFFC84825), borderRadius: BorderRadius.circular(6)),
              child: const Text('Utama', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
            ),
          ),
        Positioned(
          top: 2,
          right: 2,
          child: InkWell(
            onTap: () => onRemovePhoto(index),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.6), shape: BoxShape.circle),
              child: const Icon(Icons.close, color: Colors.white, size: 14),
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
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : const Color(0xFF2D2522),
          fontWeight: selected ? FontWeight.bold : FontWeight.w500,
          fontSize: 13,
        ),
      ),
      selected: selected,
      showCheckmark: false,
      selectedColor: const Color(0xFFC84825),
      backgroundColor: Colors.white,
      side: BorderSide(color: selected ? const Color(0xFFC84825) : const Color(0xFFE5DDD3)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      onSelected: onSelected,
    );
  }
}

class AdminAttrColorChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color activeColor;
  final Color activeBgColor;
  final ValueChanged<bool> onSelected;

  const AdminAttrColorChip({
    super.key,
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.activeBgColor,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(
        label,
        style: TextStyle(
          color: selected ? activeColor : const Color(0xFF4A423E),
          fontWeight: selected ? FontWeight.bold : FontWeight.w500,
          fontSize: 13,
        ),
      ),
      selected: selected,
      showCheckmark: selected,
      checkmarkColor: activeColor,
      selectedColor: activeBgColor,
      backgroundColor: Colors.white,
      side: BorderSide(color: selected ? activeColor : const Color(0xFFE5DDD3), width: selected ? 1.5 : 1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF2D2522))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFFDF0E9),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFC84825).withValues(alpha: 0.3)),
              ),
              child: Text(
                '$value • $subtitle',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFC84825)),
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: const Color(0xFFC84825),
            inactiveTrackColor: const Color(0xFFF3EBE2),
            thumbColor: const Color(0xFFC84825),
            overlayColor: const Color(0xFFC84825).withValues(alpha: 0.15),
            trackHeight: 6,
          ),
          child: Slider(
            value: value.toDouble(),
            min: 0,
            max: 3,
            divisions: 3,
            onChanged: (v) => onChanged(v.toInt()),
          ),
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
