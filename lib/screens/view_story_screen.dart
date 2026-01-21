import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../utils/id_helper.dart';
import 'profile_screen.dart';

class ViewStoryScreen extends StatefulWidget {
  final Map<String, dynamic> story;

  const ViewStoryScreen({super.key, required this.story});

  @override
  State<ViewStoryScreen> createState() => _ViewStoryScreenState();
}

class _ViewStoryScreenState extends State<ViewStoryScreen> {
  bool _isViewing = false;

  @override
  void initState() {
    super.initState();
    _markAsViewed();
  }

  Future<void> _markAsViewed() async {
    if (_isViewing) return;
    _isViewing = true;
    try {
      final storyMap = IdHelper.safeMap(widget.story);
      final storyId = IdHelper.safeIdToString(storyMap['_id']) ??
                     IdHelper.safeIdToString(storyMap['id']) ??
                     '';
      if (storyId.isNotEmpty) {
        await ApiService.post('/stories/$storyId/view', {});
      }
    } catch (e) {
      // تجاهل الخطأ
    }
  }

  @override
  Widget build(BuildContext context) {
    final storyMap = IdHelper.safeMap(widget.story);
    final author = IdHelper.safeMap(storyMap['author']);
    final authorId = IdHelper.safeIdToString(author['_id']) ??
                    IdHelper.safeIdToString(author['id']) ??
                    '';

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Story Image/Video
          Center(
            child: storyMap['mediaType'] == 'image'
                ? Image.network(
                    storyMap['mediaUrl']?.toString() ?? '',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stack) {
                      return Container(
                        color: Colors.grey[900],
                        child: const Center(
                          child: Icon(
                            Icons.broken_image,
                            color: Colors.white,
                            size: 60,
                          ),
                        ),
                      );
                    },
                  )
                : Container(
                    color: Colors.grey[900],
                    child: const Center(
                      child: Icon(
                        Icons.video_library,
                        color: Colors.white,
                        size: 60,
                      ),
                    ),
                  ),
          ),
          // Top Bar
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ProfileScreen(userId: authorId),
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                                gradient: LinearGradient(
                                  colors: [
                                    Theme.of(context).primaryColor,
                                    Theme.of(context).primaryColor.withOpacity(0.7),
                                  ],
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  (author['username'] ?? 'U')
                                      .toString()
                                      .substring(0, 1)
                                      .toUpperCase(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  author['username']?.toString() ?? 'مستخدم',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                if (storyMap['createdAt'] != null)
                                  Text(
                                    _formatDate(storyMap['createdAt']?.toString()),
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.7),
                                      fontSize: 12,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Caption
          if (storyMap['caption'] != null &&
              storyMap['caption'].toString().isNotEmpty)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withOpacity(0.8),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Text(
                  storyMap['caption'].toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return '';
    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays > 0) {
        return 'منذ ${difference.inDays} يوم';
      } else if (difference.inHours > 0) {
        return 'منذ ${difference.inHours} ساعة';
      } else if (difference.inMinutes > 0) {
        return 'منذ ${difference.inMinutes} دقيقة';
      } else {
        return 'الآن';
      }
    } catch (e) {
      return dateString;
    }
  }
}
