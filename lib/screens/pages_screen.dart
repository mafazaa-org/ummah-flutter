import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../utils/id_helper.dart';
import '../theme/app_theme_dark.dart';
import 'create_page_screen.dart';
import 'view_page_screen.dart';

class PagesScreen extends StatefulWidget {
  const PagesScreen({super.key});

  @override
  State<PagesScreen> createState() => _PagesScreenState();
}

class _PagesScreenState extends State<PagesScreen> {
  List<dynamic> _pages = [];
  bool _isLoading = true;
  int _selectedTab = 0; // 0: All, 1: My Pages

  @override
  void initState() {
    super.initState();
    _loadPages();
  }

  Future<void> _loadPages() async {
    setState(() => _isLoading = true);
    try {
      final endpoint = _selectedTab == 0 ? '/pages?limit=50' : '/pages/my-pages';
      final response = await ApiService.get(endpoint);
      setState(() {
        _pages = response['data'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في تحميل الصفحات: $e')),
        );
      }
    }
  }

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
          'الصفحات',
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
                      _loadPages();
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
                        'كل الصفحات',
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
                      setState(() => _selectedTab = 1);
                      _loadPages();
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
                        'صفحاتي',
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
        onRefresh: _loadPages,
        color: AppThemeDark.primaryIndigo,
        backgroundColor: AppThemeDark.surfaceCard,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: AppThemeDark.primaryIndigo))
            : _pages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.pages_outlined,
                          size: 80,
                          color: AppThemeDark.textSecondary.withOpacity(0.4),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          _selectedTab == 0 ? 'لا توجد صفحات' : 'لم تنشئ أي صفحة بعد',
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
                    itemCount: _pages.length,
                    itemBuilder: (context, index) {
                      final page = _pages[index];
                      final pageMap = IdHelper.safeMap(page);
                      final pageId = IdHelper.safeIdToString(pageMap['_id']) ??
                          IdHelper.safeIdToString(pageMap['id']) ??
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
                                  builder: (_) => ViewPageScreen(pageId: pageId),
                                ),
                              ).then((_) => _loadPages());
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
                                    child: Center(
                                      child: Icon(
                                        _getCategoryIcon(pageMap['category']?.toString()),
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
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                pageMap['name']?.toString() ?? 'صفحة',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 18,
                                                  color: AppThemeDark.textPrimary,
                                                ),
                                              ),
                                            ),
                                            if (pageMap['isVerified'] == true)
                                              const Icon(
                                                Icons.verified,
                                                color: AppThemeDark.primaryIndigo,
                                                size: 20,
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          '${IdHelper.safeList(pageMap['followers']).length} متابع',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: AppThemeDark.textSecondary,
                                          ),
                                        ),
                                        if (pageMap['description'] != null &&
                                            pageMap['description'].toString().isNotEmpty) ...[
                                          const SizedBox(height: 8),
                                          Text(
                                            pageMap['description'].toString(),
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
          heroTag: 'pages_fab',
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const CreatePageScreen(),
              ),
            ).then((_) => _loadPages());
          },
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
        ),
      ) : null,
    );
  }
}
