import 'package:flutter/material.dart';
import '../../../../core/models/place_model.dart';
import '../widgets/admin_cards.dart';

class AdminVerifyTab extends StatelessWidget {
  final List<PlaceModel> pendingPlaces;
  final String pendingFilter;
  final ValueChanged<String> onFilterChanged;
  final ValueChanged<String> onVerifyPlace;
  final ValueChanged<String> onRejectPlace;
  final VoidCallback onOpenImport;

  const AdminVerifyTab({
    super.key,
    required this.pendingPlaces,
    required this.pendingFilter,
    required this.onFilterChanged,
    required this.onVerifyPlace,
    required this.onRejectPlace,
    required this.onOpenImport,
  });

  @override
  Widget build(BuildContext context) {
    final userCount = pendingPlaces.where((p) => p.source != 'GOOGLE_PLACES').length;
    final googleCount = pendingPlaces.where((p) => p.source == 'GOOGLE_PLACES').length;
    final filtered = pendingPlaces.where((p) {
      if (pendingFilter == 'USER') return p.source != 'GOOGLE_PLACES';
      if (pendingFilter == 'IMPORT') return p.source == 'GOOGLE_PLACES';
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterPill('Semua (${pendingPlaces.length})', 'ALL'),
              const SizedBox(width: 8),
              _buildFilterPill('Pengguna ($userCount)', 'USER'),
              const SizedBox(width: 8),
              _buildFilterPill('Google / OSM ($googleCount)', 'IMPORT'),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
            decoration: adminElevatedCardDecoration(),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle_outline, size: 56, color: Color(0xFF2E6B4D)),
                const SizedBox(height: 12),
                const Text('Semua Tempat Sudah Diverifikasi!', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                const Text('Tidak ada antrean tempat baru pada filter ini.', style: TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(height: 16),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFFC84825)),
                  onPressed: onOpenImport,
                  icon: const Icon(Icons.cloud_download_outlined, size: 18),
                  label: const Text('Import Tempat Baru'),
                ),
              ],
            ),
          )
        else
          ...filtered.map((p) {
            final isGoogle = p.source == 'GOOGLE_PLACES';
            final hasAttrs = p.kuah || p.hangat || p.dingin || p.pedas > 0 || p.manis > 0 || p.gurih > 0;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: adminElevatedCardDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          p.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2D2522)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: isGoogle ? const Color(0xFFE6F0FA) : const Color(0xFFE8F5EE),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          isGoogle ? 'Google / OSM' : 'Pengguna',
                          style: TextStyle(
                            color: isGoogle ? const Color(0xFF1D5FB8) : const Color(0xFF2E6B4D),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('${p.address}, ${p.city}', style: const TextStyle(fontSize: 13, color: Color(0xFF7A726D))),
                  const SizedBox(height: 6),
                  Text(
                    'Atribut: ${hasAttrs ? "lengkap" : "belum lengkap"} • ${p.priceRangeFormatted}',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF4A423E)),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFA62C22),
                            side: const BorderSide(color: Color(0xFFA62C22)),
                            minimumSize: const Size.fromHeight(42),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () => onRejectPlace(p.id),
                          child: const Text('Tolak', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF2E6B4D),
                            minimumSize: const Size.fromHeight(42),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () => onVerifyPlace(p.id),
                          child: const Text('Verifikasi', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  Widget _buildFilterPill(String label, String value) {
    final selected = pendingFilter == value;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : const Color(0xFF4A423E),
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
      selected: selected,
      showCheckmark: false,
      selectedColor: const Color(0xFFC84825),
      backgroundColor: Colors.white,
      side: BorderSide(color: selected ? const Color(0xFFC84825) : const Color(0xFFE5DDD3)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      onSelected: (_) => onFilterChanged(value),
    );
  }
}
