import 'package:flutter/material.dart';
import '../utils/id_helper.dart';

class MemberItem extends StatelessWidget {
  final Map<String, dynamic> member;
  final String mainAdminId;
  final bool isCurrentUserAdmin;
  final String currentUserId;
  final VoidCallback onRemove;
  final VoidCallback onPromoteToAdmin;
  final VoidCallback onDemoteFromAdmin;
  final bool canSeeNames;

  const MemberItem({
    super.key,
    required this.member,
    required this.mainAdminId,
    required this.isCurrentUserAdmin,
    required this.currentUserId,
    required this.onRemove,
    required this.onPromoteToAdmin,
    required this.onDemoteFromAdmin,
    this.canSeeNames = true,
  });

  @override
  Widget build(BuildContext context) {
    final memberMap = IdHelper.safeMap(member);
    final memberId = IdHelper.safeIdToString(
      memberMap['_id'] ?? memberMap['id'] ?? memberMap['userId'],
    );
    final username = memberMap['username']?.toString() ?? '';
    final firstName = memberMap['firstName']?.toString() ?? '';
    final lastName = memberMap['lastName']?.toString() ?? '';
    final avatar = memberMap['avatar']?.toString() ?? '';
    final isMainAdmin = memberId == mainAdminId;

    // Better name logic - prefer username over "مستخدم غير معروف"
    final displayName = canSeeNames
        ? ((firstName.isNotEmpty && lastName.isNotEmpty)
            ? '$firstName $lastName'.trim()
            : (firstName.isNotEmpty)
                ? firstName
                : (lastName.isNotEmpty)
                    ? lastName
                    : (username.isNotEmpty && username != 'مستخدم غير معروف')
                        ? username
                        : (memberId.isNotEmpty ? memberId : 'مستخدم غير معروف'))
        : 'عضو مخفي';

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
            if (isMainAdmin)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'المسؤول الأساسي',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
              ),
            if (!isMainAdmin && (memberId != currentUserId || isCurrentUserAdmin))
              PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'promote':
                      onPromoteToAdmin();
                      break;
                    case 'remove':
                      onRemove();
                      break;
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'promote',
                    child: Row(
                      children: [
                        Icon(Icons.star, color: Colors.orange),
                        SizedBox(width: 8),
                        Text('ترقية إلى أدمن'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'remove',
                    child: Row(
                      children: [
                        Icon(Icons.person_remove, color: Colors.red),
                        SizedBox(width: 8),
                        Text('إزالة من التكتل'),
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
