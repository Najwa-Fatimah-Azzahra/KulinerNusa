import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/home_providers.dart';

void showHomeLocationPicker(BuildContext context, WidgetRef ref) {
  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _LocationPickerSheet(parentContext: context, ref: ref),
  );
}

class _LocationPickerSheet extends StatefulWidget {
  final BuildContext parentContext;
  final WidgetRef ref;

  const _LocationPickerSheet({required this.parentContext, required this.ref});

  @override
  State<_LocationPickerSheet> createState() => _LocationPickerSheetState();
}

class _LocationPickerSheetState extends State<_LocationPickerSheet> {
  bool _locating = false;

  static const _presets = [
    (label: 'Surabaya (Pusat)', lat: -7.2575, lng: 112.7521),
    (label: 'Unesa Ketintang, Surabaya', lat: -7.3135, lng: 112.7285),
    (label: 'Sidoarjo (Alun-Alun)', lat: -7.4478, lng: 112.7183),
    (label: 'Gresik (Kota)', lat: -7.1566, lng: 112.6555),
  ];

  void _invalidateHome() {
    widget.ref.invalidate(homeLocationLabelProvider);
    widget.ref.invalidate(homeContextProvider);
    widget.ref.invalidate(homeRecommendationsProvider);
    widget.ref.invalidate(homeNearbyPlacesProvider);
  }

  Future<void> _useCurrentGps() async {
    final messenger = ScaffoldMessenger.of(widget.parentContext);
    setState(() => _locating = true);
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Izin lokasi ditolak. Pilih area manual di bawah.')),
        );
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium, timeLimit: Duration(seconds: 8)),
      );
      final city = inferCityLabel(pos.latitude, pos.longitude);
      await saveHomeLocation(lat: pos.latitude, lng: pos.longitude, label: '$city (GPS)');
      _invalidateHome();
      if (mounted) Navigator.pop(context);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Gagal mengambil GPS. Silakan pilih area manual.')),
      );
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _selectPreset(String label, double lat, double lng) async {
    await saveHomeLocation(lat: lat, lng: lng, label: label);
    _invalidateHome();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Atur Lokasi Saat Ini', style: TextStyle(color: AppColors.ink, fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text('Rekomendasi dan jarak tempat dihitung dari lokasi ini.', style: TextStyle(color: AppColors.muted, fontSize: 12)),
            const SizedBox(height: 14),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: AppColors.yellow,
                child: _locating
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.brownDark))
                    : const Icon(Icons.my_location, color: AppColors.brownDark, size: 20),
              ),
              title: const Text('Gunakan Lokasi GPS Sekarang', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink, fontSize: 14)),
              subtitle: const Text('Deteksi koordinat perangkat otomatis', style: TextStyle(color: AppColors.muted, fontSize: 12)),
              onTap: _locating ? null : _useCurrentGps,
            ),
            const Divider(color: AppColors.border),
            ..._presets.map(
              (p) => ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.place_outlined, color: AppColors.brown, size: 20),
                title: Text(p.label, style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600, fontSize: 14)),
                onTap: () => _selectPreset(p.label, p.lat, p.lng),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
