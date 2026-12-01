import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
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
            if (place.photoUrls.isNotEmpty)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                child: Image.network(
                  place.photoUrls.first,
                  height: 130,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              )
            else
              Container(
                height: 100,
                decoration: const BoxDecoration(
                  color: Color(0xFFFBEDDF),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.restaurant_menu, color: Color(0xFFC84825), size: 36),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        place.signatureMenu.take(2).join(' • '),
                        style: const TextStyle(color: Color(0xFFC84825), fontSize: 12, fontWeight: FontWeight.w500),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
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
