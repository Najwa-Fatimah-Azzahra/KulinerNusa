import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../admin/presentation/widgets/admin_dialogs.dart';
import '../../data/place_submission_service.dart';

class SubmitPlaceScreen extends StatefulWidget {
  const SubmitPlaceScreen({super.key});

  @override
  State<SubmitPlaceScreen> createState() => _SubmitPlaceScreenState();
}

class _SubmitPlaceScreenState extends State<SubmitPlaceScreen> {
  static const _cities = ['Surabaya', 'Sidoarjo', 'Gresik'];
  static const _types = [
    ('makanan_berat', 'Makanan Berat'),
    ('camilan', 'Camilan'),
    ('minuman', 'Minuman'),
  ];
  static const _cuisineOptions = [
    ('rawon', 'Rawon'),
    ('soto', 'Soto'),
    ('rujak_cingur', 'Rujak Cingur'),
    ('lontong_balap', 'Lontong Balap'),
    ('bakso', 'Bakso'),
    ('nasi_goreng', 'Nasi Goreng'),
    ('sate', 'Sate'),
    ('seafood', 'Seafood'),
    ('jajanan', 'Jajanan'),
    ('kopi', 'Kopi & Kafe'),
    ('dessert', 'Es & Dessert'),
  ];
  static const _days = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _priceMinCtrl = TextEditingController(text: '10000');
  final _priceMaxCtrl = TextEditingController(text: '35000');
  final _service = PlaceSubmissionService();

  String _city = 'Surabaya';
  String _type = 'makanan_berat';
  final Set<String> _cuisines = {'soto'};
  final Set<String> _closedDays = {};
  TimeOfDay _openTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _closeTime = const TimeOfDay(hour: 21, minute: 0);
  bool _halal = true;
  double _lat = -7.2575;
  double _lng = 112.7521;
  final List<String> _photos = [];

