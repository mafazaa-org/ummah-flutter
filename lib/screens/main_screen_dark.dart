import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import '../theme/app_theme_dark.dart';
import '../constants/app_colors.dart';
import '../constants/figma_style.dart';
import '../services/auth_service.dart';
import '../services/socket_service.dart';
import '../utils/id_helper.dart';
import 'explore_screen_dark.dart';
import 'profile_screen.dart';
import 'profile_edit_screen.dart';
import 'search_screen.dart';
import 'messages_list_screen.dart';
import 'friend_requests_screen.dart';
import 'groups_screen.dart';
import 'pages_screen.dart';
import 'login_screen_dark.dart';

/// Main Screen with Bottom Navigation - Dark Edition
class MainScreenDark extends StatefulWidget {
  const MainScreenDark({Key? key}) : super(key: key);

  @override
  State<MainScreenDark> createState() => _MainScreenDarkState();
}

class _MainScreenDarkState extends State<MainScreenDark> {
  int _currentIndex = 0;

  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _initializeSocket();
    _updateScreens();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Listen to auth changes and update screens
    final authService = Provider.of<AuthService>(context, listen: true);
    _updateScreens();
    // Reset index if needed when switching between guest and authenticated
    if (authService.isGuest && _currentIndex > 3) {
      _currentIndex = 0;
    } else if (!authService.isGuest && _currentIndex > 6) {
      _currentIndex = 0;
    }
  }

  void _updateScreens() {
    final authService = Provider.of<AuthService>(context, listen: false);
    if (authService.isGuest) {
      _screens = [
        const ExploreScreenDark(), // 0: الرئيسية
        const SearchScreen(), // 1: البحث
        const GroupsScreen(), // 2: التكتلات ✅
        const PagesScreen(), // 3: الصفحات ✅
      ];
    } else {
      _screens = [
        const ExploreScreenDark(), // 0: الرئيسية
        const SearchScreen(), // 1: البحث
        const FriendRequestsScreen(), // 2: طلبات الصداقة (Notifications)
        const MessagesListScreen(), // 3: الرسائل
        const GroupsScreen(), // 4: التكتلات ✅
        const PagesScreen(), // 5: الصفحات ✅
        const ProfileScreen(), // 6: الملف الشخصي
      ];
    }
  }

  void _initializeSocket() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final authService = Provider.of<AuthService>(context, listen: false);
        // لا نحتاج لـ socket connection للضيوف
        if (authService.isAuthenticated) {
          final userId = IdHelper.safeIdToString(authService.user?['_id']);
          if (userId.isNotEmpty) {
            final socketUrl = kIsWeb ? 'http://localhost:3000' : 'http://192.168.1.15:3000';
            SocketService().connect(userId, socketUrl);
          }
        }
      }
    });
  }

  @override
  void dispose() {
    SocketService().disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthService>(
      builder: (context, authService, child) {
        final isGuest = authService.isGuest;
        // Update screens when auth state changes
        _updateScreens();
        
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Container(
            decoration: const BoxDecoration(gradient: FigmaStyle.backgroundGradient),
            child: IndexedStack(
              index: _currentIndex,
              children: _screens,
            ),
          ),
          bottomNavigationBar: Container(
            color: Colors.transparent,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // زر تسجيل الدخول للضيوف
                    if (isGuest) _buildGuestLoginBar(context),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.88),
                        borderRadius: BorderRadius.circular(FigmaStyle.radiusLarge),
                        boxShadow: FigmaStyle.floatingBarShadow,
                        border: Border.all(color: FigmaStyle.divider.withOpacity(0.6)),
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _NavBarItem(
                                icon: Icons.home_outlined,
                                activeIcon: Icons.home,
                                label: "الرئيسية",
                                isActive: _currentIndex == 0,
                                onTap: () => setState(() => _currentIndex = 0),
                              ),
                              _NavBarItem(
                                icon: Icons.search_outlined,
                                activeIcon: Icons.search,
                                label: "بحث",
                                isActive: _currentIndex == 1,
                                onTap: () => setState(() => _currentIndex = 1),
                              ),
                              // إخفاء الإشعارات والرسائل للضيوف
                              if (!isGuest) ...[
                                _NavBarItem(
                                  icon: Icons.notifications_outlined,
                                  activeIcon: Icons.notifications,
                                  label: "إشعارات",
                                  isActive: _currentIndex == 2,
                                  onTap: () => setState(() => _currentIndex = 2),
                                ),
                                _NavBarItem(
                                  icon: Icons.chat_bubble_outline,
                                  activeIcon: Icons.chat_bubble,
                                  label: "رسائل",
                                  isActive: _currentIndex == 3,
                                  onTap: () => setState(() => _currentIndex = 3),
                                ),
                              ],
                              _NavBarItem(
                                icon: Icons.groups_outlined,
                                activeIcon: Icons.groups,
                                label: "تكتلات",
                                isActive: isGuest ? _currentIndex == 2 : _currentIndex == 4,
                                onTap: () => setState(() => _currentIndex = isGuest ? 2 : 4),
                              ),
                              _NavBarItem(
                                icon: Icons.pages_outlined,
                                activeIcon: Icons.pages,
                                label: "صفحات",
                                isActive: isGuest ? _currentIndex == 3 : _currentIndex == 5,
                                onTap: () => setState(() => _currentIndex = isGuest ? 3 : 5),
                              ),
                              // إخفاء الملف الشخصي للضيوف
                              if (!isGuest)
                                _NavBarItem(
                                  icon: Icons.person_outline,
                                  activeIcon: Icons.person,
                                  label: "الملف",
                                  isActive: _currentIndex == 6,
                                  onTap: () => setState(() => _currentIndex = 6),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGuestLoginBar(BuildContext context) {
    return Consumer<AuthService>(
      builder: (context, authService, child) {
        // Hide login bar if user is authenticated
        if (authService.isAuthenticated) {
          return const SizedBox.shrink();
        }
        
        return Container(
          decoration: BoxDecoration(
            color: FigmaStyle.primary.withOpacity(0.9),
            borderRadius: BorderRadius.circular(FigmaStyle.radiusLarge),
            boxShadow: FigmaStyle.floatingBarShadow,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () async {
                final result = await Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const LoginScreenDark()),
                );
                // After returning from login, update screens and force rebuild
                if (mounted) {
                  setState(() {
                    _updateScreens();
                    // Force rebuild to show new navigation items
                  });
                }
              },
              borderRadius: BorderRadius.circular(FigmaStyle.radiusLarge),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.login,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "تسجيل الدخول للتفاعل",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        fontFamily: FigmaStyle.fontFamily,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavBarItem({
    Key? key,
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? FigmaStyle.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(FigmaStyle.radiusLarge),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? activeIcon : icon,
              color: isActive ? Colors.white : FigmaStyle.textSecondary,
              size: 24,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.white : FigmaStyle.textSecondary,
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                fontFamily: FigmaStyle.fontFamily,
                fontFamilyFallback: FigmaStyle.fontFamilyFallback,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// تم حذف كل الـ Placeholders واستخدام الـ Screens الحقيقية!
