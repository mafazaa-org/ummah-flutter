import 'package:flutter/material.dart';
import '../utils/id_helper.dart';
import 'member_item.dart';

class MembersTab extends StatelessWidget {
  final List<dynamic> members;
  final String mainAdminId;
  final bool isCurrentUserAdmin;
  final String currentUserId;
  final bool canSeeNames;
  final Function(String) onRemoveMember;
  final Function(String) onPromoteToAdmin;

  const MembersTab({
    super.key,
    required this.members,
    required this.mainAdminId,
    required this.isCurrentUserAdmin,
    required this.currentUserId,
    this.canSeeNames = true,
    required this.onRemoveMember,
    required this.onPromoteToAdmin,
  });

  @override
  Widget build(BuildContext context) {
    if (members.isEmpty) {
      return const Center(
        child: Text('لا يوجد أعضاء'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: members.length,
      itemBuilder: (context, index) {
        final member = members[index];

        // Handle case where member might be a String (ID) instead of Map
        final memberMap = member is String ? {'_id': member} : IdHelper.safeMap(member);
        final memberId = IdHelper.safeIdToString(
          memberMap['_id'] ?? memberMap['id'] ?? memberMap['userId'],
        );

        return MemberItem(
          member: memberMap,
          mainAdminId: mainAdminId,
          isCurrentUserAdmin: isCurrentUserAdmin,
          currentUserId: currentUserId,
          canSeeNames: canSeeNames,
          onRemove: () => onRemoveMember(memberId),
          onPromoteToAdmin: () => onPromoteToAdmin(memberId),
          onDemoteFromAdmin: () {}, // Not used in members tab
        );
      },
    );
  }
}
