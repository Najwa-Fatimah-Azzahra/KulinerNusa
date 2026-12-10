import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

enum AppChipVariant { filter, form, mealTime, whatToEat, translucent }

class AppChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final AppChipVariant variant;

  const AppChip({
    super.key,
    required this.label,
    required this.selected,
    this.onSelected,
    this.variant = AppChipVariant.filter,
  });

  @override
  Widget build(BuildContext context) {
    final (bg, fg, borderColor, showCheck) = _style();

    return Material(
      color: bg,
      shape: StadiumBorder(side: BorderSide(color: borderColor)),
      child: InkWell(
        onTap: onSelected == null ? null : () => onSelected!(!selected),
        customBorder: const StadiumBorder(),
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showCheck) ...[
                Icon(Icons.check, size: 15, color: fg),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontSize: variant == AppChipVariant.mealTime && selected ? 14 : 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  (Color, Color, Color, bool) _style() {
    if (!selected) {
      return (AppColors.surface, AppColors.ink, AppColors.border, false);
    }
    switch (variant) {
      case AppChipVariant.filter:
        return (AppColors.brown, AppColors.cream, AppColors.brown, false);
      case AppChipVariant.form:
        return (AppColors.yellow, AppColors.brownDark, AppColors.yellow, true);
      case AppChipVariant.mealTime:
        return (AppColors.orange, AppColors.brownDark, AppColors.orange, true);
      case AppChipVariant.whatToEat:
        return (AppColors.cream, AppColors.brown, AppColors.brown, true);
      case AppChipVariant.translucent:
        return (
          AppColors.brown.withValues(alpha: 0.12),
          AppColors.brownDark,
          AppColors.brown,
          true,
        );
    }
  }
}

enum TagPillVariant { cream, yellow, orange, outlined }

class TagPill extends StatelessWidget {
  final String label;
  final TagPillVariant variant;

  const TagPill({
    super.key,
    required this.label,
    this.variant = TagPillVariant.cream,
  });

  @override
  Widget build(BuildContext context) {
    final (bg, fg, borderColor) = switch (variant) {
      TagPillVariant.cream => (AppColors.cream, AppColors.brownDark, Colors.transparent),
      TagPillVariant.yellow => (AppColors.yellow, AppColors.brownDark, Colors.transparent),
      TagPillVariant.orange => (AppColors.orange, AppColors.brownDark, Colors.transparent),
      TagPillVariant.outlined => (AppColors.surface, AppColors.ink, AppColors.border),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: borderColor == Colors.transparent ? null : Border.all(color: borderColor),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: variant == TagPillVariant.orange ? 14 : 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class CountBadge extends StatelessWidget {
  final int count;

  const CountBadge({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.danger,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$count',
        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
      ),
    );
  }
}
