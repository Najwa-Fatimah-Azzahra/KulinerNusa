import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_chips.dart';
import '../../../../core/widgets/app_text_field.dart';

class AdminUsersBody extends StatelessWidget {
  final List<Map<String, dynamic>> users;
  final String? currentUserId;
  final ValueChanged<String> onSearchChanged;
  final void Function(String userId, String userName, String targetRole) onConfirmChangeRole;

  const AdminUsersBody({
    super.key,
    required this.users,
    required this.currentUserId,
    required this.onSearchChanged,
    required this.onConfirmChangeRole,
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
                    final isAdmin = role == 'ADMIN';
                    final isSelf = userId == currentUserId;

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
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: AppColors.cream,
                            child: Text(
                              name.isNotEmpty ? name[0].toUpperCase() : 'U',
                              style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.brownDark),
                            ),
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
                                Text(email, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (isSelf)
                            const TagPill(label: 'ADMIN', variant: TagPillVariant.cream)
                          else if (!isAdmin)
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
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
