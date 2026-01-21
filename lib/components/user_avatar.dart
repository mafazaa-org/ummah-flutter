import 'package:flutter/material.dart';
import '../constants/figma_style.dart';

class UserAvatar extends StatelessWidget {
  final String? avatarUrl;
  final String? username;
  final double radius;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? iconColor;

  const UserAvatar({
    super.key,
    this.avatarUrl,
    this.username,
    this.radius = 20,
    this.onTap,
    this.backgroundColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final defaultBackgroundColor = backgroundColor ?? FigmaStyle.primary.withOpacity(0.2);
    final defaultIconColor = iconColor ?? FigmaStyle.primary;

    final avatar = CircleAvatar(
      radius: radius,
      backgroundColor: defaultBackgroundColor,
      backgroundImage: (avatarUrl?.isNotEmpty == true && avatarUrl!.startsWith('http'))
          ? NetworkImage(avatarUrl!)
          : null,
      child: (avatarUrl?.isEmpty != false || !avatarUrl!.startsWith('http'))
          ? Icon(
              Icons.person,
              color: defaultIconColor,
              size: radius * 0.8,
            )
          : null,
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: avatar,
      );
    }

    return avatar;
  }
}
