import 'package:flutter/material.dart';

class GroupSettingsCard extends StatelessWidget {
  final bool allowMembersToPost;
  final ValueChanged<bool> onToggleAllowMembersToPost;
  final bool showMemberNames;
  final ValueChanged<bool> onToggleShowMemberNames;

  const GroupSettingsCard({
    super.key,
    required this.allowMembersToPost,
    required this.onToggleAllowMembersToPost,
    required this.showMemberNames,
    required this.onToggleShowMemberNames,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'السماح للأعضاء بالنشر',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        allowMembersToPost
                            ? 'الأعضاء يمكنهم نشر المنشورات'
                            : 'فقط الأدمنز يمكنهم النشر',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: allowMembersToPost,
                  onChanged: onToggleAllowMembersToPost,
                  activeColor: Colors.blue,
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'إظهار أسماء الأعضاء لغير الأعضاء/الأدمنز',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        showMemberNames
                            ? 'الأسماء مرئية للجميع'
                            : 'الأسماء مخفية عن غير الأعضاء/الأدمنز',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: showMemberNames,
                  onChanged: onToggleShowMemberNames,
                  activeColor: Colors.blue,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ManageJoinRequestsButton extends StatelessWidget {
  final VoidCallback onPressed;

  const ManageJoinRequestsButton({
    super.key,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.pending),
      label: const Text('إدارة طلبات الانضمام'),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 48),
      ),
    );
  }
}