  bool _isLocating = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _priceMinCtrl.dispose();
    _priceMaxCtrl.dispose();
    super.dispose();
  }

  String _formatTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _pickTime({required bool isOpen}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isOpen ? _openTime : _closeTime,
    );
    if (picked == null) return;
    setState(() {
      if (isOpen) {
        _openTime = picked;
      } else {
        _closeTime = picked;
      }
    });
  }

  Future<void> _useMyLocation() async {
    setState(() => _isLocating = true);
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Izin lokasi ditolak')),
          );
        }
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );
      if (mounted) {
        setState(() {
          _lat = pos.latitude;
          _lng = pos.longitude;
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengambil lokasi saat ini')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  Future<void> _pickPointOnMap() async {
    final picked = await showDialog<LatLng>(
      context: context,
      builder: (ctx) => _MapPointPickerDialog(initial: LatLng(_lat, _lng)),
    );
    if (picked != null) {
      setState(() {
        _lat = picked.latitude;
        _lng = picked.longitude;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_cuisines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih minimal 1 jenis masakan')),
      );
      return;
    }

    final priceMin = int.tryParse(_priceMinCtrl.text.trim()) ?? 0;
    final priceMax = int.tryParse(_priceMaxCtrl.text.trim()) ?? 0;
    if (priceMax < priceMin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harga maksimum harus >= harga minimum')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await _service.submitPlace({
        'name': _nameCtrl.text.trim(),
        'address': _addressCtrl.text.trim(),
        'city': _city,
        'type': _type,
        'cuisine': _cuisines.toList(),
        'priceMin': priceMin,
        'priceMax': priceMax,
        'openTime': _formatTime(_openTime),
        'closeTime': _formatTime(_closeTime),
        'closedDays': _closedDays.toList(),
        'halal': _halal,
        'lat': _lat,
        'lng': _lng,
        'photos': _photos,
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Terima kasih! Pengajuanmu menunggu verifikasi admin.'),
        ),
      );
      Navigator.of(context).pop(true);
    } on DioException catch (e) {
      final msg = (e.response?.data is Map)
          ? (e.response?.data['error']?['message']?.toString() ??
              'Gagal mengirim pengajuan')
          : 'Gagal mengirim pengajuan';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Terjadi kesalahan saat mengirim pengajuan')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.ink,
        elevation: 0,
        title: const Text(
          'Ajukan Tempat Baru',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            const _FieldLabel('Nama Tempat *'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _nameCtrl,
              decoration: _inputDec('Contoh: Soto Ayam Cak Har'),
              validator: (v) {
                if (v == null || v.trim().length < 2) {
                  return 'Nama tempat minimal 2 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            const _FieldLabel('Alamat Lengkap *'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _addressCtrl,
              maxLines: 2,
              decoration: _inputDec('Contoh: Jl. Ir. H. Soekarno No. 22'),
              validator: (v) {
                if (v == null || v.trim().length < 5) {
                  return 'Alamat minimal 5 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            const _FieldLabel('Kota'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _cities.map((c) {
                final selected = _city == c;
                return ChoiceChip(
                  label: Text(c),
                  selected: selected,
                  selectedColor: AppColors.brown,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                  onSelected: (_) => setState(() => _city = c),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            const _FieldLabel('Tipe Tempat'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _types.map((t) {
                final selected = _type == t.$1;
                return ChoiceChip(
                  label: Text(t.$2),
                  selected: selected,
                  selectedColor: AppColors.brown,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                  onSelected: (_) => setState(() => _type = t.$1),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            const _FieldLabel('Jenis Masakan *'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _cuisineOptions.map((c) {
                final selected = _cuisines.contains(c.$1);
                return FilterChip(
                  label: Text(c.$2),
                  selected: selected,
                  selectedColor: AppColors.cream,
                  checkmarkColor: AppColors.brownDark,
                  labelStyle: TextStyle(
                    color: selected ? AppColors.brownDark : AppColors.ink,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                  onSelected: (val) => setState(() {
                    if (val) {
                      _cuisines.add(c.$1);
                    } else {
                      _cuisines.remove(c.$1);
                    }
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            const _FieldLabel('Kisaran Harga (Rp)'),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _priceMinCtrl,
                    keyboardType: TextInputType.number,
                    decoration: _inputDec('Min', prefix: 'Rp '),
                    validator: (v) =>
                        int.tryParse(v?.trim() ?? '') == null ? 'Angka tidak valid' : null,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Text('-', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                Expanded(
                  child: TextFormField(
                    controller: _priceMaxCtrl,
                    keyboardType: TextInputType.number,
                    decoration: _inputDec('Maks', prefix: 'Rp '),
                    validator: (v) =>
                        int.tryParse(v?.trim() ?? '') == null ? 'Angka tidak valid' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const _FieldLabel('Jam Operasional'),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: _TimeBox(
                    label: 'Buka',
                    value: _formatTime(_openTime),
                    onTap: () => _pickTime(isOpen: true),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _TimeBox(
                    label: 'Tutup',
                    value: _formatTime(_closeTime),
                    onTap: () => _pickTime(isOpen: false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const _FieldLabel('Hari Tutup (Opsional)'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _days.map((d) {
                final selected = _closedDays.contains(d);
                return FilterChip(
                  label: Text(d, style: const TextStyle(fontSize: 12)),
                  selected: selected,
                  selectedColor: AppColors.cream,
                  checkmarkColor: AppColors.brownDark,
                  onSelected: (val) => setState(() {
                    if (val) {
                      _closedDays.add(d);
                    } else {
                      _closedDays.remove(d);
                    }
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: SwitchListTile(
                title: const Text(
                  'Halal',
                  style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink),
                ),
                subtitle: const Text(
                  'Tandai jika tempat ini menyajikan menu halal',
                  style: TextStyle(fontSize: 12, color: AppColors.muted),
                ),
                value: _halal,
                activeThumbColor: AppColors.brown,
                onChanged: (v) => setState(() => _halal = v),
              ),
            ),
            const SizedBox(height: 14),
            const _FieldLabel('Lokasi Tempat'),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Koordinat: ${_lat.toStringAsFixed(5)}, ${_lng.toStringAsFixed(5)}',
                    style: const TextStyle(fontSize: 12, color: AppColors.muted, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isLocating ? null : _useMyLocation,
                          icon: _isLocating
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.my_location, size: 16),
                          label: const Text('Pakai lokasi saya', style: TextStyle(fontSize: 12)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickPointOnMap,
                          icon: const Icon(Icons.map_outlined, size: 16),
                          label: const Text('Pilih titik di peta', style: TextStyle(fontSize: 12)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const _FieldLabel('Foto Tempat (Opsional, maks. 3)'),
            const SizedBox(height: 8),
            SizedBox(
              height: 86,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  ..._photos.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final b64 = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.memory(
                              base64Decode(b64.split(',').last),
                              width: 86,
                              height: 86,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () => setState(() => _photos.removeAt(idx)),
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close, size: 14, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  if (_photos.length < 3)
                    InkWell(
                      onTap: () => showPickAttrPhotoSheet(
                        context: context,
                        onPhotoPicked: (b64) {
                          if (_photos.length < 3) {
                            setState(() => _photos.add(b64));
                          }
                        },
                      ),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 86,
                        height: 86,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo_outlined, color: AppColors.brown),
                            SizedBox(height: 4),
                            Text('Tambah', style: TextStyle(fontSize: 11, color: AppColors.muted)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Kirim Pengajuan',
              icon: Icons.send_outlined,
              isLoading: _isSubmitting,
              onPressed: _isSubmitting ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDec(String hint, {String? prefix}) => InputDecoration(
        hintText: hint,
        prefixText: prefix,
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      );
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.ink),
    );
  }
}

class _TimeBox extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _TimeBox({required this.label, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
          ],
        ),
      ),
    );
  }
}

class _MapPointPickerDialog extends StatefulWidget {
  final LatLng initial;

  const _MapPointPickerDialog({required this.initial});

  @override
  State<_MapPointPickerDialog> createState() => _MapPointPickerDialogState();
}

class _MapPointPickerDialogState extends State<_MapPointPickerDialog> {
  late LatLng _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initial;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: SizedBox(
        height: 420,
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Text(
                'Ketuk peta untuk memilih titik lokasi',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
              ),
            ),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: _selected,
                    initialZoom: 15,
                    onTap: (_, point) => setState(() => _selected = point),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.kulinernusa.app',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _selected,
                          width: 40,
                          height: 40,
                          child: const Icon(
                            Icons.location_pin,
                            color: AppColors.danger,
                            size: 38,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Batal'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, _selected),
                    child: const Text('Pilih Titik'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
