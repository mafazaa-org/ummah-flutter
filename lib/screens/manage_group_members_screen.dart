import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../utils/id_helper.dart';
import '../components/members_tab.dart';
import '../components/admins_tab.dart';
import '../components/settings_tab.dart';
import 'join_requests_screen.dart';

class ManageGroupMembersScreen extends StatefulWidget {
  final String groupId;
  final Map<String, dynamic> group;

  const ManageGroupMembersScreen({
    super.key,
    required this.groupId,
    required this.group,
  });

  @override
  State<ManageGroupMembersScreen> createState() => _ManageGroupMembersScreenState();
}

class _ManageGroupMembersScreenState extends State<ManageGroupMembersScreen> {
  List<dynamic> _members = [];
  List<dynamic> _admins = [];
  List<dynamic> _searchResults = [];
  bool _isLoading = true;
  bool _isSearching = false;
  bool _allowMembersToPost = false;
  bool _showMemberNames = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadGroupData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _getCurrentUserId() {
    final user = Provider.of<AuthService>(context, listen: false).user;
    return IdHelper.safeIdToString(user?['_id'] ?? user?['id'] ?? user?['userId']);
  }

  bool _isCurrentUserAdmin() {
    final currentUserId = _getCurrentUserId();
    return _admins.any((admin) {
      // قد يأتي الأدمن كـ String أو Map (_id أو id)
      final adminId = IdHelper.safeIdToString(admin);
      return adminId == currentUserId;
    });
  }

  String _getMainAdminId() {
    final admin = IdHelper.safeMap(widget.group['admin']);
    return IdHelper.safeIdToString(admin['_id'] ?? admin['id'] ?? admin['userId']);
  }

