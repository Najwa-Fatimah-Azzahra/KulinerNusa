import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../core/config/api_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_chips.dart';
import '../../../../core/widgets/app_text_field.dart';

class AdminUsersBody extends StatelessWidget {
  final List<Map<String, dynamic>> users;
  final String? currentUserId;
  final ValueChanged<String> onSearchChanged;
  final void Function(String userId, String userName, String targetRole) onConfirmChangeRole;
  final void Function(String userId, String userName) onConfirmDeleteUser;

  const AdminUsersBody({
    super.key,
    required this.users,
    required this.currentUserId,
    required this.onSearchChanged,
    required this.onConfirmChangeRole,
    required this.onConfirmDeleteUser,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: AppTextField(
            hintText: 'Cari nama atau email pengguna...',
            prefixIcon: Icons.search,
            onChanged: onSearchChanged,
          ),
        ),
        Expanded(
          child: users.isEmpty
              ? const Center(child: Text('Tidak ada pengguna ditemukan.', style: TextStyle(color: AppColors.muted)))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: users.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, idx) {
                    final u = users[idx];
                    final userId = u['id'] as String;
                    final name = u['name'] as String? ?? 'Pengguna';
                    final email = u['email'] as String? ?? '-';
                    final role = u['role'] as String? ?? 'USER';
                    final photoUrl = u['photoUrl'] as String?;
                    final isAdmin = role == 'ADMIN';
                    final isSelf = userId == currentUserId;
                    final avatarImg = _buildAvatarProvider(photoUrl);

                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isSelf ? AppColors.orange : AppColors.border,
                          width: isSelf ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: AppColors.cream,
                                backgroundImage: avatarImg,
                                child: avatarImg == null
                                    ? Text(
                                        name.isNotEmpty ? name[0].toUpperCase() : 'U',
                                        style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.brownDark),
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            name,
                                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.ink),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        if (isSelf) ...[
                                          const SizedBox(width: 6),
                                          const TagPill(label: 'Anda', variant: TagPillVariant.cream),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      email,
                                      style: const TextStyle(fontSize: 12, color: AppColors.muted),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelf) ...[
                                const SizedBox(width: 8),
                                const TagPill(label: 'ADMIN', variant: TagPillVariant.cream),
                              ],
                            ],
                          ),
                          if (!isSelf) ...[
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (!isAdmin)
                                  AccentButton(
                                    label: '↑ Jadikan Admin',
                                    fullWidth: false,
                                    onPressed: () => onConfirmChangeRole(userId, name, 'ADMIN'),
                                  )
                                else
                                  OutlineButton(
                                    label: '↓ Cabut Admin',
                                    fullWidth: false,
                                    onPressed: () => onConfirmChangeRole(userId, name, 'USER'),
                                  ),
                                const SizedBox(width: 8),
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.danger,
                                    side: BorderSide(color: AppColors.danger.withValues(alpha: 0.45)),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  ),
                                  onPressed: () => onConfirmDeleteUser(userId, name),
                                  icon: const Icon(Icons.delete_outline, size: 18),
                                  label: const Text('Hapus', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  ImageProvider? _buildAvatarProvider(String? url) {
    if (url == null || url.trim().isEmpty) return null;
    final trimmed = url.trim();
    if (trimmed.startsWith('data:')) {
      try {
        return MemoryImage(base64Decode(trimmed.split(',').last));
      } catch (_) {
        return null;
      }
    }
    final resolved = trimmed.startsWith('http')
        ? trimmed
        : '${kApiBaseUrl.replaceAll('/api/v1', '')}$trimmed';
    return CachedNetworkImageProvider(resolved);
  }
}
