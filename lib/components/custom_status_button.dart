import 'package:flutter/material.dart';

class CustomStatusButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color backgroundColor;
  final Color textColor;
  final VoidCallback? onPressed;
  final bool isLoading;
  final double? width;

  const CustomStatusButton({
    super.key,
    required this.text,
    required this.icon,
    required this.backgroundColor,
    this.textColor = Colors.white,
    this.onPressed,
    this.isLoading = false,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final button = Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: backgroundColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: backgroundColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: backgroundColor),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              color: backgroundColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );

    final widget = isLoading
        ? Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          )
        : onPressed != null
            ? InkWell(
                onTap: onPressed,
                borderRadius: BorderRadius.circular(8),
                child: button,
              )
            : button;

    if (width != null) {
      return SizedBox(
        width: width,
        child: widget,
      );
    }

    return widget;
  }
}
