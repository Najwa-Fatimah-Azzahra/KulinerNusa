import 'package:flutter/material.dart';
import '../../../../core/models/place_model.dart';
import '../widgets/admin_attributes_form.dart';
import '../widgets/admin_attributes_widgets.dart';
import '../widgets/admin_cards.dart';

class AdminAttributesTab extends StatelessWidget {
  final List<PlaceModel> untaggedPlaces;
  final int untaggedIndex;
  final int taggedCount;
  final int totalCount;
  final AdminAttributesFormState form;
  final bool savingAttr;
  final VoidCallback onChanged;
  final VoidCallback onBackToStats;
  final VoidCallback onAddPhoto;
  final VoidCallback onEditPrice;
  final VoidCallback onSkip;
  final ValueChanged<String> onSaveAndNext;

  const AdminAttributesTab({
    super.key,
    required this.untaggedPlaces,
    required this.untaggedIndex,
    required this.taggedCount,
    required this.totalCount,
    required this.form,
    required this.savingAttr,
    required this.onChanged,
    required this.onBackToStats,
    required this.onAddPhoto,
    required this.onEditPrice,
    required this.onSkip,
    required this.onSaveAndNext,
  });

  String _tasteLabel(int val, String type) => switch (val) {
        0 => 'Tidak',
        1 => 'Sedikit',
        2 => 'Sedang',
        3 => type == 'pedas' ? 'Sangat pedas' : (type == 'manis' ? 'Sangat manis' : 'Sangat gurih'),
        _ => '',
      };