  Future<void> _updateGroupSettings(bool allowMembersToPost) async {
    try {
      await ApiService.patch('/groups/${widget.groupId}/settings', {
        'allowMembersToPost': allowMembersToPost,
      });

      setState(() {
        _allowMembersToPost = allowMembersToPost;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(allowMembersToPost
                ? 'تم السماح للأعضاء بالنشر'
                : 'تم حظر النشر على الأعضاء'),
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

  Future<void> _updateNameVisibility(bool showMemberNames) async {
    try {
      await ApiService.patch('/groups/${widget.groupId}/settings', {
        'showMemberNames': showMemberNames,
      });

      setState(() {
        _showMemberNames = showMemberNames;
      });
      // أعد تحميل البيانات لضمان جلب أسماء الأعضاء بعد التبديل
      await _loadGroupData();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(showMemberNames
                ? 'تم إظهار أسماء الأعضاء'
                : 'تم إخفاء أسماء الأعضاء لغير الأعضاء/الأدمنز'),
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

  Future<void> _loadGroupData() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.get('/groups/${widget.groupId}');
      final groupData = response['data'];

      setState(() {
        _members = IdHelper.safeList(groupData['members']);
        _admins = IdHelper.safeList(groupData['admins']);
        _allowMembersToPost = groupData['allowMembersToPost'] ?? false;
        _showMemberNames = groupData['showMemberNames'] ?? true;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في تحميل البيانات: $e')),
        );
      }
    }
  }

  Future<void> _searchUsers(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);

    try {
      final response = await ApiService.get('/users/search?q=${Uri.encodeComponent(query)}');
      final users = response['data'] ?? [];

      // Filter out users who are already members
      final memberIds = _members.map((m) => IdHelper.safeIdToString(m)).toSet();
      final filteredUsers = users.where((user) {
        final userId = IdHelper.safeIdToString(IdHelper.safeMap(user)['_id']);
        return !memberIds.contains(userId);
      }).toList();

      setState(() {
        _searchResults = filteredUsers;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في البحث: $e')),
        );
      }
    }
  }

  Future<void> _addMember(String userId) async {
    try {
      await ApiService.post('/groups/${widget.groupId}/add-member', {'userId': userId});
      _loadGroupData();
      _searchController.clear();
      setState(() => _searchResults = []);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إضافة العضو بنجاح'),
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

  Future<void> _removeMember(String userId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إزالة العضو'),
        content: const Text('هل أنت متأكد من إزالة هذا العضو من التكتل؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('إزالة', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await ApiService.post('/groups/${widget.groupId}/remove-member', {'userId': userId});
      _loadGroupData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إزالة العضو بنجاح'),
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

  Future<void> _promoteAdmin(String userId) async {
    try {
      await ApiService.post('/groups/${widget.groupId}/promote-admin', {'userId': userId});
      _loadGroupData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم ترقية العضو إلى أدمن بنجاح'),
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

  Future<void> _demoteAdmin(String userId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إزالة صلاحيات الأدمن'),
        content: const Text('هل أنت متأكد من إزالة صلاحيات الأدمن من هذا المستخدم؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('إزالة', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await ApiService.post('/groups/${widget.groupId}/demote-admin', {'userId': userId});
      _loadGroupData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إزالة صلاحيات الأدمن بنجاح'),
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة الأعضاء والأدمنز'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Search bar for adding new members
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'ابحث عن مستخدم لإضافته...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                    ),
                    onChanged: (value) {
                      if (value.length >= 2) {
                        _searchUsers(value);
                      } else {
                        setState(() => _searchResults = []);
                      }
                    },
                  ),
                ),

                // Search results area (always visible)
                Container(
                  height: 130,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _searchResults.isEmpty
                            ? (_searchController.text.isEmpty
                                ? 'اكتب للبحث عن مستخدمين لإضافتهم...'
                                : 'لا توجد نتائج للبحث: "${_searchController.text}"')
                            : 'نتائج البحث (${_searchResults.length}):',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: _searchResults.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      _searchController.text.isEmpty
                                          ? Icons.search
                                          : Icons.search_off,
                                      size: 48,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      _searchController.text.isEmpty
                                          ? 'اكتب اسم المستخدم للبحث'
                                          : 'لم يتم العثور على نتائج',
                                      style: const TextStyle(color: Colors.grey),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: _searchResults.length,
                                itemBuilder: (context, index) {
                                  final user = _searchResults[index];
                                  final userMap = IdHelper.safeMap(user);
                                  final userId = IdHelper.safeIdToString(userMap['_id']);
                                  final username = userMap['username']?.toString() ?? 'مستخدم';
                                  final firstName = userMap['firstName']?.toString() ?? '';
                                  final lastName = userMap['lastName']?.toString() ?? '';
                                  final avatar = userMap['avatar']?.toString() ?? '';

                                  // Use real name if available
                                  final displayName = (firstName.isNotEmpty && lastName.isNotEmpty)
                                      ? '$firstName $lastName'.trim()
                                      : (firstName.isNotEmpty)
                                          ? firstName
                                          : (lastName.isNotEmpty)
                                              ? lastName
                                              : username;


                                  return Container(
                                    width: 90,
                                    height: 110,
                                    margin: const EdgeInsets.only(right: 8),
                                    child: Card(
                                      elevation: 2,
                                      child: InkWell(
                                        onTap: () => _addMember(userId),
                                        borderRadius: BorderRadius.circular(8),
                                        child: Padding(
                                          padding: const EdgeInsets.all(6),
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              CircleAvatar(
                                                radius: 18,
                                                backgroundImage: avatar.isNotEmpty && avatar.startsWith('http')
                                                    ? NetworkImage(avatar)
                                                    : null,
                                                child: avatar.isEmpty || !avatar.startsWith('http')
                                                    ? const Icon(Icons.person, size: 16)
                                                    : null,
                                              ),
                                              const SizedBox(height: 4),
                                              Flexible(
                                                child: Text(
                                                  displayName,
                                                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
                                                  textAlign: TextAlign.center,
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Container(
                                                width: 24,
                                                height: 24,
                                                decoration: const BoxDecoration(
                                                  color: Colors.green,
                                                  shape: BoxShape.circle,
                                                ),
                                                child: const Icon(
                                                  Icons.add,
                                                  color: Colors.white,
                                                  size: 16,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),

                // Members list
                Expanded(
                  child: DefaultTabController(
                    length: 3,
                    child: Column(
                      children: [
                        const TabBar(
                          tabs: [
                            Tab(text: 'الأعضاء'),
                            Tab(text: 'الأدمنز'),
                            Tab(text: 'الإعدادات'),
                          ],
                        ),
                        Expanded(
                          child: TabBarView(
                            children: [
                              // Members Tab
                              MembersTab(
                                members: _members,
                                mainAdminId: _getMainAdminId(),
                                isCurrentUserAdmin: _isCurrentUserAdmin(),
                                currentUserId: _getCurrentUserId(),
                                canSeeNames: true, // شاشة الإدارة للأدمن فقط
                                onRemoveMember: _removeMember,
                                onPromoteToAdmin: _promoteAdmin,
                              ),

                              // Admins Tab
                              AdminsTab(
                                admins: _admins,
                                mainAdminId: _getMainAdminId(),
                                isCurrentUserMainAdmin: _getMainAdminId() == _getCurrentUserId(),
                                currentUserId: _getCurrentUserId(),
                                canSeeNames: true, // شاشة الإدارة للأدمن فقط
                                onDemoteFromAdmin: _demoteAdmin,
                              ),

                              // Settings Tab
                              SettingsTab(
                                allowMembersToPost: _allowMembersToPost,
                                onToggleAllowMembersToPost: _updateGroupSettings,
                                showMemberNames: _showMemberNames,
                                onToggleShowMemberNames: _updateNameVisibility,
                                onManageJoinRequests: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => JoinRequestsScreen(
                                        groupId: widget.groupId,
                                        group: widget.group,
                                      ),
                                    ),
                                  ).then((result) {
                                    if (result == true) {
                                      _loadGroupData();
                                    }
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
