import 'package:flutter/material.dart';
import '../../../../core/models/place_model.dart';
import '../../../../core/widgets/place_photo_image.dart';
import 'place_review_card.dart';

class PlaceDetailHeaderSection extends StatelessWidget {
  final PlaceModel place;
  final VoidCallback onOpenRoute;
  final VoidCallback onOpenGoFood;

  const PlaceDetailHeaderSection({
    super.key,
    required this.place,
    required this.onOpenRoute,
    required this.onOpenGoFood,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PlacePhotoImage(
          place: place,
          width: double.infinity,
          height: 170,
          borderRadius: BorderRadius.circular(14),
          showTypeLabel: true,
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: place.isOpen ? Colors.green : Colors.grey,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                place.isOpen ? 'Buka' : 'Tutup',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
            if (place.openTime != null) ...[
              const SizedBox(width: 8),
              Text('${place.openTime} – ${place.closeTime ?? '?'}',
                  style: const TextStyle(fontSize: 13)),
            ],
            const Spacer(),
            if (place.halal)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('Halal', style: TextStyle(color: Colors.green, fontSize: 11)),
              ),
          ],
        ),
        const SizedBox(height: 12),
        PlaceInfoRow(Icons.location_on_outlined, place.address),
        PlaceInfoRow(Icons.location_city, '${place.city} • ${place.type}'),
        PlaceInfoRow(Icons.attach_money,
            '${place.priceRangeFormatted} (${place.priceMin} – ${place.priceMax})'),
        if (place.ratingAvg > 0)
          PlaceInfoRow(Icons.star_rate_rounded,
              '${place.ratingAvg.toStringAsFixed(1)} ⭐ (${place.ratingCount} ulasan)'),
        if (place.cuisine.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: place.cuisine.map((c) => Chip(label: Text(c), padding: EdgeInsets.zero)).toList(),
          ),
        ],
        if (place.signatureMenu.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Menu Andalan', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          ...place.signatureMenu.map((m) => Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Row(children: [
                  const Icon(Icons.restaurant_menu, size: 16),
                  const SizedBox(width: 6),
                  Text(m),
                ]),
              )),
        ],
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                icon: const Icon(Icons.near_me_outlined, size: 18),
                label: const Text('Buka Rute', style: TextStyle(fontWeight: FontWeight.bold)),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFC84825),
                  minimumSize: const Size.fromHeight(46),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: onOpenRoute,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                icon: const Icon(Icons.delivery_dining, size: 18),
                label: const Text('Pesan Online', style: TextStyle(fontWeight: FontWeight.bold)),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF2E6B4D),
                  minimumSize: const Size.fromHeight(46),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: onOpenGoFood,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
