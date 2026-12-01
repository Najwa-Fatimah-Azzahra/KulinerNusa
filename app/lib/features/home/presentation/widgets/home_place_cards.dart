import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/models/place_model.dart';
import '../../../recommendation/domain/recommendation_model.dart';

class HomeRecommendationCard extends StatelessWidget {
  final RecommendationModel item;

  const HomeRecommendationCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final place = item.place;
    const greenAccent = Color(0xFF2E6B4D);
    const greenLight = Color(0xFFE8F5EE);

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/places/${place.id}'),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: place.photoUrls.isNotEmpty
                        ? Image.network(
                            place.photoUrls.first,
                            width: 72,
                            height: 72,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _placeholderIcon(),
                          )
                        : _placeholderIcon(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          place.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            if (place.distanceFormatted.isNotEmpty) ...[
                              Text(place.distanceFormatted, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                              if (item.travelTimeFormatted.isNotEmpty) ...[
                                const Text(' • ', style: TextStyle(color: Colors.grey)),
                                Text(
                                  item.travelTimeFormatted,
                                  style: const TextStyle(fontSize: 12, color: Color(0xFFC84825), fontWeight: FontWeight.bold),
                                ),
                              ],
                              const Text(' • ', style: TextStyle(color: Colors.grey)),
                            ],
                            Text(
                              place.isOpen ? 'Buka' : 'Tutup',
                              style: TextStyle(
                                fontSize: 12,
                                color: place.isOpen ? greenAccent : Colors.grey,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          place.priceRangeFormatted,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (item.explanation.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: greenLight,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: greenAccent.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.eco_outlined, size: 15, color: greenAccent),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          item.explanation,
                          style: const TextStyle(fontSize: 11, color: greenAccent, fontWeight: FontWeight.w500),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholderIcon() {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: const Color(0xFFFBEDDF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.restaurant_menu, color: Color(0xFFC84825), size: 32),
    );
  }
}

class HomeNearbyCard extends StatelessWidget {
  final PlaceModel place;

  const HomeNearbyCard({super.key, required this.place});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: 160,
      child: Card(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => context.push('/places/${place.id}'),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.place, size: 16, color: scheme.primary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        place.distanceFormatted.isNotEmpty ? place.distanceFormatted : place.city,
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                Text(
                  place.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  place.priceRangeFormatted,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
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
