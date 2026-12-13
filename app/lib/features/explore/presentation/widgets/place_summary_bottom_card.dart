import 'package:flutter/material.dart';
import '../../../../core/models/place_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_chips.dart';

class PlaceSummaryBottomCard extends StatelessWidget {
  final PlaceModel place;
  final VoidCallback onClose;
  final VoidCallback onDetail;

  const PlaceSummaryBottomCard({
    super.key,
    required this.place,
    required this.onClose,
    required this.onDetail,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  place.name,
                  style: const TextStyle(color: AppColors.ink, fontSize: 16, fontWeight: FontWeight.w800),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 20, color: AppColors.muted),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                onPressed: onClose,
              ),
            ],
          ),
          Text(
            '${place.address}, ${place.city}',
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              if (place.ratingAvg > 0) ...[
                const Icon(Icons.star_rounded, size: 16, color: AppColors.yellow),
                const SizedBox(width: 4),
                Text(
                  place.ratingAvg.toStringAsFixed(1),
                  style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800),
                ),
                const SizedBox(width: 10),
              ],
              Text(
                place.priceRangeFormatted,
                style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.orangeText, fontSize: 13),
              ),
              const Spacer(),
              TagPill(
                label: place.isOpen ? 'Buka' : 'Tutup',
                variant: place.isOpen ? TagPillVariant.cream : TagPillVariant.outlined,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (place.distanceFormatted.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: TagPill(label: place.distanceFormatted, variant: TagPillVariant.outlined),
                ),
              const Spacer(),
              AccentButton(
                label: 'Detail Tempat',
                icon: Icons.arrow_forward,
                fullWidth: false,
                onPressed: onDetail,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
