import 'package:flutter/material.dart';

class ImportSearchForm extends StatelessWidget {
  final String selectedCity;
  final List<String> cities;
  final TextEditingController keywordController;
  final bool loadingPreview;
  final ValueChanged<String> onCityChanged;
  final VoidCallback onSearch;

  const ImportSearchForm({
    super.key,
    required this.selectedCity,
    required this.cities,
    required this.keywordController,
    required this.loadingPreview,
    required this.onCityChanged,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<String>(
                  initialValue: selectedCity,
                  decoration: const InputDecoration(
                    labelText: 'Kota Target',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                  items: cities.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (val) {
                    if (val != null) onCityChanged(val);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: TextField(
                  controller: keywordController,
                  decoration: const InputDecoration(
                    labelText: 'Kata Kunci Kuliner',
                    hintText: 'misal: nasi krawu, rawon',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                  onSubmitted: (_) => onSearch(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: loadingPreview ? null : onSearch,
            icon: loadingPreview
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.search),
            label: Text(loadingPreview ? 'Mencari ke Google Places...' : 'Cari & Pratinjau Tempat'),
          ),
        ],
      ),
    );
  }
}

class ImportSourceBanners extends StatelessWidget {
  final bool isOsmMode;
  final bool isDemoMode;

  const ImportSourceBanners({
    super.key,
    required this.isOsmMode,
    required this.isDemoMode,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (isOsmMode)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5EE),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF2E6B4D).withValues(alpha: 0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.public, size: 16, color: Color(0xFF2E6B4D)),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Terhubung otomatis ke OpenStreetMap (Gratis) — menampilkan tempat makan asli di area target.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF2E6B4D), fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
        if (isDemoMode)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.lightbulb_outline, size: 16, color: Colors.blue.shade800),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Mode Simulasi: Data Google Places disimulasikan agar dapat diuji tanpa API Key berbayar.',
                    style: TextStyle(fontSize: 11, color: Colors.blue.shade900),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class ImportPreviewItemCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final bool isSelected;
  final ValueChanged<bool?> onChanged;

  const ImportPreviewItemCard({
    super.key,
    required this.item,
    required this.isSelected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final name = item['name'] as String? ?? 'Tanpa Nama';
    final address = item['address'] as String? ?? '-';
    final isDup = item['isDuplicate'] == true;
    final rating = item['googleRating'];
    final suggestedTags = (item['suggestedTags'] as List<dynamic>? ?? []).cast<String>();

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: isDup ? Colors.red.shade200 : (isSelected ? Colors.indigo.shade300 : Colors.grey.shade300),
          width: isSelected ? 1.5 : 1,
        ),
      ),
      color: isDup ? Colors.grey.shade50 : (isSelected ? Colors.indigo.shade50.withValues(alpha: 0.3) : Colors.white),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(value: isSelected, onChanged: isDup ? null : onChanged),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: isDup ? Colors.grey.shade700 : Colors.black87,
                          ),
                        ),
                      ),
                      if (isDup)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: Colors.red.shade100, borderRadius: BorderRadius.circular(6)),
                          child: const Text('Duplikat', style: TextStyle(fontSize: 10, color: Colors.red, fontWeight: FontWeight.bold)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    address,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (rating != null) ...[
                        const Icon(Icons.star, size: 13, color: Colors.amber),
                        const SizedBox(width: 2),
                        Text('$rating', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                        const SizedBox(width: 10),
                      ],
                      if (suggestedTags.isNotEmpty) ...[
                        const Text('Usulan: ', style: TextStyle(fontSize: 11, color: Colors.grey)),
                        Wrap(
                          spacing: 4,
                          children: suggestedTags
                              .map(
                                (tag) => Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                  decoration: BoxDecoration(
                                    color: Colors.teal.shade50,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: Colors.teal.shade200),
                                  ),
                                  child: Text(tag, style: TextStyle(fontSize: 9, color: Colors.teal.shade800)),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ],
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
