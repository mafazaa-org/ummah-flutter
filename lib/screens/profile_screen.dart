import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../utils/id_helper.dart';
import '../constants/figma_style.dart';
import '../components/post_card.dart'; // Added
import '../theme/app_theme_dark.dart';
import 'friend_requests_screen.dart';
import 'profile_edit_screen.dart';
import 'comments_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String? userId;

  const ProfileScreen({super.key, this.userId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _user;
  List<dynamic> _posts = [];
  List<dynamic> _pinnedPosts = []; // Added
  bool _isLoading = true;
  bool _isCurrentUser = false;
  bool _isFollowing = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _toggleFollow() async {
    if (_user == null) return;
    final targetId = IdHelper.safeIdToString(_user!['id']) ?? IdHelper.safeIdToString(_user!['_id']);
    if (targetId.isEmpty) return;

    try {
      if (_isFollowing) {
        await ApiService.post('/users/$targetId/unfollow', {});
      } else {
        await ApiService.post('/users/$targetId/follow', {});
      }
      await _loadProfile();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    }
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final currentUser = authService.user;
      
      // Get userId from widget or current user with robust fallbacks
      final userId = widget.userId ??
          IdHelper.safeIdToString(
            currentUser?['_id'] ?? currentUser?['id'] ?? currentUser?['userId'],
          );
      
      if (userId.isEmpty) {
        setState(() => _isLoading = false);
        return; // Don't throw exception in initState
      }

      _isCurrentUser = userId == IdHelper.safeIdToString(currentUser?['_id']);

      if (_isCurrentUser) {
        setState(() {
          _user = currentUser;
          _isFollowing = false;
        });
      } else {
        final response = await ApiService.get('/users/$userId');
        setState(() {
          _user = response['data'];
          final followers = IdHelper.safeList(_user?['followers']);
          _isFollowing = followers.any((f) => IdHelper.safeIdToString(f) == IdHelper.safeIdToString(currentUser?['_id']));
        });
      }
      
      final pinnedPosts = IdHelper.safeList(_user?['pinnedPosts']);

      final postsResponse = await ApiService.get('/posts/user/$userId?limit=20');
      
      setState(() {
        _posts = postsResponse['data'] ?? [];
        _pinnedPosts = pinnedPosts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      // Show error in UI instead of SnackBar during initState
    }
  }

  Future<void> _pinPost(String postId) async {
    try {
      await ApiService.post('/users/pin/$postId', {});
      // Refresh profile to update pinned posts
      // Note: If reusing _loadProfile, ensure it fetches latest user data even for current user
      // Current implementation for current user uses `authService.user`.
      // We might need to refresh authService user or force fetch.
      // For now, let's just re-fetch user data via API for simplicity even if current user.
      
      final authService = Provider.of<AuthService>(context, listen: false);
      final currentUser = authService.user;
      final userId = IdHelper.safeIdToString(currentUser?['_id'] ?? currentUser?['id']);
       
      final response = await ApiService.get('/users/$userId');
      // Ideally update AuthService too, but for local state:
      setState(() {
        _user = response['data'];
        _pinnedPosts = IdHelper.safeList(_user?['pinnedPosts']);
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تثبيت المنشور بنجاح'), backgroundColor: AppThemeDark.successGreen),
      );
    } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
    }
  }

  Future<void> _unpinPost(String postId) async {
    try {
      await ApiService.delete('/users/pin/$postId');
      
      final authService = Provider.of<AuthService>(context, listen: false);
      final currentUser = authService.user;
      final userId = IdHelper.safeIdToString(currentUser?['_id'] ?? currentUser?['id']);
       
      final response = await ApiService.get('/users/$userId');
      
      setState(() {
        _user = response['data'];
        _pinnedPosts = IdHelper.safeList(_user?['pinnedPosts']);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إلغاء تثبيت المنشور'), backgroundColor: AppThemeDark.successGreen),
      );
    } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
    }
  }

  Future<void> _likePost(String postId) async {
    try {
      await ApiService.post('/posts/$postId/like', {});
      _loadProfile();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
      }
    }
  }

  Future<void> _showAuthCodeDialog() async {
    final TextEditingController customCodeController = TextEditingController();

    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: FigmaStyle.surface,
          title: const Text(
            'تعديل رمز المصادقة',
            style: TextStyle(
              color: FigmaStyle.textPrimary,
              fontFamily: FigmaStyle.fontFamily,
              fontFamilyFallback: FigmaStyle.fontFamilyFallback,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'اختر كيف تريد تحديث رمز المصادقة الخاص بك:',
                  style: TextStyle(
                    color: FigmaStyle.textSecondary,
                    fontSize: 14,
                    fontFamily: FigmaStyle.fontFamily,
                    fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                  ),
                ),
                const SizedBox(height: 20),
                // Generate Random Code Button
                ElevatedButton.icon(
                  onPressed: () async {
                    Navigator.of(context).pop();
                    await _updateAuthCode(generateRandom: 'true');
                  },
                  icon: const Icon(Icons.shuffle),
                  label: const Text('توليد رمز عشوائي'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: FigmaStyle.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 45),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(FigmaStyle.radiusMedium),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'أو',
                  style: TextStyle(
                    color: FigmaStyle.textSecondary,
                    fontFamily: FigmaStyle.fontFamily,
                    fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                  ),
                ),
                const SizedBox(height: 12),
                // Custom Code Input
                TextField(
                  controller: customCodeController,
                  decoration: InputDecoration(
                    labelText: 'رمز مخصص (70 حرف)',
                    hintText: 'أدخل رمز المصادقة المطلوب',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(FigmaStyle.radiusMedium),
                    ),
                    filled: true,
                    fillColor: FigmaStyle.surface,
                  ),
                  maxLength: 70,
                  style: const TextStyle(
                    fontFamily: FigmaStyle.fontFamily,
                    fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () async {
                    final customCode = customCodeController.text.trim();
                    if (customCode.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('يرجى إدخال رمز مخصص')),
                      );
                      return;
                    }
                    if (customCode.length != 70) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('يجب أن يكون الرمز 70 حرف بالضبط')),
                      );
                      return;
                    }
                    Navigator.of(context).pop();
                    await _updateAuthCode(customCode: customCode);
                  },
                  icon: const Icon(Icons.edit),
                  label: const Text('استخدام الرمز المخصص'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: FigmaStyle.surface,
                    foregroundColor: FigmaStyle.textPrimary,
                    minimumSize: const Size(double.infinity, 45),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(FigmaStyle.radiusMedium),
                      side: const BorderSide(color: FigmaStyle.primary),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'إلغاء',
                style: TextStyle(
                  color: FigmaStyle.textSecondary,
                  fontFamily: FigmaStyle.fontFamily,
                  fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _updateAuthCode({String? customCode, String? generateRandom}) async {
    try {
      final requestBody = customCode != null
          ? {'customCode': customCode}
          : {'generateRandom': generateRandom};

      final response = await ApiService.patch('/auth/auth-code', requestBody);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['data']?['message'] ?? response['message'] ?? 'تم تحديث رمز المصادقة بنجاح'),
            backgroundColor: AppThemeDark.successGreen,
          ),
        );
      }

      // Show the new auth code in a dialog
      // Check both response.data and response directly for newAuthCode
      final newAuthCode = response['data']?['newAuthCode'] ?? response['newAuthCode'];
      if (newAuthCode != null) {
        await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: FigmaStyle.surface,
            title: const Text(
              'رمز المصادقة الجديد',
              style: TextStyle(
                color: FigmaStyle.textPrimary,
                fontFamily: FigmaStyle.fontFamily,
                fontFamilyFallback: FigmaStyle.fontFamilyFallback,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'احتفظ بهذا الرمز لتسجيل الدخول:',
                  style: TextStyle(
                    color: FigmaStyle.textSecondary,
                    fontSize: 14,
                    fontFamily: FigmaStyle.fontFamily,
                    fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: FigmaStyle.surface,
                    border: Border.all(color: FigmaStyle.primary.withOpacity(0.3)),
                    borderRadius: BorderRadius.circular(FigmaStyle.radiusMedium),
                  ),
                  child: SelectableText(
                    newAuthCode,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      color: FigmaStyle.textPrimary,
                      fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'يمكنك نسخه والاحتفاظ به في مكان آمن',
                  style: TextStyle(
                    color: FigmaStyle.textSecondary,
                    fontSize: 12,
                    fontFamily: FigmaStyle.fontFamily,
                    fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.check),
                label: const Text('موافق'),
              ),
            ],
          ),
        );
      }

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في تحديث رمز المصادقة: $e'),
            backgroundColor: AppThemeDark.dangerRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('الملف الشخصي'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: FigmaStyle.textPrimary,
        titleTextStyle: const TextStyle(
          color: FigmaStyle.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          fontFamily: FigmaStyle.fontFamily,
          fontFamilyFallback: FigmaStyle.fontFamilyFallback,
        ),
        actions: _isCurrentUser
            ? [
                IconButton(
                  icon: const Icon(Icons.vpn_key),
                  tooltip: 'تعديل رمز المصادقة',
                  onPressed: () => _showAuthCodeDialog(),
                ),
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ProfileEditScreen(),
                      ),
                    );
                    if (result == true) {
                      // Reload profile data if update was successful
                      _loadProfile();
                    }
                  },
                ),
              ]
            : null,
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: FigmaStyle.backgroundGradient),
        child: RefreshIndicator(
          onRefresh: _loadProfile,
          color: FigmaStyle.primary,
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _user == null
                  ? SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: SizedBox(
                        height: MediaQuery.of(context).size.height - 200,
                        child: const Center(
                          child: Text(
                            'المستخدم غير موجود',
                            style: TextStyle(
                              color: FigmaStyle.textPrimary,
                              fontFamily: FigmaStyle.fontFamily,
                              fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                            ),
                          ),
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Column(
                      children: [
                      // Header
                      Container(
                        height: 220,
                        decoration: const BoxDecoration(
                          gradient: FigmaStyle.backgroundGradient,
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              bottom: -30,
                              left: 0,
                              right: 0,
                              child: Center(
                                child: Container(
                                  width: 100,
                                  height: 100,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 4,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.10),
                                        blurRadius: 20,
                                        offset: const Offset(0, 10),
                                        spreadRadius: -6,
                                      ),
                                    ],
                                  ),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        colors: <Color>[
                                          FigmaStyle.primary,
                                          FigmaStyle.primary.withOpacity(0.75),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        (_user!['username'] ?? 'U')
                                            .toString()
                                            .substring(0, 1)
                                            .toUpperCase(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 36,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: FigmaStyle.fontFamily,
                                          fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (_isCurrentUser)
                              Positioned(
                                top: 10,
                                right: 10,
                                child: IconButton(
                                  icon: const Icon(Icons.settings, color: Colors.white),
                                  onPressed: () {
                                    // إعدادات
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                      // User Info
                      Padding(
                        padding: const EdgeInsets.only(top: 50, left: 20, right: 20, bottom: 20),
                        child: Column(
                          children: [
                            Text(
                              _user!['username'] ?? 'مستخدم',
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: FigmaStyle.textPrimary,
                                fontFamily: FigmaStyle.fontFamily,
                                fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                              ),
                            ),
                            if (_user!['firstName'] != null)
                              Text(
                                '${_user!['firstName']} ${_user!['lastName'] ?? ''}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: FigmaStyle.textSecondary,
                                  fontFamily: FigmaStyle.fontFamily,
                                  fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                                ),
                              ),
                            if (_user!['bio'] != null && _user!['bio'].toString().isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Text(
                                  _user!['bio'],
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: FigmaStyle.textSecondary,
                                    height: 1.4,
                                    fontFamily: FigmaStyle.fontFamily,
                                    fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                                  ),
                                ),
                              ),
                            const SizedBox(height: 20),
                            // Stats
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.85),
                                borderRadius: BorderRadius.circular(FigmaStyle.radiusLarge),
                                boxShadow: FigmaStyle.cardShadow,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  _buildStatColumn(
                                    '${_posts.length}',
                                    'منشورات',
                                  ),
                                  Container(
                                    width: 1,
                                    height: 40,
                                    color: FigmaStyle.divider,
                                  ),
                                  _buildStatColumn(
                                    '${IdHelper.safeList(_user!['followers']).length}',
                                    'متابعون',
                                  ),
                                  Container(
                                    width: 1,
                                    height: 40,
                                    color: FigmaStyle.divider,
                                  ),
                                  _buildStatColumn(
                                    '${IdHelper.safeList(_user!['following']).length}',
                                    'متابعون',
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            // Actions
                            if (!_isCurrentUser)
                              Padding(
                                padding: const EdgeInsets.only(top: 16),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: _toggleFollow,
                                        icon: Icon(_isFollowing ? Icons.person_remove : Icons.person_add),
                                        label: Text(_isFollowing ? 'إلغاء المتابعة' : 'متابعة'),
                                        style: ElevatedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(vertical: 14),
                                          backgroundColor: FigmaStyle.primary,
                                          foregroundColor: Colors.white,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(FigmaStyle.radiusLarge),
                                          ),
                                          textStyle: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontFamily: FigmaStyle.fontFamily,
                                            fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    OutlinedButton.icon(
                                      onPressed: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) => FriendRequestsScreen(),
                                          ),
                                        );
                                      },
                                      icon: const Icon(Icons.person_add_outlined),
                                      label: const Text('إضافة صديق'),
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                                        foregroundColor: FigmaStyle.textPrimary,
                                        side: const BorderSide(color: FigmaStyle.divider),
                                        backgroundColor: Colors.white.withOpacity(0.75),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(FigmaStyle.radiusLarge),
                                        ),
                                        textStyle: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontFamily: FigmaStyle.fontFamily,
                                          fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                      const Divider(),
                      // Posts
                      Padding(
                        padding: const EdgeInsets.all(15),
                        child: Row(
                          children: [
                            const Icon(Icons.grid_view, color: AppThemeDark.textPrimary),
                            const SizedBox(width: 10),
                            const Text(
                              'المنشورات',
                              style: TextStyle(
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
                          showFullContent: false,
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
                            ).then((_) => _loadProfile());
                          },
                          onPin: _isCurrentUser ? () => _unpinPost(IdHelper.safeIdToString(post['_id'] ?? post['id'])) : null,
                        )).toList()),

                      if (_posts.isEmpty && _pinnedPosts.isEmpty)
                         Padding(
                              padding: const EdgeInsets.all(40),
                              child: Column(
                                children: [
                                  Icon(Icons.post_add, size: 60, color: Colors.grey[400]),
                                  const SizedBox(height: 10),
                                  const Text(
                                    'لا توجد منشورات',
                                    style: TextStyle(
                                      color: AppThemeDark.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _posts.length,
                              itemBuilder: (context, index) {
                                final post = _posts[index];
                                // Filter out pinned posts to avoid duplication
                                if (_pinnedPosts.any((pp) => (pp['_id'] ?? pp['id']) == (post['_id'] ?? post['id']))) {
                                  return const SizedBox.shrink();
                                }
                                return PostCard(
                                  post: post,
                                  showFullContent: false,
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
                                    ).then((_) => _loadProfile());
                                  },
                                  onPin: _isCurrentUser ? () => _pinPost(IdHelper.safeIdToString(post['_id'] ?? post['id'])) : null,
                                );
                              },
                            ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildStatColumn(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: FigmaStyle.textPrimary,
            fontFamily: FigmaStyle.fontFamily,
            fontFamilyFallback: FigmaStyle.fontFamilyFallback,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: FigmaStyle.textSecondary,
            fontFamily: FigmaStyle.fontFamily,
            fontFamilyFallback: FigmaStyle.fontFamilyFallback,
          ),
        ),
      ],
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
