import 'dart:convert';
import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../config/api_config.dart';
import '../models/place_model.dart';
import '../theme/app_colors.dart';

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

  static final Map<String, Uint8List> _decodedUriCache = {};

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(12);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final targetW = (width != null && width!.isFinite)
        ? (width! * dpr).round().clamp(120, 900)
        : 800;
    final targetH = (height != null && height!.isFinite)
        ? (height! * dpr).round().clamp(120, 900)
        : null;

    return ClipRRect(
      borderRadius: radius,
      child: SizedBox(
        width: width,
        height: height,
        child: _buildContent(targetW, targetH),
      ),
    );
  }

  Widget _buildContent(int cacheW, int? cacheH) {
    if (place.photoUrls.isEmpty) {
      return _buildPlaceholder(cacheW);
    }

    final rawUrl = place.photoUrls.first.trim();
    if (rawUrl.startsWith('data:image')) {
      final bytes = _decodeDataUri(rawUrl);
      if (bytes != null) {
        return Image.memory(
          bytes,
          key: ValueKey('${place.id}_${place.photoVersion ?? rawUrl.length}'),
          width: width,
          height: height,
          cacheWidth: cacheW,
          cacheHeight: cacheH,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (_, __, ___) => _buildPlaceholder(cacheW),
        );
      }
      return _buildPlaceholder(cacheW);
    }

    final resolvedUrl = _resolveNetworkUrl(rawUrl);
    return CachedNetworkImage(
      imageUrl: resolvedUrl,
      key: ValueKey('${place.id}_$resolvedUrl'),
      width: width,
      height: height,
      memCacheWidth: cacheW,
      memCacheHeight: cacheH,
      fit: BoxFit.cover,
      fadeInDuration: const Duration(milliseconds: 150),
      placeholder: (_, __) => Container(color: AppColors.creamSoft),
      errorWidget: (_, __, ___) => _buildPlaceholder(cacheW),
    );
  }

  String _resolveNetworkUrl(String url) {
    final full = url.startsWith('http') ? url : '${kApiBaseUrl.replaceAll('/api/v1', '')}$url';
    final v = place.photoVersion;
    if (v == null || v.isEmpty) return full;
    final sep = full.contains('?') ? '&' : '?';
    return '$full${sep}v=${Uri.encodeQueryComponent(v)}';
  }

  Uint8List? _decodeDataUri(String uri) {
    final cacheKey = '${place.id}_${place.photoVersion ?? uri.length}';
    final cached = _decodedUriCache[cacheKey];
    if (cached != null) return cached;

    Uint8List? decoded;
    try {
      decoded = Uri.parse(uri).data?.contentAsBytes();
    } catch (_) {}
    if (decoded == null) {
      try {
        final commaIdx = uri.indexOf(',');
        final raw = commaIdx != -1 ? uri.substring(commaIdx + 1) : uri;
        decoded = base64Decode(raw);
      } catch (_) {}
    }
    if (decoded != null) {
      if (_decodedUriCache.length >= 60) {
        _decodedUriCache.remove(_decodedUriCache.keys.first);
      }
      _decodedUriCache[cacheKey] = decoded;
    }
    return decoded;
  }

  Widget _buildPlaceholder(int cacheW) {
    final assetPath = _assetForType(place.type);

    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          assetPath,
          width: width,
          height: height,
          cacheWidth: cacheW,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildGradientFallback(),
        ),
        if (showTypeLabel)
          Positioned(
            left: 10,
            bottom: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _themeForType(place.type).label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }

  String _assetForType(String type) {
    switch (type) {
      case 'makanan_berat':
        return 'assets/images/placeholders/makanan_berat.jpg';
      case 'camilan':
        return 'assets/images/placeholders/camilan.jpg';
      case 'minuman':
        return 'assets/images/placeholders/minuman.jpg';
      default:
        return 'assets/images/placeholders/default.jpg';
    }
  }

  Widget _buildGradientFallback() {
    final theme = _themeForType(place.type);
    final resolvedIconSize = iconSize ?? _defaultIconSize();

    return Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.yellow, AppColors.orange, AppColors.brown],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(theme.icon, color: AppColors.brownDark, size: resolvedIconSize),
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
