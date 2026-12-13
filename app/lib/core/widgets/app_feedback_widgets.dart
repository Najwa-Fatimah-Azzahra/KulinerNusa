import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'app_chips.dart';

class TasteBar extends StatelessWidget {
  final String label;
  final double value; // 0.0 - 1.0
  final String? valueText;
  final Color? fillColor;

  const TasteBar({
    super.key,
    required this.label,
    required this.value,
    this.valueText,
    this.fillColor,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedColor = fillColor ?? _colorForLabel(label);
    final clamped = value.clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: AppColors.ink, fontSize: 13, fontWeight: FontWeight.w600)),
            if (valueText != null)
              Text(valueText!, style: const TextStyle(color: AppColors.muted, fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: clamped,
            minHeight: 8,
            backgroundColor: AppColors.creamSoft,
            color: resolvedColor,
          ),
        ),
      ],
    );
  }

  Color _colorForLabel(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('pedas')) return AppColors.orange;
    if (lower.contains('manis') || lower.contains('hangat')) return AppColors.yellow;
    return AppColors.brown;
  }
}

class AppBottomNavItem {
  final String label;
  final IconData? icon;
  final IconData? activeIcon;
  final int badgeCount;

  const AppBottomNavItem({
    required this.label,
    this.icon,
    this.activeIcon,
    this.badgeCount = 0,
  });
}

class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final List<AppBottomNavItem> items;
  final ValueChanged<int> onTap;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.items,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Row(
            children: List.generate(items.length, (i) {
              final item = items[i];
              final selected = i == currentIndex;
              final iconData = selected ? (item.activeIcon ?? item.icon) : item.icon;
              const activeColor = AppColors.orangeText;
              final fgColor = selected ? activeColor : AppColors.muted;

              return Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => onTap(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                              decoration: BoxDecoration(
                                color: selected ? AppColors.cream : Colors.transparent,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: iconData != null
                                  ? Icon(iconData, size: 22, color: fgColor)
                                  : const SizedBox(height: 22),
                            ),
                            if (item.badgeCount > 0)
                              Positioned(
                                right: 2,
                                top: -4,
                                child: CountBadge(count: item.badgeCount),
                              ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.label,
                          style: TextStyle(
                            color: fgColor,
                            fontSize: 11,
                            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class AppSlider extends StatelessWidget {
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double>? onChanged;

  const AppSlider({
    super.key,
    required this.value,
    this.min = 0.0,
    this.max = 1.0,
    this.divisions,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        activeTrackColor: AppColors.brown,
        inactiveTrackColor: AppColors.creamSoft,
        thumbColor: AppColors.brown,
        trackHeight: 6,
      ),
      child: Slider(
        value: value.clamp(min, max),
        min: min,
        max: max,
        divisions: divisions,
        onChanged: onChanged,
      ),
    );
  }
}
