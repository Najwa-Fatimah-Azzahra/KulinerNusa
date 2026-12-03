import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/place_model.dart';

class PlacePhotoImage extends StatelessWidget {
  final PlaceModel place;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final double? iconSize;
  final bool showTypeLabel;

  const PlacePhotoImage({
    super.key,
    required this.place,
    this.width,
    this.height,
    this.borderRadius,
    this.iconSize,
    this.showTypeLabel = false,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(12);

    return ClipRRect(
      borderRadius: radius,
      child: SizedBox(
        width: width,
        height: height,
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    if (place.photoUrls.isEmpty) {
      return _buildPlaceholder();
    }

    final url = place.photoUrls.first.trim();
    if (url.startsWith('data:image')) {
      final bytes = _decodeDataUri(url);
      if (bytes != null) {
        return Image.memory(
          bytes,
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildPlaceholder(),
        );
      }
      return _buildPlaceholder();
    }

    return Image.network(
      url,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _buildPlaceholder(),
    );
  }

  Uint8List? _decodeDataUri(String uri) {
    try {
      return Uri.parse(uri).data?.contentAsBytes();
    } catch (_) {
      return null;
    }
  }

  Widget _buildPlaceholder() {
    final theme = _themeForType(place.type);
    final resolvedIconSize = iconSize ?? _defaultIconSize();

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: theme.colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(theme.icon, color: theme.accent, size: resolvedIconSize),
            if (showTypeLabel) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  theme.label,
                  style: TextStyle(
                    color: theme.accent,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  double _defaultIconSize() {
    final minDim = [width, height].whereType<double>().fold<double>(
          double.infinity,
          (a, b) => a < b ? a : b,
        );
    if (minDim.isFinite) {
      return (minDim * 0.45).clamp(20.0, 44.0);
    }
    return 36.0;
  }

  _PlaceholderTheme _themeForType(String type) {
    switch (type) {
      case 'makanan_berat':
        return const _PlaceholderTheme(
          colors: [Color(0xFFFDE6D8), Color(0xFFF7C9AA)],
          accent: Color(0xFFC84825),
          icon: Icons.dinner_dining_rounded,
          label: 'Makanan Berat',
        );
      case 'camilan':
        return const _PlaceholderTheme(
          colors: [Color(0xFFFFF1D0), Color(0xFFFCE09B)],
          accent: Color(0xFFD97706),
          icon: Icons.bakery_dining_rounded,
          label: 'Camilan',
        );
      case 'minuman':
        return const _PlaceholderTheme(
          colors: [Color(0xFFDDF5F0), Color(0xFFB5E8DD)],
          accent: Color(0xFF0F766E),
          icon: Icons.local_cafe_rounded,
          label: 'Minuman',
        );
      default:
        return const _PlaceholderTheme(
          colors: [Color(0xFFFBEDDF), Color(0xFFF2D6BE)],
          accent: Color(0xFF8D4E2A),
          icon: Icons.storefront_rounded,
          label: 'Kuliner Nusantara',
        );
    }
  }
}

class _PlaceholderTheme {
  final List<Color> colors;
  final Color accent;
  final IconData icon;
  final String label;

  const _PlaceholderTheme({
    required this.colors,
    required this.accent,
    required this.icon,
    required this.label,
  });
}
