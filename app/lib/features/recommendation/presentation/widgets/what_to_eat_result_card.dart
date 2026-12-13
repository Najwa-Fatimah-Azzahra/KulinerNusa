import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/place_photo_image.dart';
import '../../domain/recommendation_model.dart';

class WhatToEatResultCard extends StatelessWidget {
  final RecommendationModel item;
  final int? rankNumber;

  const WhatToEatResultCard({super.key, required this.item, this.rankNumber});

  @override
  Widget build(BuildContext context) {
    final place = item.place;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => context.push('/places/${place.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PlacePhotoImage(
              place: place,
              width: double.infinity,
              height: place.photoUrls.isNotEmpty ? 130 : 100,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
              showTypeLabel: true,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: AppColors.brown,
                        child: Text(
                          '${rankNumber ?? 1}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              place.name,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.ink),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Text(
                                  place.priceRangeFormatted,
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.muted),
                                ),
                                if (place.distanceFormatted.isNotEmpty) ...[
                                  const Text(' · ', style: TextStyle(color: AppColors.muted)),
                                  Text(place.distanceFormatted, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, size: 20, color: AppColors.muted),
                    ],
                  ),
                  if (item.explanation.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: AppColors.cream,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.auto_awesome_outlined, size: 15, color: AppColors.brown),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              item.explanation,
                              style: const TextStyle(fontSize: 12, color: AppColors.brownDark, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
