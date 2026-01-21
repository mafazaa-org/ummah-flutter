import 'package:flutter/material.dart';
import '../utils/id_helper.dart';
import 'user_avatar.dart';

class UserCard extends StatelessWidget {
  final Map<String, dynamic> user;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool showEmail;
  final double elevation;

  const UserCard({
    super.key,
    required this.user,
    this.onTap,
    this.trailing,
    this.showEmail = false,
    this.elevation = 2,
  });

  @override
  Widget build(BuildContext context) {
    final userMap = IdHelper.safeMap(user);
    final userId = IdHelper.safeIdToString(userMap['_id']);
    final username = userMap['username']?.toString() ?? 'مستخدم';
    final firstName = userMap['firstName']?.toString() ?? '';
    final lastName = userMap['lastName']?.toString() ?? '';
    final email = userMap['email']?.toString() ?? '';
    final avatar = userMap['avatar']?.toString() ?? '';

    final displayName = firstName.isNotEmpty || lastName.isNotEmpty
        ? '$firstName $lastName'.trim()
        : username;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: elevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              UserAvatar(
                avatarUrl: avatar,
                username: username,
                radius: 28,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '@$username',
                      style: TextStyle(
                        fontSize: 14,
                        color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                      ),
                    ),
                    if (showEmail && email.isNotEmpty)
                      Text(
                        email,
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.6),
                        ),
                      ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}
