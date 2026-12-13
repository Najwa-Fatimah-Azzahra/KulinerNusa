import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../data/review_service.dart';

class ReviewScreen extends StatefulWidget {
  final String placeId;
  final String placeName;

  const ReviewScreen({super.key, required this.placeId, required this.placeName});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  final _commentController = TextEditingController();
  final _reviewService = ReviewService();
  final _picker = ImagePicker();

  int _rating = 5;
  final List<XFile> _selectedPhotos = [];
  bool _isLoading = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _pickPhotos() async {
    if (_selectedPhotos.length >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Maksimal 3 foto ulasan')));
      return;
    }
    try {
      final picked = await _picker.pickMultiImage(limit: 3 - _selectedPhotos.length);
      if (picked.isNotEmpty) {
        setState(() {
          for (final f in picked) {
            if (_selectedPhotos.length < 3) _selectedPhotos.add(f);
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memilih foto: $e')));
      }
    }
  }

  Future<void> _submit() async {
    setState(() => _isLoading = true);
    try {
      await _reviewService.submitReview(
        placeId: widget.placeId,
        rating: _rating,
        comment: _commentController.text,
        photos: _selectedPhotos,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ulasan berhasil dikirim!')));
        context.pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal mengirim ulasan: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          AppHeader.back(title: 'Tulis Ulasan'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.placeName,
                    style: const TextStyle(color: AppColors.ink, fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 18),
                  const Text('Beri Rating:', style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Row(
                    children: List.generate(5, (index) {
                      final starNum = index + 1;
                      return IconButton(
                        icon: Icon(
                          starNum <= _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                          color: AppColors.yellow,
                          size: 38,
                        ),
                        onPressed: () => setState(() => _rating = starNum),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  const Text('Ceritakan Pengalamanmu:', style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  AppTextField(
                    controller: _commentController,
                    maxLines: 4,
                    hintText: 'Rasa makanan, suasana, pelayanan, atau rekomendasi menu...',
                  ),
                  const SizedBox(height: 18),
                  const Text('Foto (Maks. 3):', style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      if (_selectedPhotos.length < 3)
                        InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: _pickPhotos,
                          child: Container(
                            width: 96,
                            height: 96,
                            decoration: BoxDecoration(
                              color: AppColors.cream,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.brown, width: 1.2),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_a_photo_outlined, color: AppColors.brown, size: 24),
                                SizedBox(height: 4),
                                Text('Tambah Foto', style: TextStyle(color: AppColors.brown, fontSize: 11, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                      ..._selectedPhotos.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final file = entry.value;
                        return Stack(
                          children: [
                            Container(
                              width: 96,
                              height: 96,
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.image_outlined, size: 32, color: AppColors.brown),
                                  const SizedBox(height: 4),
                                  Text(
                                    file.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 10, color: AppColors.muted),
                                  ),
                                ],
                              ),
                            ),
                            Positioned(
                              right: 4,
                              top: 4,
                              child: GestureDetector(
                                onTap: () => setState(() => _selectedPhotos.removeAt(idx)),
                                child: Container(
                                  decoration: const BoxDecoration(color: AppColors.brownDark, shape: BoxShape.circle),
                                  padding: const EdgeInsets.all(4),
                                  child: const Icon(Icons.close, size: 13, color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 28),
                  AccentButton(
                    label: 'Kirim Ulasan',
                    isLoading: _isLoading,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
