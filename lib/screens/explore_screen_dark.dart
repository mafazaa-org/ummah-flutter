import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../constants/figma_style.dart';
import '../widgets/story_circle.dart';
import '../widgets/post_card_dark.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../utils/id_helper.dart';
import 'create_post_screen.dart';
import 'create_story_screen.dart';
import 'comments_screen.dart';
import 'view_story_screen.dart';
import 'profile_screen.dart';
import 'profile_edit_screen.dart';
import 'friend_requests_screen.dart';
import 'groups_screen.dart';
import 'pages_screen.dart';
import 'login_screen_dark.dart';

/// Explore/Feed Screen - Dark Edition (Connected to Real API)
class ExploreScreenDark extends StatefulWidget {
  const ExploreScreenDark({Key? key}) : super(key: key);

  @override
  State<ExploreScreenDark> createState() => _ExploreScreenDarkState();
}

class _ExploreScreenDarkState extends State<ExploreScreenDark> {
  List<dynamic> _posts = [];
  List<dynamic> _stories = [];
  bool _isLoading = true;
  Map<String, dynamic>? _user;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _checkAuthAndLoad();
      }
    });
  }

  Future<void> _checkAuthAndLoad() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    if (!authService.isGuestOrAuthenticated) {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreenDark()),
        );
      }
      return;
    }

    if (authService.isAuthenticated) {
      _loadUser();
    }
    _loadPosts();
    _loadStories();
  }

  Future<void> _loadUser() async {
    if (!mounted) return;
    final authService = Provider.of<AuthService>(context, listen: false);
    if (mounted) {
      setState(() => _user = authService.user);
    }
  }

  Future<void> _loadPosts() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.get('/posts?limit=20');
      setState(() {
        _posts = response['data'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في تحميل المنشورات: $e')),
        );
      }
    }
  }

  Future<void> _loadStories() async {
    try {
      final response = await ApiService.get('/stories?limit=10');
      setState(() {
        _stories = response['data'] ?? [];
      });
    } catch (e) {
      // Ignore errors for stories
    }
  }

  Future<void> _likePost(String postId) async {
    final authService = Provider.of<AuthService>(context, listen: false);
    if (!authService.canInteract()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('يرجى تسجيل الدخول للتفاعل مع المنشورات')),
        );
      }
      return;
    }

    try {
      await ApiService.post('/posts/$postId/like', {});
      _loadPosts();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    }
  }

  Future<void> _repost(String postId) async {
    final authService = Provider.of<AuthService>(context, listen: false);
    if (!authService.canInteract()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('يرجى تسجيل الدخول لإعادة النشر')),
        );
      }
      return;
    }

    try {
      await ApiService.post('/posts/$postId/repost', {
        'additionalContent': '',
      });
      _loadPosts();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إعادة النشر بنجاح'),
            backgroundColor: Colors.green,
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
    final authService = Provider.of<AuthService>(context);

    // Redirect to login if not guest or authenticated
    if (!authService.isGuestOrAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const LoginScreenDark()),
          );
        }
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      drawer: _buildDrawer(context),
      body: Container(
        decoration: const BoxDecoration(gradient: FigmaStyle.backgroundGradient),
        child: SafeArea(
          child: RefreshIndicator(
            color: FigmaStyle.primary,
            onRefresh: () async {
              await _loadPosts();
              await _loadStories();
            },
            child: CustomScrollView(
              slivers: [
                // Top Bar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
                    child: Row(
                      children: [
                        Builder(
                          builder: (context) => IconButton(
                            icon: const Icon(
                              Icons.menu,
                              color: FigmaStyle.textPrimary,
                              size: 28,
                            ),
                            onPressed: () {
                              // Open drawer for settings and profile
                              Scaffold.of(context).openDrawer();
                            },
                            tooltip: 'القائمة',
                          ),
                        ),
                        const Expanded(
                          child: Text(
                            "الرئيسية",
                            style: TextStyle(
                              color: FigmaStyle.textPrimary,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              fontFamily: FigmaStyle.fontFamily,
                              fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.notifications_active_outlined,
                            color: FigmaStyle.textPrimary,
                            size: 26,
                          ),
                          onPressed: () {
                            // Navigate to Notifications (Friend Requests Screen)
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const FriendRequestsScreen(),
                              ),
                            );
                          },
                          tooltip: 'الإشعارات',
                        ),
                      ],
                    ),
                  ),
                ),

                // Stories Section - Always show (even if empty)
                SliverToBoxAdapter(
                  child: Container(
                    height: 110,
                    margin: const EdgeInsets.only(bottom: 18),
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: _stories.length + 1, // +1 for "Add Story"
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return StoryCircle(
                            imageUrl: _user?['avatar'] ?? '',
                            name: 'أضف قصة',
                            isAdd: true,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const CreateStoryScreen(),
                                ),
                              ).then((_) => _loadStories());
                            },
                          );
                        }

                        final story = _stories[index - 1];
                        final author = story['author'] ?? {};
                        return StoryCircle(
                          imageUrl: author['avatar'] ?? '',
                          name: author['username'] ?? 'مستخدم',
                          isViewed: false,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ViewStoryScreen(
                                  story: story,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),

                // Loading Indicator
                if (_isLoading)
                  const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  ),

                // Posts Feed
                if (!_isLoading && _posts.isEmpty)
                  const SliverFillRemaining(
                    child: Center(
                      child: Text(
                        'لا توجد منشورات بعد',
                        style: TextStyle(
                          color: FigmaStyle.textSecondary,
                          fontFamily: FigmaStyle.fontFamily,
                          fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                        ),
                      ),
                    ),
                  ),

                if (!_isLoading && _posts.isNotEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                        final post = _posts[index];
                        final author = post['author'] ?? {};
                        final postId = IdHelper.safeIdToString(post['_id']);
                        final likes = List<dynamic>.from(post['likes'] ?? []);
                        final comments = List<dynamic>.from(post['comments'] ?? []);
                        final userId = IdHelper.safeIdToString(_user?['_id']);
                        
                        // Check if post is liked with safe type checking
                        bool isLiked = false;
                        try {
                          isLiked = likes.any((dynamic like) {
                            try {
                              if (like == null) return false;
                              if (like is String) {
                                return like == userId;
                              } else if (like is Map) {
                                return IdHelper.safeIdToString(like['_id']) == userId;
                              }
                              return false;
                            } catch (e) {
                              return false;
                            }
                          });
                        } catch (e) {
                          isLiked = false;
                        }
                        
                        // Get media URL if exists
                        String? mediaUrl;
                        if (post['media'] != null && (post['media'] as List).isNotEmpty) {
                          final firstMedia = (post['media'] as List)[0];
                          mediaUrl = firstMedia['url'] ?? firstMedia;
                        } else if (post['mediaUrl'] != null && post['mediaUrl'].toString().isNotEmpty) {
                          mediaUrl = post['mediaUrl'].toString();
                        }

                        // Get group name if post is from a group
                        String? groupName;
                        if (post['group'] != null) {
                          if (post['group'] is Map) {
                            groupName = post['group']['name']?.toString();
                          } else if (post['groupName'] != null) {
                            groupName = post['groupName'].toString();
                          }
                        }

                          return PostCardDark(
                            userAvatar: author['avatar'] ?? '',
                            userName: author['firstName'] != null && author['lastName'] != null
                                ? '${author['firstName']} ${author['lastName']}'
                                : author['username'] ?? 'مستخدم',
                            userHandle: '@${author['username'] ?? 'user'}',
                            postText: post['content'] ?? '',
                            postImage: mediaUrl,
                            likes: likes.length,
                            comments: comments.length,
                            isLiked: isLiked,
                            isBookmarked: false,
                            isRepost: post['isRepost'] ?? false,
                            originalPost: post['originalPost'],
                            postId: postId,
                            groupName: groupName,
                            onLike: () => _likePost(postId),
                            onComment: () {
                              final authService = Provider.of<AuthService>(context, listen: false);
                              if (!authService.canInteract()) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('يرجى تسجيل الدخول لعرض التعليقات')),
                                );
                                return;
                              }
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => CommentsScreen(
                                    postId: postId,
                                    postContent: post['content'] ?? '',
                                  ),
                                ),
                              );
                            },
                            // TODO: Bookmark functionality not implemented yet
                            // Need to add API endpoint for bookmarking posts
                            onBookmark: () {},
                            onRepost: () => _repost(postId),
                            onProfileTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ProfileScreen(
                                    userId: IdHelper.safeIdToString(author['_id']),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                        childCount: _posts.length,
                      ),
                    ),
                  ),

                // Bottom padding
                const SliverToBoxAdapter(
                  child: SizedBox(height: 80),
                ),
              ],
            ),
          ),
        ),
      ),
      
      // Floating Action Button
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: authService.isAuthenticated
              ? LinearGradient(
                  colors: <Color>[
                    FigmaStyle.primary,
                    FigmaStyle.primary.withOpacity(0.75),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: authService.isAuthenticated ? null : Colors.grey.withOpacity(0.5),
          shape: BoxShape.circle,
          boxShadow: FigmaStyle.cardShadow,
        ),
        child: FloatingActionButton(
          heroTag: 'explore_fab', // Avoid duplicate hero tags
          onPressed: authService.isAuthenticated
              ? () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const CreatePostScreen()),
                  ).then((_) => _loadPosts());
                }
              : () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('يرجى تسجيل الدخول لإنشاء منشور جديد'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: authService.isAuthenticated
              ? const Icon(Icons.add, size: 32, color: Colors.white)
              : const Icon(Icons.add, size: 32, color: Colors.white70),
        ),
      ),
    );
  }

  /// Build Drawer for Settings and Profile
  Widget _buildDrawer(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final user = authService.user;
    final userId = IdHelper.safeIdToString(user?['_id']);
    final username = user?['username'] ?? 'مستخدم';
    final email = user?['email'] ?? '';
    final avatar = user?['avatar'] ?? '';

    return Drawer(
      backgroundColor: AppColors.surfaceCard,
      child: SafeArea(
        child: Column(
          children: [
            // User Profile Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: AppColors.surfaceCardSecondary,
                    backgroundImage: (avatar.isNotEmpty && avatar.startsWith('http'))
                        ? NetworkImage(avatar)
                        : null,
                    child: !(avatar.isNotEmpty && avatar.startsWith('http'))
                        ? Text(
                            username.substring(0, 1).toUpperCase(),
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    username,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    email,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            // Menu Items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(8),
                children: [
                  ListTile(
                    leading: const Icon(Icons.person, color: AppColors.textPrimary),
                    title: const Text('الملف الشخصي', style: TextStyle(color: AppColors.textPrimary)),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ProfileScreen(userId: userId),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.edit, color: AppColors.textPrimary),
                    title: const Text('تعديل الملف الشخصي', style: TextStyle(color: AppColors.textPrimary)),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ProfileEditScreen(),
                        ),
                      );
                    },
                  ),
                  const Divider(color: AppColors.borderColor),
                  ListTile(
                    leading: const Icon(Icons.people, color: AppColors.textPrimary),
                    title: const Text('طلبات الصداقة', style: TextStyle(color: AppColors.textPrimary)),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const FriendRequestsScreen(),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.groups, color: AppColors.textPrimary),
                    title: const Text('التكتلات', style: TextStyle(color: AppColors.textPrimary)),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const GroupsScreen(),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.pages, color: AppColors.textPrimary),
                    title: const Text('الصفحات', style: TextStyle(color: AppColors.textPrimary)),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const PagesScreen(),
                        ),
                      );
                    },
                  ),
                  const Divider(color: AppColors.borderColor),
                  ListTile(
                    leading: const Icon(Icons.settings, color: AppColors.textPrimary),
                    title: const Text('الإعدادات', style: TextStyle(color: AppColors.textPrimary)),
                    onTap: () {
                      Navigator.pop(context);
                      // TODO: Navigate to Settings Screen
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('سيتم إضافة شاشة الإعدادات قريباً'),
                          backgroundColor: AppColors.primaryIndigo,
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.help, color: AppColors.textPrimary),
                    title: const Text('المساعدة', style: TextStyle(color: AppColors.textPrimary)),
                    onTap: () {
                      Navigator.pop(context);
                      // TODO: Navigate to Help Screen
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('سيتم إضافة شاشة المساعدة قريباً'),
                          backgroundColor: AppColors.primaryIndigo,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Logout Button
            Container(
              padding: const EdgeInsets.all(16),
              child: ListTile(
                leading: const Icon(Icons.logout, color: AppColors.dangerRed),
                title: const Text('تسجيل الخروج', style: TextStyle(color: AppColors.dangerRed)),
                onTap: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      backgroundColor: AppColors.surfaceCard,
                      title: const Text('تسجيل الخروج', style: TextStyle(color: AppColors.textPrimary)),
                      content: const Text('هل أنت متأكد من تسجيل الخروج؟', style: TextStyle(color: AppColors.textSecondary)),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('إلغاء'),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context, true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.dangerRed,
                          ),
                          child: const Text('تسجيل الخروج'),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true && mounted) {
                    await authService.logout();
                    if (mounted) {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const LoginScreenDark()),
                        (route) => false,
                      );
                    }
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