  @override
  Widget build(BuildContext context) {
    if (untaggedPlaces.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(color: Color(0xFFE8F5EE), shape: BoxShape.circle),
                child: const Icon(Icons.check_circle_outline, size: 48, color: Color(0xFF2E6B4D)),
              ),
              const SizedBox(height: 16),
              const Text('Semua Tempat Sudah Lengkap!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2D2522))),
              const SizedBox(height: 8),
              const Text('Seluruh tempat kuliner sudah memiliki tag tipe, sifat rasa, dan atribut waktu.',
                  textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF7A726D), fontSize: 13)),
              const SizedBox(height: 24),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFFC84825), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                onPressed: onBackToStats,
                icon: const Icon(Icons.dashboard_outlined),
                label: const Text('Kembali ke Statistik'),
              ),
            ],
          ),
        ),
      );
    }

    final safeIndex = untaggedIndex.clamp(0, untaggedPlaces.length - 1);
    final p = untaggedPlaces[safeIndex];
    final effectiveTotal = totalCount > 0 ? totalCount : untaggedPlaces.length;
    final progress = effectiveTotal > 0 ? (taggedCount / effectiveTotal).clamp(0.0, 1.0) : 0.0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('$taggedCount dari $effectiveTotal selesai', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFFC84825))),
            Text('${(progress * 100).toInt()}% selesai', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Color(0xFF7A726D))),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(value: progress, minHeight: 6, color: const Color(0xFFC84825), backgroundColor: const Color(0xFFEADFD4)),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: adminElevatedCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF2D2522)))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF3FE),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFF1D5FB8).withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.source_outlined, size: 12, color: Color(0xFF1D5FB8)),
                        const SizedBox(width: 4),
                        Text(p.source == 'GOOGLE_PLACES' ? 'Google' : (p.source == 'OSM' ? 'OSM' : 'Pengguna'),
                            style: const TextStyle(color: Color(0xFF1D5FB8), fontSize: 11, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 14, color: Color(0xFF7A726D)),
                  const SizedBox(width: 4),
                  Expanded(child: Text('${p.address} • ${p.city}', style: const TextStyle(fontSize: 12, color: Color(0xFF7A726D)), maxLines: 2, overflow: TextOverflow.ellipsis)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AdminAttrPhotoCard(
          photos: form.photos,
          onRemovePhoto: (idx) {
            form.photos.removeAt(idx);
            onChanged();
          },
          onAddPhoto: onAddPhoto,
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: adminElevatedCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Tipe', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF2D2522))),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  AdminAttrChoiceChip(label: 'Makanan berat', selected: form.type == 'makanan_berat', onSelected: (s) { if (s) { form.type = 'makanan_berat'; onChanged(); } }),
                  AdminAttrChoiceChip(label: 'Camilan', selected: form.type == 'camilan', onSelected: (s) { if (s) { form.type = 'camilan'; onChanged(); } }),
                  AdminAttrChoiceChip(label: 'Minuman', selected: form.type == 'minuman', onSelected: (s) { if (s) { form.type = 'minuman'; onChanged(); } }),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: adminElevatedCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Sifat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF2D2522))),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  AdminAttrColorChip(label: 'Berkuah', selected: form.kuah, activeColor: const Color(0xFF00796B), activeBgColor: const Color(0xFFE0F2F1), onSelected: (v) { form.kuah = v; onChanged(); }),
                  AdminAttrColorChip(label: 'Dingin', selected: form.dingin, activeColor: const Color(0xFF1D5FB8), activeBgColor: const Color(0xFFE3F2FD), onSelected: (v) { form.dingin = v; onChanged(); }),
                  AdminAttrColorChip(label: 'Hangat', selected: form.hangat, activeColor: const Color(0xFFE65100), activeBgColor: const Color(0xFFFFF3E0), onSelected: (v) { form.hangat = v; onChanged(); }),
                  AdminAttrColorChip(label: 'Berat', selected: form.berat, activeColor: const Color(0xFFC84825), activeBgColor: const Color(0xFFFBE9E7), onSelected: (v) { form.berat = v; onChanged(); }),
                  AdminAttrColorChip(label: 'Ringan', selected: form.ringan, activeColor: const Color(0xFF2E6B4D), activeBgColor: const Color(0xFFE8F5E9), onSelected: (v) { form.ringan = v; onChanged(); }),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: adminElevatedCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Profil rasa', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF2D2522))),
              const SizedBox(height: 4),
              const Text('Skala 0 (tidak ada) sampai 3 (sangat dominan)', style: TextStyle(fontSize: 11, color: Color(0xFF7A726D))),
              const SizedBox(height: 14),
              AdminTasteSlider(title: 'Pedas', value: form.pedas, subtitle: _tasteLabel(form.pedas, 'pedas'), onChanged: (v) { form.pedas = v; onChanged(); }),
              const SizedBox(height: 10),
              AdminTasteSlider(title: 'Manis', value: form.manis, subtitle: _tasteLabel(form.manis, 'manis'), onChanged: (v) { form.manis = v; onChanged(); }),
              const SizedBox(height: 10),
              AdminTasteSlider(title: 'Gurih', value: form.gurih, subtitle: _tasteLabel(form.gurih, 'gurih'), onChanged: (v) { form.gurih = v; onChanged(); }),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: adminElevatedCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Cocok untuk', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF2D2522))),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  AdminAttrColorChip(label: 'Sarapan', selected: form.sarapan, activeColor: const Color(0xFFF57F17), activeBgColor: const Color(0xFFFFF8E1), onSelected: (v) { form.sarapan = v; onChanged(); }),
                  AdminAttrColorChip(label: 'Siang', selected: form.siang, activeColor: const Color(0xFFE65100), activeBgColor: const Color(0xFFFFF3E0), onSelected: (v) { form.siang = v; onChanged(); }),
                  AdminAttrColorChip(label: 'Malam', selected: form.malam, activeColor: const Color(0xFF512DA8), activeBgColor: const Color(0xFFEDE7F6), onSelected: (v) { form.malam = v; onChanged(); }),
                  AdminAttrColorChip(label: 'Camilan', selected: form.camilan, activeColor: const Color(0xFF00796B), activeBgColor: const Color(0xFFE0F2F1), onSelected: (v) { form.camilan = v; onChanged(); }),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: adminElevatedCardDecoration(),
          child: Row(
            children: [
              Container(width: 42, height: 42, decoration: BoxDecoration(color: const Color(0xFFE8F5EE), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.payments_outlined, color: Color(0xFF2E6B4D), size: 22)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Rentang harga per porsi', style: TextStyle(fontSize: 11, color: Color(0xFF7A726D))),
                    const SizedBox(height: 2),
                    Text('Rp ${formatAdminRupiah(form.priceMin)} - Rp ${formatAdminRupiah(form.priceMax)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF2D2522))),
                  ],
                ),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFC84825), side: const BorderSide(color: Color(0xFFC84825)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6)),
                onPressed: onEditPrice,
                icon: const Icon(Icons.edit, size: 14),
                label: const Text('Ubah', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              flex: 1,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF4A423E), side: const BorderSide(color: Color(0xFFD4C8BC)), minimumSize: const Size.fromHeight(48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                onPressed: onSkip,
                child: const Text('Lewati', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFFC84825), minimumSize: const Size.fromHeight(48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                onPressed: savingAttr ? null : () => onSaveAndNext(p.id),
                icon: savingAttr ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.check, size: 18),
                label: Text(savingAttr ? 'Menyimpan...' : 'Simpan dan lanjut', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
