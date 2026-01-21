import 'package:flutter/material.dart';
import '../utils/id_helper.dart';
import 'admin_item.dart';

class AdminsTab extends StatelessWidget {
  final List<dynamic> admins;
  final String mainAdminId;
  final bool isCurrentUserMainAdmin;
  final String currentUserId;
  final bool canSeeNames;
  final Function(String) onDemoteFromAdmin;

  const AdminsTab({
    super.key,
    required this.admins,
    required this.mainAdminId,
    required this.isCurrentUserMainAdmin,
    required this.currentUserId,
    this.canSeeNames = true,
    required this.onDemoteFromAdmin,
  });

  @override
  Widget build(BuildContext context) {
    if (admins.isEmpty) {
      return const Center(
        child: Text('لا يوجد أدمنز'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: admins.length,
      itemBuilder: (context, index) {
        final admin = admins[index];

        // Handle case where admin might be a String (ID) instead of Map
        final adminMap = admin is String ? {'_id': admin} : IdHelper.safeMap(admin);
        final adminId = IdHelper.safeIdToString(
          adminMap['_id'] ?? adminMap['id'] ?? adminMap['userId'],
        );

        return AdminItem(
          admin: adminMap,
          mainAdminId: mainAdminId,
          isCurrentUserMainAdmin: isCurrentUserMainAdmin,
          currentUserId: currentUserId,
          canSeeNames: canSeeNames,
          onDemote: () => onDemoteFromAdmin(adminId),
        );
      },
    );
  }
}
