import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/models/place_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_chips.dart';
import '../../../../core/widgets/app_place_cards.dart';
import '../../../recommendation/domain/recommendation_model.dart';

class HomeFeaturedCard extends StatelessWidget {
  final RecommendationModel item;

  const HomeFeaturedCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final place = item.place;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppPlaceCard(
        place: place,
        onTap: () => context.push('/places/${place.id}'),
        footer: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                TagPill(
                  label: place.isOpen ? 'Buka' : 'Tutup',
                  variant: place.isOpen ? TagPillVariant.cream : TagPillVariant.outlined,
                ),
                if (item.travelTimeFormatted.isNotEmpty)
                  TagPill(label: item.travelTimeFormatted, variant: TagPillVariant.yellow),
                if (place.halal) const TagPill(label: 'Halal', variant: TagPillVariant.outlined),
              ],
            ),
            if (item.explanation.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                item.explanation,
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class HomeRecommendationTile extends StatelessWidget {
  final RecommendationModel item;

  const HomeRecommendationTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final place = item.place;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppPlaceListTile(
        place: place,
        onTap: () => context.push('/places/${place.id}'),
        tags: [
          TagPill(
            label: place.isOpen ? 'Buka' : 'Tutup',
            variant: place.isOpen ? TagPillVariant.cream : TagPillVariant.outlined,
          ),
          if (place.distanceFormatted.isNotEmpty)
            TagPill(label: place.distanceFormatted, variant: TagPillVariant.outlined),
        ],
      ),
    );
  }
}

class HomeNearbyCard extends StatelessWidget {
  final PlaceModel place;

  const HomeNearbyCard({super.key, required this.place});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 164,
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => context.push('/places/${place.id}'),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.place_outlined, size: 15, color: AppColors.orangeText),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        place.distanceFormatted.isNotEmpty ? place.distanceFormatted : place.city,
                        style: const TextStyle(fontSize: 11, color: AppColors.muted, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                Text(
                  place.name,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.ink),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  place.priceRangeFormatted,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.muted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
