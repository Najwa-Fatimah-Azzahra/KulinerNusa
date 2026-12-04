import 'package:flutter/material.dart';
import '../../../../core/models/place_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_chips.dart';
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
                decoration: const BoxDecoration(color: AppColors.cream, shape: BoxShape.circle),
                child: const Icon(Icons.check_circle_outline, size: 48, color: AppColors.brown),
              ),
              const SizedBox(height: 16),
              const Text('Semua Tempat Sudah Lengkap!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.ink)),
              const SizedBox(height: 8),
              const Text(
                'Seluruh tempat kuliner sudah memiliki tag tipe, sifat rasa, dan atribut waktu.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted, fontSize: 13),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Kembali ke Statistik',
                icon: Icons.dashboard_outlined,
                fullWidth: false,
                onPressed: onBackToStats,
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
            Text('$taggedCount dari $effectiveTotal selesai', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.brown)),
            Text('${(progress * 100).toInt()}% selesai', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: AppColors.muted)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(value: progress, minHeight: 8, color: AppColors.orange, backgroundColor: AppColors.creamSoft),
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
                  Expanded(child: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.ink))),
                  const SizedBox(width: 8),
                  TagPill(
                    label: p.source == 'GOOGLE_PLACES' ? 'Google' : (p.source == 'OSM' ? 'OSM' : 'Pengguna'),
                    variant: TagPillVariant.cream,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 14, color: AppColors.muted),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text('${p.address} · ${p.city}', style: const TextStyle(fontSize: 12, color: AppColors.muted), maxLines: 2, overflow: TextOverflow.ellipsis),
                  ),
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
              const Text('Tipe', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.ink)),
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
              const Text('Sifat', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.ink)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  AdminAttrColorChip(label: 'Berkuah', selected: form.kuah, onSelected: (v) { form.kuah = v; onChanged(); }),
                  AdminAttrColorChip(label: 'Dingin', selected: form.dingin, onSelected: (v) { form.dingin = v; onChanged(); }),
                  AdminAttrColorChip(label: 'Hangat', selected: form.hangat, onSelected: (v) { form.hangat = v; onChanged(); }),
                  AdminAttrColorChip(label: 'Berat', selected: form.berat, onSelected: (v) { form.berat = v; onChanged(); }),
                  AdminAttrColorChip(label: 'Ringan', selected: form.ringan, onSelected: (v) { form.ringan = v; onChanged(); }),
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
              const Text('Profil rasa', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.ink)),
              const SizedBox(height: 4),
              const Text('Skala 0 (tidak ada) sampai 3 (sangat dominan)', style: TextStyle(fontSize: 11, color: AppColors.muted)),
              const SizedBox(height: 14),
              AdminTasteSlider(title: 'Pedas', value: form.pedas, subtitle: _tasteLabel(form.pedas, 'pedas'), onChanged: (v) { form.pedas = v; onChanged(); }),
              const SizedBox(height: 8),
              AdminTasteSlider(title: 'Manis', value: form.manis, subtitle: _tasteLabel(form.manis, 'manis'), onChanged: (v) { form.manis = v; onChanged(); }),
              const SizedBox(height: 8),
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
              const Text('Cocok untuk', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.ink)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  AdminAttrColorChip(label: 'Sarapan', selected: form.sarapan, variant: AppChipVariant.mealTime, onSelected: (v) { form.sarapan = v; onChanged(); }),
                  AdminAttrColorChip(label: 'Siang', selected: form.siang, variant: AppChipVariant.mealTime, onSelected: (v) { form.siang = v; onChanged(); }),
                  AdminAttrColorChip(label: 'Malam', selected: form.malam, variant: AppChipVariant.mealTime, onSelected: (v) { form.malam = v; onChanged(); }),
                  AdminAttrColorChip(label: 'Camilan', selected: form.camilan, variant: AppChipVariant.mealTime, onSelected: (v) { form.camilan = v; onChanged(); }),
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
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: AppColors.cream, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.payments_outlined, color: AppColors.brown, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Rentang harga per porsi', style: TextStyle(fontSize: 11, color: AppColors.muted)),
                    const SizedBox(height: 2),
                    Text('Rp ${formatAdminRupiah(form.priceMin)} - Rp ${formatAdminRupiah(form.priceMax)}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.ink)),
                  ],
                ),
              ),
              AccentButton(label: 'Ubah', icon: Icons.edit, fullWidth: false, onPressed: onEditPrice),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(flex: 1, child: OutlineButton(label: 'Lewati', onPressed: onSkip)),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: PrimaryButton(
                label: savingAttr ? 'Menyimpan...' : 'Simpan dan lanjut',
                icon: Icons.check,
                isLoading: savingAttr,
                onPressed: () => onSaveAndNext(p.id),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
