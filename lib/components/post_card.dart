import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../utils/id_helper.dart';
import '../theme/app_theme_dark.dart';
import 'social_action_button.dart';

class PostCard extends StatelessWidget {
  final Map<String, dynamic> post;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onBookmark;
  final VoidCallback? onShare;
  final VoidCallback? onPin;
  final VoidCallback? onProfileTap;
  final bool isPinned;
  final bool showFullContent;

  const PostCard({
    super.key,
    required this.post,
    this.onLike,
    this.onComment,
    this.onBookmark,
    this.onShare,
    this.onProfileTap,
    this.onPin,
    this.isPinned = false,
    this.showFullContent = true,
  });

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays == 0) {
        return 'اليوم';
      } else if (difference.inDays == 1) {
        return 'أمس';
      } else if (difference.inDays < 7) {
        return 'منذ ${difference.inDays} أيام';
      } else {
        return '${date.day}/${date.month}/${date.year}';
      }
    } catch (e) {
      return 'حديثاً';
    }
  }

  bool _isVideo(String url) {
    final lowerUrl = url.toLowerCase();
    return lowerUrl.endsWith('.mp4') || 
           lowerUrl.endsWith('.mov') || 
           lowerUrl.endsWith('.avi') ||
           lowerUrl.endsWith('.webm');
  }

  @override
  Widget build(BuildContext context) {
    final postMap = IdHelper.safeMap(post);
    final author = IdHelper.safeMap(postMap['author']);
    final authorName = author['username']?.toString() ?? 'مستخدم';
    final authorAvatar = author['avatar']?.toString() ?? '';
    final content = postMap['content']?.toString() ?? '';
    final createdAt = postMap['createdAt']?.toString() ?? '';
    final images = IdHelper.safeList(postMap['images']);
    final likes = IdHelper.safeList(postMap['likes']);
    final likesCount = likes.length;
    final comments = IdHelper.safeList(postMap['comments']).length;
    
    return Card(
      color: AppThemeDark.surfaceCard,
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppThemeDark.radiusMedium),
        side: const BorderSide(color: AppThemeDark.borderColor),
      ),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Author info
            Row(
              children: [
                GestureDetector(
                  onTap: onProfileTap,
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: AppThemeDark.backgroundMain,
                    backgroundImage: authorAvatar.isNotEmpty && authorAvatar.startsWith('http')
                        ? NetworkImage(authorAvatar)
                        : null,
                    child: authorAvatar.isEmpty || !authorAvatar.startsWith('http')
                        ? const Icon(Icons.person, color: AppThemeDark.primaryIndigo)
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        authorName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: AppThemeDark.textPrimary,
                        ),
                      ),
                      Text(
                        _formatDate(createdAt),
                        style: const TextStyle(
                          color: AppThemeDark.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onPin != null)
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'pin' && onPin != null) onPin!();
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'pin',
                        child: Row(
                          children: [
                            Icon(
                              isPinned ? Icons.push_pin_outlined : Icons.push_pin,
                              size: 20,
                              color: AppThemeDark.textPrimary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isPinned ? 'إلغاء التثبيت' : 'تثبيت المنشور',
                              style: const TextStyle(color: AppThemeDark.textPrimary),
                            ),
                          ],
                        ),
                      ),
                    ],
                    icon: const Icon(Icons.more_vert, color: AppThemeDark.textSecondary),
                    color: AppThemeDark.surfaceCardSecondary,
                  ),
              ],
            ),
            const SizedBox(height: 12),

            const SizedBox(height: 12),
            
            if (isPinned)
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  children: [
                    const Icon(Icons.push_pin, size: 16, color: AppThemeDark.primaryIndigo),
                    const SizedBox(width: 4),
                    const Text(
                      'منشور مثبت',
                      style: TextStyle(
                        color: AppThemeDark.primaryIndigo,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

            // Post content
            if (content.isNotEmpty)
              Text(
                content,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: AppThemeDark.textPrimary,
                ),
              ),

            // Images/Video Gallery
            if (images.isNotEmpty) ...[
              const SizedBox(height: 12),
              if (images.length == 1)
                // Single image/video
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppThemeDark.radiusMedium),
                  child: _isVideo(images[0])
                      ? Container(
                          height: 300,
                          color: AppThemeDark.surfaceCardSecondary,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CachedNetworkImage(
                                imageUrl: images[0],
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: 300,
                                placeholder: (context, url) => Container(
                                  color: AppThemeDark.surfaceCardSecondary,
                                  child: const Center(
                                    child: CircularProgressIndicator(
                                      color: AppThemeDark.primaryIndigo,
                                    ),
                                  ),
                                ),
                                errorWidget: (context, url, error) => Container(
                                  color: AppThemeDark.surfaceCardSecondary,
                                  child: const Icon(
                                    Icons.videocam,
                                    size: 64,
                                    color: AppThemeDark.textSecondary,
                                  ),
                                ),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.3),
                                  shape: BoxShape.circle,
                                ),
                                padding: const EdgeInsets.all(16),
                                child: const Icon(
                                  Icons.play_circle_filled,
                                  size: 64,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        )
                      : CachedNetworkImage(
                          imageUrl: images[0],
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: 300,
                          placeholder: (context, url) => Container(
                            height: 300,
                            color: AppThemeDark.surfaceCardSecondary,
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: AppThemeDark.primaryIndigo,
                              ),
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            height: 300,
                            color: AppThemeDark.surfaceCardSecondary,
                            child: const Icon(
                              Icons.broken_image,
                              size: 64,
                              color: AppThemeDark.textSecondary,
                            ),
                          ),
                        ),
                )
              else
                // Multiple images - Grid view
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: images.length == 2 ? 2 : 3,
                    crossAxisSpacing: 4,
                    mainAxisSpacing: 4,
                    childAspectRatio: 1,
                  ),
                  itemCount: images.length > 9 ? 9 : images.length,
                  itemBuilder: (context, index) {
                    final imageUrl = images[index];
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          _isVideo(imageUrl)
                              ? Container(
                                  color: AppThemeDark.surfaceCardSecondary,
                                  child: const Center(
                                    child: Icon(
                                      Icons.play_circle_outline,
                                      size: 32,
                                      color: AppThemeDark.primaryIndigo,
                                    ),
                                  ),
                                )
                              : CachedNetworkImage(
                                  imageUrl: imageUrl,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Container(
                                    color: AppThemeDark.surfaceCardSecondary,
                                    child: const Center(
                                      child: CircularProgressIndicator(
                                        color: AppThemeDark.primaryIndigo,
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  ),
                                  errorWidget: (context, url, error) => Container(
                                    color: AppThemeDark.surfaceCardSecondary,
                                    child: const Icon(
                                      Icons.broken_image,
                                      size: 32,
                                      color: AppThemeDark.textSecondary,
                                    ),
                                  ),
                                ),
                          if (index == 8 && images.length > 9)
                            Container(
                              color: Colors.black.withOpacity(0.6),
                              child: Center(
                                child: Text(
                                  '+${images.length - 9}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
            ],

            const SizedBox(height: 16),
            const Divider(color: AppThemeDark.borderColor),
            const SizedBox(height: 8),

            // Actions
            Row(
              children: [
                SocialActionButton(
                  icon: Icons.favorite_border,
                  count: likesCount,
                  onTap: onLike,
                  color: AppThemeDark.textSecondary,
                  activeColor: AppThemeDark.heartRed,
                ),
                const SizedBox(width: 24),
                SocialActionButton(
                  icon: Icons.comment_outlined,
                  count: comments,
                  onTap: onComment,
                  color: AppThemeDark.textSecondary,
                ),
                const Spacer(),
                if (onBookmark != null)
                  IconButton(
                    icon: const Icon(Icons.bookmark_border, size: 20, color: AppThemeDark.textSecondary),
                    onPressed: onBookmark,
                  ),
                if (onShare != null)
                  IconButton(
                    icon: const Icon(Icons.share_outlined, size: 20, color: AppThemeDark.textSecondary),
                    onPressed: onShare,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
