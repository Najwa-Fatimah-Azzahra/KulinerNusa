import 'package:flutter/material.dart';
import '../models/place_model.dart';
import '../theme/app_colors.dart';
import 'app_chips.dart';
import 'place_photo_image.dart';

class AppPlaceCard extends StatelessWidget {
  final PlaceModel place;
  final VoidCallback? onTap;
  final Widget? footer;

  const AppPlaceCard({
    super.key,
    required this.place,
    this.onTap,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                PlacePhotoImage(
                  place: place,
                  width: double.infinity,
                  height: 156,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                ),
                Positioned(
                  left: 12,
                  bottom: 10,
                  child: TagPill(
                    label: place.photoUrls.isNotEmpty ? 'Foto tempat' : _typeLabel(place.type),
                    variant: TagPillVariant.cream,
                  ),
                ),
                if (place.ratingAvg > 0)
                  Positioned(
                    right: 12,
                    top: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.yellow,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star_rounded, size: 15, color: AppColors.brownDark),
                          const SizedBox(width: 3),
                          Text(
                            place.ratingAvg.toStringAsFixed(1),
                            style: const TextStyle(color: AppColors.brownDark, fontSize: 12, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    style: const TextStyle(color: AppColors.ink, fontSize: 16, fontWeight: FontWeight.w800),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${place.city} · ${place.priceRangeFormatted}${place.distanceFormatted.isNotEmpty ? ' · ${place.distanceFormatted}' : ''}',
                    style: const TextStyle(color: AppColors.muted, fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (footer != null) ...[
                    const SizedBox(height: 10),
                    footer!,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _typeLabel(String type) => switch (type) {
        'makanan_berat' => 'Makanan Berat',
        'camilan' => 'Camilan',
        'minuman' => 'Minuman',
        _ => 'Foto tempat',
      };
}

class AppPlaceListTile extends StatelessWidget {
  final PlaceModel place;
  final VoidCallback? onTap;
  final List<Widget> tags;
  final Widget? trailing;

  const AppPlaceListTile({
    super.key,
    required this.place,
    this.onTap,
    this.tags = const [],
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              PlacePhotoImage(
                place: place,
                width: 68,
                height: 68,
                borderRadius: BorderRadius.circular(12),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.name,
                      style: const TextStyle(color: AppColors.ink, fontSize: 15, fontWeight: FontWeight.w800),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${place.city} · ${place.priceRangeFormatted}',
                      style: const TextStyle(color: AppColors.muted, fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (tags.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(spacing: 6, runSpacing: 4, children: tags),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
