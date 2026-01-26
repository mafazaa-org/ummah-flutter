import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../utils/id_helper.dart';
import '../theme/app_theme_dark.dart';
import 'create_group_screen.dart';
import 'view_group_screen.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  List<dynamic> _groups = [];
  bool _isLoading = true;
  int _selectedTab = 0; // 0: All, 1: My Groups

  @override
  void initState() {
    super.initState();
    _loadGroups();
  }

  Future<void> _loadGroups() async {
    setState(() => _isLoading = true);
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      // Guests can only see public groups, not their own groups
      final endpoint = (_selectedTab == 1 && !authService.isAuthenticated)
          ? '/groups?limit=50' // Fallback to all groups for guests
          : (_selectedTab == 0 ? '/groups?limit=50' : '/groups/my-groups');
      final response = await ApiService.get(endpoint);
      setState(() {
        _groups = response['data'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      // Don't show error for guests, just show empty list
      final authService = Provider.of<AuthService>(context, listen: false);
      if (mounted && authService.isAuthenticated) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في تحميل التكتلات: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeDark.backgroundMain,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppThemeDark.textPrimary,
        title: const Text(
          'التكتلات',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            color: AppThemeDark.textPrimary,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppThemeDark.surfaceCard,
              borderRadius: BorderRadius.circular(AppThemeDark.radiusMedium),
              border: Border.all(color: AppThemeDark.borderColor),
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      setState(() => _selectedTab = 0);
                      _loadGroups();
                    },
                    borderRadius: BorderRadius.horizontal(
                      left: const Radius.circular(AppThemeDark.radiusMedium),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _selectedTab == 0
                            ? AppThemeDark.primaryIndigo.withOpacity(0.2)
                            : Colors.transparent,
                        borderRadius: const BorderRadius.horizontal(
                          left: Radius.circular(AppThemeDark.radiusMedium),
                          right: Radius.circular(AppThemeDark.radiusMedium),
                        ),
                      ),
                      child: Text(
                        'كل التكتلات',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _selectedTab == 0
                              ? AppThemeDark.primaryIndigo
                              : AppThemeDark.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      final authService = Provider.of<AuthService>(context, listen: false);
                      if (!authService.isAuthenticated) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('يرجى تسجيل الدخول لعرض تكتلاتك'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                        return;
                      }
                      setState(() => _selectedTab = 1);
                      _loadGroups();
                    },
                    borderRadius: BorderRadius.horizontal(
                      right: const Radius.circular(AppThemeDark.radiusMedium),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _selectedTab == 1
                            ? AppThemeDark.primaryIndigo.withOpacity(0.2)
                            : Colors.transparent,
                          borderRadius: const BorderRadius.horizontal(
                          left: Radius.circular(AppThemeDark.radiusMedium),
                          right: Radius.circular(AppThemeDark.radiusMedium),
                        ),
                      ),
                      child: Text(
                        'تكتلاتي',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _selectedTab == 1
                              ? AppThemeDark.primaryIndigo
                              : AppThemeDark.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadGroups,
        color: AppThemeDark.primaryIndigo,
        backgroundColor: AppThemeDark.surfaceCard,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: AppThemeDark.primaryIndigo))
            : _groups.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.groups_outlined,
                          size: 80,
                          color: AppThemeDark.textSecondary.withOpacity(0.4),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          _selectedTab == 0 ? 'لا توجد تكتلات' : 'لم تنضم لأي تكتل بعد',
                          style: const TextStyle(
                            fontSize: 18,
                            color: AppThemeDark.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _groups.length,
                    itemBuilder: (context, index) {
                      final group = _groups[index];
                      final groupMap = IdHelper.safeMap(group);
                      final groupId = IdHelper.safeIdToString(groupMap['_id']) ??
                          IdHelper.safeIdToString(groupMap['id']) ??
                          '';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: AppThemeDark.surfaceCard,
                          borderRadius: BorderRadius.circular(AppThemeDark.radiusMedium),
                          border: Border.all(color: AppThemeDark.borderColor),
                          boxShadow: AppThemeDark.cardShadow,
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ViewGroupScreen(groupId: groupId),
                                ),
                              ).then((_) => _loadGroups());
                            },
                            borderRadius: BorderRadius.circular(AppThemeDark.radiusMedium),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Container(
                                    width: 64,
                                    height: 64,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(AppThemeDark.radiusMedium),
                                      gradient: AppThemeDark.primaryGradient,
                                    ),
                                    child: const Center(
                                      child: Icon(
                                        Icons.groups_rounded,
                                        color: Colors.white,
                                        size: 32,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          groupMap['name']?.toString() ?? 'تكتل',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                            color: AppThemeDark.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            Icon(
                                              groupMap['privacy'] == 'private'
                                                  ? Icons.lock_outline
                                                  : Icons.public,
                                              size: 14,
                                              color: AppThemeDark.textSecondary,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              '${IdHelper.safeList(groupMap['members']).length} عضو',
                                              style: const TextStyle(
                                                fontSize: 14,
                                                color: AppThemeDark.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (groupMap['description'] != null &&
                                            groupMap['description'].toString().isNotEmpty) ...[
                                          const SizedBox(height: 8),
                                          Text(
                                            groupMap['description'].toString(),
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: AppThemeDark.textSecondary,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    color: AppThemeDark.textSecondary,
                                    size: 16,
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
      floatingActionButton: Provider.of<AuthService>(context).isAuthenticated ? Container(
        decoration: BoxDecoration(
          gradient: AppThemeDark.primaryGradient,
          shape: BoxShape.circle,
          boxShadow: AppThemeDark.floatingButtonShadow,
        ),
        child: FloatingActionButton(
          heroTag: 'groups_fab',
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const CreateGroupScreen(),
              ),
            ).then((_) => _loadGroups());
          },
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
        ),
      ) : null,
    );
  }
}
