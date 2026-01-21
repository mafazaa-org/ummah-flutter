import 'package:flutter/material.dart';
import '../utils/id_helper.dart';

class AdminItem extends StatelessWidget {
  final Map<String, dynamic> admin;
  final String mainAdminId;
  final bool isCurrentUserMainAdmin;
  final String currentUserId;
  final VoidCallback onDemote;
  final bool canSeeNames;

  const AdminItem({
    super.key,
    required this.admin,
    required this.mainAdminId,
    required this.isCurrentUserMainAdmin,
    required this.currentUserId,
    required this.onDemote,
    this.canSeeNames = true,
  });

  @override
  Widget build(BuildContext context) {
    final adminMap = IdHelper.safeMap(admin);
    final adminId = IdHelper.safeIdToString(
      adminMap['_id'] ?? adminMap['id'] ?? adminMap['userId'],
    );
    final username = adminMap['username']?.toString() ?? '';
    final firstName = adminMap['firstName']?.toString() ?? '';
    final lastName = adminMap['lastName']?.toString() ?? '';
    final avatar = adminMap['avatar']?.toString() ?? '';
    final isMainAdmin = adminId == mainAdminId;

    // Better name logic
    final displayName = canSeeNames
        ? ((firstName.isNotEmpty && lastName.isNotEmpty)
            ? '$firstName $lastName'.trim()
            : (firstName.isNotEmpty)
                ? firstName
                : (lastName.isNotEmpty)
                    ? lastName
                    : (username.isNotEmpty ? username : (adminId.isNotEmpty ? adminId : 'أدمن غير معروف')))
        : (isMainAdmin ? 'أدمن مخفي' : 'عضو مخفي');

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage: avatar.isNotEmpty && avatar.startsWith('http')
              ? NetworkImage(avatar)
              : null,
          child: avatar.isEmpty || !avatar.startsWith('http')
              ? const Icon(Icons.person)
              : null,
        ),
        title: Text(displayName),
        subtitle: username.isNotEmpty ? Text('@$username') : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: isMainAdmin ? Colors.red : Colors.orange,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                isMainAdmin ? 'المسؤول الأساسي' : 'أدمن',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                ),
              ),
            ),
            if (!isMainAdmin && adminId != currentUserId)
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'demote') {
                    onDemote();
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'demote',
                    child: Row(
                      children: [
                        Icon(Icons.star_border, color: Colors.red),
                        SizedBox(width: 8),
                        Text('إزالة صلاحيات الأدمن'),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
