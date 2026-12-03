import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/place_photo_image.dart';
import '../../domain/recommendation_model.dart';

class WhatToEatResultCard extends StatelessWidget {
  final RecommendationModel item;
  final int? rankNumber;

  const WhatToEatResultCard({
    super.key,
    required this.item,
    this.rankNumber,
  });

  @override
  Widget build(BuildContext context) {
    final place = item.place;
    const greenAccent = Color(0xFF2E6B4D);
    const greenLight = Color(0xFFE8F5EE);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFEAE5DC)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => context.push('/places/${place.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PlacePhotoImage(
              place: place,
              width: double.infinity,
              height: place.photoUrls.isNotEmpty ? 130 : 100,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
              showTypeLabel: true,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: const Color(0xFFC84825),
                        child: Text(
                          '${rankNumber ?? 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              place.name,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF2D2522)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Text(
                                  place.priceRangeFormatted,
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF7A726D)),
                                ),
                                if (place.distanceFormatted.isNotEmpty) ...[
                                  const Text(' • ', style: TextStyle(color: Colors.grey)),
                                  Text(
                                    place.distanceFormatted,
                                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
                    ],
                  ),
                  if (item.explanation.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: greenLight,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: greenAccent.withValues(alpha: 0.25)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.eco_outlined, size: 16, color: greenAccent),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              item.explanation,
                              style: const TextStyle(fontSize: 12, color: greenAccent, fontWeight: FontWeight.w500),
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
