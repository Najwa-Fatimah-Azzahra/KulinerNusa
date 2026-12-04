import 'package:flutter/material.dart';
import '../../../../core/models/place_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_chips.dart';
import '../../../../core/widgets/app_feedback_widgets.dart';
import '../../../../core/widgets/place_photo_image.dart';

class PlaceDetailHeroBanner extends StatelessWidget {
  final PlaceModel place;
  final double height;
  final Widget favoriteAction;
  final VoidCallback onBack;
  final VoidCallback onReport;

  const PlaceDetailHeroBanner({
    super.key,
    required this.place,
    required this.height,
    required this.favoriteAction,
    required this.onBack,
    required this.onReport,
  });

  String _typeLabel(String type) => switch (type) {
        'makanan_berat' => 'Makanan Berat',
        'camilan' => 'Camilan',
        'minuman' => 'Minuman',
        _ => 'Kuliner',
      };

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        PlacePhotoImage(
          place: place,
          width: double.infinity,
          height: height,
          borderRadius: BorderRadius.zero,
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _HeroCircleIcon(icon: Icons.arrow_back, tooltip: 'Kembali', onTap: onBack),
                Row(
                  children: [
                    favoriteAction,
                    const SizedBox(width: 8),
                    _HeroCircleIcon(icon: Icons.flag_outlined, tooltip: 'Laporkan', onTap: onReport),
                  ],
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 16,
          bottom: 12,
          child: TagPill(label: _typeLabel(place.type), variant: TagPillVariant.yellow),
        ),
      ],
    );
  }
}

class HeroCircleIconButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String tooltip;
  final VoidCallback onTap;

  const HeroCircleIconButton({
    super.key,
    required this.icon,
    this.iconColor = AppColors.ink,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Tooltip(
          message: tooltip,
          child: SizedBox(width: 44, height: 44, child: Icon(icon, color: iconColor, size: 20)),
        ),
      ),
    );
  }
}

typedef _HeroCircleIcon = HeroCircleIconButton;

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
    final hasTasteProfile = place.pedas > 0 || place.manis > 0 || place.gurih > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          place.name,
          style: const TextStyle(color: AppColors.ink, fontSize: 22, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TagPill(
              label: place.isOpen ? 'Buka' : 'Tutup',
              variant: place.isOpen ? TagPillVariant.cream : TagPillVariant.outlined,
            ),
            if (place.openTime != null)
              Text(
                '${place.openTime} – ${place.closeTime ?? '?'}',
                style: const TextStyle(color: AppColors.ink, fontSize: 13, fontWeight: FontWeight.w600),
              ),
            if (place.halal) const TagPill(label: 'Halal', variant: TagPillVariant.outlined),
            if (place.ratingAvg > 0)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded, size: 17, color: AppColors.yellow),
                  const SizedBox(width: 3),
                  Text(
                    '${place.ratingAvg.toStringAsFixed(1)} (${place.ratingCount})',
                    style: const TextStyle(color: AppColors.ink, fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          '${place.address}, ${place.city} · ${place.priceRangeFormatted}',
          style: const TextStyle(color: AppColors.muted, fontSize: 13),
        ),
        if (place.cuisine.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: place.cuisine.map((c) => TagPill(label: c, variant: TagPillVariant.cream)).toList(),
          ),
        ],
        if (hasTasteProfile) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Profil rasa', style: TextStyle(color: AppColors.ink, fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                if (place.pedas > 0) ...[
                  TasteBar(label: 'Pedas', value: place.pedas / 3.0, valueText: '${place.pedas}/3'),
                  const SizedBox(height: 8),
                ],
                if (place.manis > 0) ...[
                  TasteBar(label: 'Manis', value: place.manis / 3.0, valueText: '${place.manis}/3'),
                  const SizedBox(height: 8),
                ],
                if (place.gurih > 0)
                  TasteBar(label: 'Gurih', value: place.gurih / 3.0, valueText: '${place.gurih}/3'),
              ],
            ),
          ),
        ],
        if (place.signatureMenu.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Menu Andalan', style: TextStyle(color: AppColors.ink, fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                ...place.signatureMenu.map(
                  (m) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• ', style: TextStyle(color: AppColors.orangeText, fontWeight: FontWeight.w800)),
                        Expanded(child: Text(m, style: const TextStyle(color: AppColors.ink, fontSize: 13))),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: PrimaryButton(
                label: 'Buka Rute',
                icon: Icons.near_me_outlined,
                onPressed: onOpenRoute,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlineButton(
                label: 'Pesan Online',
                icon: Icons.delivery_dining_outlined,
                onPressed: onOpenGoFood,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
