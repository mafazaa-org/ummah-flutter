import 'package:flutter/material.dart';
import '../constants/figma_style.dart';

/// Story Circle Widget (Instagram-style)
class StoryCircle extends StatelessWidget {
  final String imageUrl;
  final String name;
  final bool isViewed;
  final bool isAdd;
  final VoidCallback onTap;

  const StoryCircle({
    Key? key,
    required this.imageUrl,
    required this.name,
    this.isViewed = false,
    this.isAdd = false,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: isAdd
                    ? Border.all(
                        color: FigmaStyle.textSecondary,
                        width: 2,
                        style: BorderStyle.solid,
                      )
                    : null,
                gradient: isViewed || isAdd
                    ? null
                    : LinearGradient(
                        colors: <Color>[
                          FigmaStyle.primary,
                          FigmaStyle.primary.withOpacity(0.75),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
              ),
              padding: const EdgeInsets.all(3),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: FigmaStyle.surface,
                  border: Border.all(
                    color: FigmaStyle.surface,
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: isAdd
                      ? Container(
                          color: FigmaStyle.bubbleOther,
                          child: const Icon(
                            Icons.add,
                            color: FigmaStyle.primary,
                            size: 28,
                          ),
                        )
                      : (imageUrl.isNotEmpty && imageUrl.startsWith('http'))
                          ? Image.network(
                              imageUrl,
                              fit: BoxFit.cover,
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return Container(
                                  color: FigmaStyle.bubbleOther,
                                  child: const Center(
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                );
                              },
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: FigmaStyle.bubbleOther,
                                  child: const Icon(
                                    Icons.person,
                                    color: FigmaStyle.textSecondary,
                                  ),
                                );
                              },
                            )
                          : Container(
                              color: FigmaStyle.bubbleOther,
                              child: const Icon(
                                Icons.person,
                                color: FigmaStyle.textSecondary,
                              ),
                            ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: FigmaStyle.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w400,
                fontFamily: FigmaStyle.fontFamily,
                fontFamilyFallback: FigmaStyle.fontFamilyFallback,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
