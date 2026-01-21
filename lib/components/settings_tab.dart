import 'package:flutter/material.dart';
import 'group_settings_card.dart';

class SettingsTab extends StatelessWidget {
  final bool allowMembersToPost;
  final ValueChanged<bool> onToggleAllowMembersToPost;
  final VoidCallback onManageJoinRequests;
  final bool showMemberNames;
  final ValueChanged<bool> onToggleShowMemberNames;

  const SettingsTab({
    super.key,
    required this.allowMembersToPost,
    required this.onToggleAllowMembersToPost,
    required this.onManageJoinRequests,
    required this.showMemberNames,
    required this.onToggleShowMemberNames,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'إعدادات المجموعة',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          GroupSettingsCard(
            allowMembersToPost: allowMembersToPost,
            onToggleAllowMembersToPost: onToggleAllowMembersToPost,
            showMemberNames: showMemberNames,
            onToggleShowMemberNames: onToggleShowMemberNames,
          ),
          const SizedBox(height: 20),
          const Text(
            'طلبات الانضمام',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          ManageJoinRequestsButton(
            onPressed: onManageJoinRequests,
          ),
        ],
      ),
    );
  }
}
