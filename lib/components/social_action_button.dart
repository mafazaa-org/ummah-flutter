import 'package:flutter/material.dart';

class SocialActionButton extends StatelessWidget {
  final IconData icon;
  final int count;
  final Color? color;
  final Color? activeColor; // Added
  final bool isActive;
  final VoidCallback? onTap;

  const SocialActionButton({
    super.key,
    required this.icon,
    required this.count,
    this.color,
    this.activeColor, // Added
    this.isActive = false,
    this.onTap,
  });

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final defaultColor = color ?? theme.textTheme.bodyMedium?.color ?? Colors.grey;
    final effectiveActiveColor = activeColor ?? theme.primaryColor; // Logic for active color

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isActive ? effectiveActiveColor : defaultColor,
            ),
            if (count > 0) ...[
              const SizedBox(width: 6),
              Text(
                _formatCount(count),
                style: TextStyle(
                  color: defaultColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
