import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../utils/id_helper.dart';
import '../theme/app_theme_dark.dart';

class CommentsScreen extends StatefulWidget {
  final String postId;
  final String postContent;

  const CommentsScreen({
    super.key,
    required this.postId,
    required this.postContent,
  });

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  List<dynamic> _comments = [];
  bool _isLoading = true;
  final _commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadComments();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _loadComments() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.get('/comments/post/${widget.postId}');
      setState(() {
        // Handle response wrapped in 'data' or direct
        _comments = response.containsKey('data') ? (response['data'] ?? []) : (response is List ? response : []);
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في تحميل التعليقات: $e'),
            backgroundColor: AppThemeDark.dangerRed,
          ),
        );
      }
    }
  }

  Future<void> _addComment() async {
    if (_commentController.text.trim().isEmpty) return;

    final authService = Provider.of<AuthService>(context, listen: false);
    if (!authService.canInteract()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('يرجى تسجيل الدخول لإضافة تعليق'),
            backgroundColor: AppThemeDark.dangerRed,
          ),
        );
      }
      return;
    }

    try {
      await ApiService.post('/comments', {
        'postId': widget.postId,
        'content': _commentController.text.trim(),
      });
      _commentController.clear();
      _loadComments();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ: $e'),
            backgroundColor: AppThemeDark.dangerRed,
          ),
        );
      }
    }
  }

  Future<void> _likeComment(String commentId) async {
    final authService = Provider.of<AuthService>(context, listen: false);
    if (!authService.canInteract()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('يرجى تسجيل الدخول للتفاعل مع التعليقات'),
            backgroundColor: AppThemeDark.dangerRed,
          ),
        );
      }
      return;
    }

    try {
      await ApiService.post('/comments/$commentId/like', {});
      _loadComments();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ: $e'),
            backgroundColor: AppThemeDark.dangerRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);

    return Scaffold(
      backgroundColor: AppThemeDark.backgroundMain,
      appBar: AppBar(
        backgroundColor: AppThemeDark.surfaceCard,
        foregroundColor: AppThemeDark.textPrimary,
        title: const Text('التعليقات'),
        elevation: 0,
      ),
      body: Column(
        children: [
          // منشور
          Container(
            padding: const EdgeInsets.all(15),
            color: AppThemeDark.surfaceCard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'المنشور:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppThemeDark.textPrimary,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  widget.postContent,
                  style: const TextStyle(color: AppThemeDark.textSecondary),
                ),
              ],
            ),
          ),
          // قائمة التعليقات
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _comments.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.comment_outlined,
                              size: 64,
                              color: AppThemeDark.textSecondary.withOpacity(0.4),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'لا توجد تعليقات بعد',
                              style: TextStyle(
                                color: AppThemeDark.textSecondary,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadComments,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(10),
                          itemCount: _comments.length,
                          itemBuilder: (context, index) {
                            final comment = _comments[index];
                            final commentMap = IdHelper.safeMap(comment);
                            final author = IdHelper.safeMap(commentMap['author']);
                            final likes = IdHelper.safeList(commentMap['likes']);
                            final commentId = IdHelper.safeIdToString(commentMap['_id']) ?? 
                                             IdHelper.safeIdToString(commentMap['id']) ?? 
                                             '';

                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              color: AppThemeDark.surfaceCard,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: const BorderSide(color: AppThemeDark.borderColor),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 20,
                                          backgroundColor: AppThemeDark.primaryIndigo.withOpacity(0.2),
                                          child: Text(
                                            (author['username'] ?? 'U')
                                                .toString()
                                                .substring(0, 1)
                                                .toUpperCase(),
                                            style: const TextStyle(
                                              color: AppThemeDark.primaryIndigo,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                author['username']?.toString() ?? 'مستخدم',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 14,
                                                  color: AppThemeDark.textPrimary,
                                                ),
                                              ),
                                              Text(
                                                _formatDate(commentMap['createdAt']?.toString()),
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  color: AppThemeDark.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      commentMap['content']?.toString() ?? '',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        height: 1.4,
                                        color: AppThemeDark.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        InkWell(
                                          onTap: authService.canInteract() ? () => _likeComment(commentId) : null,
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.favorite_border,
                                                size: 18,
                                                color: AppThemeDark.textSecondary,
                                              ),
                                              const SizedBox(width: 5),
                                              Text(
                                                '${likes.length}',
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  color: AppThemeDark.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
          // إضافة تعليق (مخفي للضيوف)
          if (authService.canInteract())
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppThemeDark.surfaceCard,
                border: Border(
                  top: BorderSide(color: AppThemeDark.borderColor),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      style: const TextStyle(color: AppThemeDark.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'اكتب تعليق...',
                        hintStyle: const TextStyle(color: AppThemeDark.textSecondary),
                        filled: true,
                        fillColor: AppThemeDark.backgroundMain,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(color: AppThemeDark.borderColor),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(color: AppThemeDark.borderColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(color: AppThemeDark.primaryIndigo, width: 2),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: _addComment,
                    color: AppThemeDark.primaryIndigo,
                  ),
                ],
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
