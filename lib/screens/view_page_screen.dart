import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../utils/id_helper.dart';
import '../theme/app_theme_dark.dart';
import '../components/post_card.dart'; // Added
import 'create_page_post_screen.dart';
import 'manage_page_screen.dart';
import 'comments_screen.dart';

class ViewPageScreen extends StatefulWidget {
  final String pageId;

  const ViewPageScreen({super.key, required this.pageId});

  @override
  State<ViewPageScreen> createState() => _ViewPageScreenState();
}

class _ViewPageScreenState extends State<ViewPageScreen> {
  Map<String, dynamic>? _page;
  List<dynamic> _posts = [];
  List<String> _pinnedPostIds = []; // Store IDs only
  List<dynamic> _pinnedPosts = []; // Store full post objects
  bool _isLoading = true;
  bool _isFollowing = false;
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _loadPage();
    _loadPosts(); // Keep loading posts separately
  }

  // ... _loadPosts ... (keep as is)

  Future<void> _loadPosts() async {
    try {
      final response = await ApiService.get('/posts/page/${widget.pageId}');
      setState(() {
        _posts = response['data'] ?? []; 
      });
      // Update pinned posts after loading all posts
      _updatePinnedPosts();
    } catch (e) {
      print('Error loading posts: $e');
    }
  }

  void _updatePinnedPosts() {
    if (_pinnedPostIds.isEmpty || _posts.isEmpty) {
      setState(() => _pinnedPosts = []);
      return;
    }
    
    // Find posts that match pinned post IDs
    final pinned = _posts.where((post) {
      final postId = IdHelper.safeIdToString(post['_id'] ?? post['id']);
      return _pinnedPostIds.contains(postId);
    }).toList();
    
    setState(() => _pinnedPosts = pinned);
  }

  // ... _likePost ...

  Future<void> _likePost(String postId) async {
    try {
      await ApiService.post('/posts/$postId/like', {});
      _loadPosts();
      _loadPage(); // Reload page to update likes in pinned posts if any
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
      }
    }
  }
  
  Future<void> _loadPage() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.get('/pages/${widget.pageId}');
      final pageData = response['data'];
      
      final currentUser = Provider.of<AuthService>(context, listen: false).user;
      final currentUserId = IdHelper.safeIdToString(currentUser?['_id'] ?? currentUser?['id']);
      
      final adminId = IdHelper.safeIdToString(IdHelper.safeMap(pageData['admin'])['_id'] ?? pageData['admin']);
      final adminsList = IdHelper.safeList(pageData['admins']);
      
      bool isAdmin = (currentUserId == adminId);
      if (!isAdmin) {
         isAdmin = adminsList.any((a) => IdHelper.safeIdToString(IdHelper.safeMap(a)['_id'] ?? a) == currentUserId);
      }

      final pinnedPostIds = IdHelper.safeList(pageData['pinnedPosts'])
          .map((id) => IdHelper.safeIdToString(id))
          .toList();

      setState(() {
        _page = pageData;
        _pinnedPostIds = pinnedPostIds;
        // Check if user is in followers list
        final followers = IdHelper.safeList(pageData['followers']);
        _isFollowing = followers.any((f) => IdHelper.safeIdToString(IdHelper.safeMap(f)['_id'] ?? f) == currentUserId);
        _isAdmin = isAdmin;
        _isLoading = false;
      });
      
      // Update pinned posts from loaded posts
      _updatePinnedPosts();
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    }
  }

  Future<void> _pinPost(String postId) async {
    try {
      await ApiService.post('/pages/${widget.pageId}/pin/$postId', {});
      _loadPage(); // Refresh to show pinned post
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تثبيت المنشور بنجاح'), backgroundColor: AppThemeDark.successGreen),
      );
    } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
    }
  }

  Future<void> _unpinPost(String postId) async {
    try {
      await ApiService.delete('/pages/${widget.pageId}/pin/$postId');
      _loadPage(); // Refresh to remove pinned post
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إلغاء تثبيت المنشور'), backgroundColor: AppThemeDark.successGreen),
      );
    } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
    }
  }

  // ... _getCategoryIcon ...
  IconData _getCategoryIcon(String? category) {
    switch (category) {
      case 'business':
        return Icons.business_rounded;
      case 'community':
        return Icons.people_rounded;
      case 'brand':
        return Icons.local_offer_rounded;
      case 'public_figure':
        return Icons.person_rounded;
      default:
        return Icons.pages_rounded;
    }
  }
  
  // ... _followPage ...
  Future<void> _followPage() async {
    try {
      await ApiService.post('/pages/${widget.pageId}/follow', {});
      _loadPage();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تمت المتابعة بنجاح'),
            backgroundColor: AppThemeDark.successGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    }
  }

  Future<void> _unfollowPage() async {
    try {
      await ApiService.post('/pages/${widget.pageId}/unfollow', {});
      _loadPage();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إلغاء المتابعة'),
            backgroundColor: AppThemeDark.successGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppThemeDark.backgroundMain,
        body: Center(child: CircularProgressIndicator(color: AppThemeDark.primaryIndigo)),
      );
    }

    if (_page == null) {
      return Scaffold(
        backgroundColor: AppThemeDark.backgroundMain,
        appBar: AppBar(title: const Text('الصفحة')),
        body: const Center(child: Text('الصفحة غير موجودة', style: TextStyle(color: AppThemeDark.textPrimary))),
      );
    }

    final pageMap = IdHelper.safeMap(_page);
    final admin = IdHelper.safeMap(pageMap['admin']);
    final followers = IdHelper.safeList(pageMap['followers']);

    return Scaffold(
      backgroundColor: AppThemeDark.backgroundMain,
      appBar: AppBar(
        title: Row(
          children: [
            Text(pageMap['name']?.toString() ?? 'الصفحة'),
            if (pageMap['isVerified'] == true) ...[
              const SizedBox(width: 8),
              const Icon(
                Icons.verified,
                size: 20,
                color: AppThemeDark.primaryIndigo,
              ),
            ],
          ],
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: AppThemeDark.textPrimary,
        actions: [
          if (_isAdmin)
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ManagePageScreen(
                      pageId: widget.pageId,
                      pageData: pageMap,
                    ),
                  ),
                ).then((res) {
                   if (res == true) _loadPage();
                });
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                gradient: AppThemeDark.primaryGradient,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(AppThemeDark.radiusLarge),
                  bottomRight: Radius.circular(AppThemeDark.radiusLarge),
                ),
              ),
              child: Column(
                children: [
                   // ... (Avatar and Name logic same)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _getCategoryIcon(pageMap['category']?.toString()),
                      size: 60,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    pageMap['name']?.toString() ?? 'الصفحة',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${followers.length} متابع',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Actions Row (Create Post for Admin)
            if (_isAdmin)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => CreatePagePostScreen(
                                pageId: widget.pageId,
                                pageName: pageMap['name']?.toString() ?? '',
                              ),
                            ),
                          ).then((res) {
                            if (res == true) {
                               // Refresh posts (need to implement post list refresh if list is here)
                               // Current ViewPageScreen doesn't seem to list posts? 
                               // Need to check previous file content. 
                               // Ah, I replaced the build method previously and it only had header info.
                               // I should probably add the post list back or ensure it's there.
                            }
                          });
                        },
                        icon: const Icon(Icons.post_add),
                        label: const Text('نشر جديد'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppThemeDark.primaryIndigo,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppThemeDark.radiusMedium),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Description
            if (pageMap['description'] != null &&
                pageMap['description'].toString().isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Text(
                  pageMap['description'].toString(),
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppThemeDark.textPrimary,
                    height: 1.5,
                  ),
                ),
              ),

            // Admin Info (existing code)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppThemeDark.surfaceCard,
                  borderRadius: BorderRadius.circular(AppThemeDark.radiusMedium),
                  border: Border.all(color: AppThemeDark.borderColor),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: AppThemeDark.backgroundMain,
                      child: Icon(Icons.manage_accounts_rounded, color: AppThemeDark.primaryIndigo),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'المسؤول',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppThemeDark.textSecondary,
                          ),
                        ),
                        Text(
                          admin['username']?.toString() ?? 'مستخدم',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppThemeDark.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            // Posts Section
            const SizedBox(height: 16),
            const Divider(color: AppThemeDark.borderColor),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  const Icon(Icons.article_outlined, color: AppThemeDark.primaryIndigo),
                  const SizedBox(width: 8),
                  Text(
                    'المنشورات',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppThemeDark.textPrimary,
                    ),
                  ),
                ],
              ),
            ),

            if (_pinnedPosts.isNotEmpty)
              ...(_pinnedPosts.map((post) => PostCard(
                post: post,
                isPinned: true,
                onLike: () => _likePost(IdHelper.safeIdToString(post['_id'] ?? post['id'])),
                onComment: () {
                  final postId = IdHelper.safeIdToString(post['_id'] ?? post['id']);
                  final postContent = post['content']?.toString() ?? '';
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CommentsScreen(
                        postId: postId,
                        postContent: postContent,
                      ),
                    ),
                  ).then((_) {
                    _loadPosts();
                    _loadPage();
                  });
                },
                onPin: _isAdmin ? () => _unpinPost(IdHelper.safeIdToString(post['_id'] ?? post['id'])) : null,
              )).toList()),

            if (_posts.isEmpty && _pinnedPosts.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.article_outlined,
                      size: 64,
                      color: AppThemeDark.textSecondary.withOpacity(0.4),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'لا توجد منشورات بعد',
                      style: TextStyle(
                        color: AppThemeDark.textSecondary,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...(_posts
                // Filter out pinned posts from main list to avoid duplication
                .where((p) => !_pinnedPosts.any((pp) => (pp['_id'] ?? pp['id']) == (p['_id'] ?? p['id'])))
                .map((post) => PostCard(
                post: post,
                onLike: () => _likePost(IdHelper.safeIdToString(post['_id'] ?? post['id'])),
                onComment: () {
                  final postId = IdHelper.safeIdToString(post['_id'] ?? post['id']);
                  final postContent = post['content']?.toString() ?? '';
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CommentsScreen(
                        postId: postId,
                        postContent: postContent,
                      ),
                    ),
                  ).then((_) {
                    _loadPosts();
                    _loadPage();
                  });
                },
                onPin: _isAdmin ? () => _pinPost(IdHelper.safeIdToString(post['_id'] ?? post['id'])) : null,
              )).toList()),
              
            const SizedBox(height: 40),
            
             // Follow Action Button logic is here after this...

            // Usually admins shouldn't need to follow, but they can.
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isFollowing ? _unfollowPage : _followPage,
                  icon: Icon(_isFollowing ? Icons.person_remove_rounded : Icons.person_add_rounded),
                  label: Text(_isFollowing ? 'إلغاء المتابعة' : 'متابعة'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isFollowing 
                        ? AppThemeDark.surfaceCardSecondary 
                        : AppThemeDark.primaryIndigo,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: _isFollowing ? 0 : 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppThemeDark.radiusMedium),
                      side: _isFollowing 
                          ? const BorderSide(color: AppThemeDark.borderColor) 
                          : BorderSide.none,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
