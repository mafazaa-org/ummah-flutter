import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/figma_style.dart';

/// Post Card Widget (Figma-aligned visuals for Explore feed).
class PostCardDark extends StatelessWidget {
  final String userAvatar;
  final String userName;
  final String userHandle;
  final String? postImage;
  final String postText;
  final int likes;
  final int comments;
  final bool isLiked;
  final bool isBookmarked;
  final bool isRepost;
  final Map<String, dynamic>? originalPost;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onBookmark;
  final VoidCallback onRepost;
  final VoidCallback onProfileTap;
  final String? postId; // For copy link functionality
  final String? groupName; // Group name if post is from a group

  const PostCardDark({
    Key? key,
    required this.userAvatar,
    required this.userName,
    required this.userHandle,
    this.postImage,
    required this.postText,
    required this.likes,
    required this.comments,
    this.isLiked = false,
    this.isBookmarked = false,
    this.isRepost = false,
    this.originalPost,
    required this.onLike,
    required this.onComment,
    required this.onBookmark,
    required this.onRepost,
    required this.onProfileTap,
    this.postId,
    this.groupName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: FigmaStyle.surface,
        borderRadius: BorderRadius.circular(FigmaStyle.radiusMedium),
        boxShadow: FigmaStyle.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                GestureDetector(
                  onTap: onProfileTap,
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: FigmaStyle.bubbleOther,
                    backgroundImage: (userAvatar.isNotEmpty && userAvatar.startsWith('http'))
                        ? NetworkImage(userAvatar)
                        : null,
                    child: (!userAvatar.isNotEmpty || !userAvatar.startsWith('http'))
                        ? const Icon(
                            Icons.person,
                            color: FigmaStyle.textSecondary,
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        style: const TextStyle(
                          color: FigmaStyle.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          fontFamily: FigmaStyle.fontFamily,
                          fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        userHandle,
                        style: const TextStyle(
                          color: FigmaStyle.textSecondary,
                          fontSize: 13,
                          fontFamily: FigmaStyle.fontFamily,
                          fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                // Group name badge if post is from a group
                if (groupName != null && groupName!.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: FigmaStyle.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(FigmaStyle.radiusSmall),
                      border: Border.all(
                        color: FigmaStyle.primary.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.groups,
                          size: 14,
                          color: FigmaStyle.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          groupName!,
                          style: const TextStyle(
                            color: FigmaStyle.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            fontFamily: FigmaStyle.fontFamily,
                            fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(width: 8),
                SizedBox(
                  width: 32,
                  height: 32,
                  child: PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    onSelected: (value) {
                      // Handle menu item selection
                      switch (value) {
                        case 'hide':
                          // TODO: Hide post functionality not implemented yet
                          // Need to add API endpoint for hiding posts or store hidden posts locally
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('سيتم إضافة خاصية إخفاء المنشور قريباً'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                          break;
                        case 'copy_link':
                          // Copy link functionality
                          if (postId != null) {
                            final link = 'https://ummah.app/post/$postId';
                            Clipboard.setData(ClipboardData(text: link));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('تم نسخ الرابط'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }
                          break;
                      }
                    },
                    itemBuilder: (BuildContext context) => [
                      const PopupMenuItem<String>(
                        value: 'hide',
                        child: Row(
                          children: [
                            Icon(Icons.visibility_off, size: 18),
                            SizedBox(width: 8),
                            Text('إخفاء المنشور'),
                          ],
                        ),
                      ),
                      const PopupMenuItem<String>(
                        value: 'copy_link',
                        child: Row(
                          children: [
                            Icon(Icons.link, size: 18),
                            SizedBox(width: 8),
                            Text('نسخ الرابط'),
                          ],
                        ),
                      ),
                    ],
                    icon: const Icon(
                      Icons.more_vert,
                      color: FigmaStyle.textSecondary,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Post Text
          if (postText.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Text(
                postText,
                style: const TextStyle(
                  color: FigmaStyle.textPrimary,
                  fontSize: 15,
                  height: 1.4,
                  fontFamily: FigmaStyle.fontFamily,
                  fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                ),
              ),
            ),

          // Original Post (if this is a repost)
          if (isRepost && originalPost != null)
            Container(
              margin: const EdgeInsets.all(15),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: FigmaStyle.surface.withOpacity(0.5),
                borderRadius: BorderRadius.circular(FigmaStyle.radiusMedium),
                border: Border.all(color: FigmaStyle.divider.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Original post author
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: FigmaStyle.bubbleOther,
                        backgroundImage: (originalPost!['author']?['avatar']?.isNotEmpty ?? false)
                            ? NetworkImage(originalPost!['author']['avatar'])
                            : null,
                        child: (!(originalPost!['author']?['avatar']?.isNotEmpty ?? false))
                            ? const Icon(
                                Icons.person,
                                color: FigmaStyle.textSecondary,
                                size: 16,
                              )
                            : null,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${originalPost!['author']?['firstName'] ?? ''} ${originalPost!['author']?['lastName'] ?? ''}'.trim(),
                          style: const TextStyle(
                            color: FigmaStyle.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Original post content
                  if (originalPost!['content']?.isNotEmpty ?? false)
                    Text(
                      originalPost!['content'],
                      style: const TextStyle(
                        color: FigmaStyle.textSecondary,
                        fontSize: 14,
                        height: 1.3,
                      ),
                    ),
                  // Original post image
                  if (originalPost!['images']?.isNotEmpty ?? false)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(FigmaStyle.radiusSmall),
                        child: Image.network(
                          originalPost!['images'][0],
                          width: double.infinity,
                          height: 150,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            height: 150,
                            color: FigmaStyle.bubbleOther,
                            child: const Icon(
                              Icons.image,
                              color: FigmaStyle.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

          // Post Image (only show if not a repost or if original post doesn't have image)
          if (!isRepost && postImage != null && postImage!.isNotEmpty && postImage!.startsWith('http'))
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(FigmaStyle.radiusMedium),
                child: Image.network(
                  postImage!,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      height: 200,
                      color: FigmaStyle.bubbleOther,
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 200,
                      color: FigmaStyle.bubbleOther,
                      child: const Icon(
                        Icons.image,
                        color: FigmaStyle.textSecondary,
                        size: 48,
                      ),
                    );
                  },
                ),
              ),
            ),

          // Actions Row
          Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Row(
                    children: [
                      _ActionButton(
                        icon: isLiked ? Icons.favorite : Icons.favorite_border,
                        color: isLiked ? Colors.red : FigmaStyle.textSecondary,
                        count: likes,
                        onTap: onLike,
                      ),
                      const SizedBox(width: 16),
                      _ActionButton(
                        icon: Icons.comment_outlined,
                        color: FigmaStyle.textSecondary,
                        count: comments,
                        onTap: onComment,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: Icon(
                            isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                            color: isBookmarked
                                ? FigmaStyle.primary
                                : FigmaStyle.textSecondary,
                            size: 20,
                          ),
                          onPressed: onBookmark,
                        ),
                      ),
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(
                            Icons.repeat_outlined,
                            color: FigmaStyle.textSecondary,
                            size: 20,
                          ),
                          onPressed: onRepost,
                          tooltip: 'إعادة نشر',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final int count;
  final VoidCallback onTap;

  const _ActionButton({
    Key? key,
    required this.icon,
    required this.color,
    required this.count,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          if (count > 0) ...[
            const SizedBox(width: 6),
            Text(
              _formatCount(count),
              style: const TextStyle(
                color: FigmaStyle.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                fontFamily: FigmaStyle.fontFamily,
                fontFamilyFallback: FigmaStyle.fontFamilyFallback,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }
}
