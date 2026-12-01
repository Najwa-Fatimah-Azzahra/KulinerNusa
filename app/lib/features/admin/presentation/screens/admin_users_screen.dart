import 'package:flutter/material.dart';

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
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Cari nama atau email pengguna...',
              prefixIcon: const Icon(Icons.search),
              isDense: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: Colors.grey.shade100,
            ),
            onChanged: onSearchChanged,
          ),
        ),
        Expanded(
          child: users.isEmpty
              ? const Center(child: Text('Tidak ada pengguna ditemukan.', style: TextStyle(color: Colors.grey)))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: users.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, idx) {
                    final u = users[idx];
                    final userId = u['id'] as String;
                    final name = u['name'] as String? ?? 'Pengguna';
                    final email = u['email'] as String? ?? '-';
                    final role = u['role'] as String? ?? 'USER';
                    final isAdmin = role == 'ADMIN';
                    final isSelf = userId == currentUserId;

                    return Card(
                      elevation: 0.5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isAdmin ? Colors.green.shade300 : Colors.grey.shade200,
                          width: isAdmin ? 1.5 : 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: isAdmin ? Colors.green.shade100 : Colors.blue.shade100,
                              child: Text(
                                name.isNotEmpty ? name[0].toUpperCase() : 'U',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isAdmin ? Colors.green.shade900 : Colors.blue.shade900,
                                ),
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
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (isSelf) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                          decoration: BoxDecoration(
                                            color: Colors.blue.shade50,
                                            borderRadius: BorderRadius.circular(6),
                                            border: Border.all(color: Colors.blue.shade200),
                                          ),
                                          child: const Text('Anda', style: TextStyle(fontSize: 10, color: Colors.blue)),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(email, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (isSelf)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  'ADMIN',
                                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 11),
                                ),
                              )
                            else if (!isAdmin)
                              FilledButton.tonalIcon(
                                icon: const Icon(Icons.arrow_upward, size: 14),
                                label: const Text('Jadikan Admin', style: TextStyle(fontSize: 12)),
                                style: FilledButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  visualDensity: VisualDensity.compact,
                                ),
                                onPressed: () => onConfirmChangeRole(userId, name, 'ADMIN'),
                              )
                            else
                              OutlinedButton.icon(
                                icon: const Icon(Icons.arrow_downward, size: 14, color: Colors.orange),
                                label: const Text('Cabut Admin', style: TextStyle(fontSize: 12, color: Colors.orange)),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  visualDensity: VisualDensity.compact,
                                  side: const BorderSide(color: Colors.orange),
                                ),
                                onPressed: () => onConfirmChangeRole(userId, name, 'USER'),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
