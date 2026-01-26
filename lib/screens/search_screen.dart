import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../utils/id_helper.dart';
import '../constants/figma_style.dart';
import 'profile_screen.dart';
import 'friend_requests_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _users = [];
  bool _isLoading = false;
  bool _hasSearched = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _searchUsers(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _users = [];
        _hasSearched = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _hasSearched = true;
    });

    try {
      final response = await ApiService.get('/users/search?q=${Uri.encodeComponent(query)}');
      final users = response['data'] ?? [];
      
      setState(() {
        _users = users;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في البحث: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _sendFriendRequest(String userId) async {
    if (userId.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('خطأ: معرف المستخدم غير صالح'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }
    
    try {
      await ApiService.post('/friend-requests', {'receiverId': userId});
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ تم إرسال طلب الصداقة بنجاح'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
        
        // Refresh search results
        await _searchUsers(_searchController.text);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في إرسال الطلب: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: FigmaStyle.textPrimary,
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'ابحث عن مستخدمين...',
            border: InputBorder.none,
            hintStyle: TextStyle(
              color: FigmaStyle.textSecondary.withOpacity(0.6),
              fontFamily: FigmaStyle.fontFamily,
              fontFamilyFallback: FigmaStyle.fontFamilyFallback,
            ),
          ),
          style: TextStyle(
            fontSize: 16,
            color: FigmaStyle.textPrimary,
            fontFamily: FigmaStyle.fontFamily,
            fontFamilyFallback: FigmaStyle.fontFamilyFallback,
          ),
          onChanged: (value) {
            if (value.length >= 2) {
              _searchUsers(value);
            } else {
              setState(() {
                _users = [];
                _hasSearched = false;
              });
            }
          },
        ),
        actions: [
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _users = [];
                  _hasSearched = false;
                });
              },
            ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: FigmaStyle.backgroundGradient),
        child: RefreshIndicator(
          onRefresh: () async {
            if (_searchController.text.isNotEmpty) {
              await _searchUsers(_searchController.text);
            }
          },
          color: FigmaStyle.primary,
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : !_hasSearched
                  ? SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: SizedBox(
                        height: MediaQuery.of(context).size.height - 200,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.search,
                                size: 80,
                                color: FigmaStyle.textSecondary.withOpacity(0.4),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'ابحث عن مستخدمين',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: FigmaStyle.textPrimary,
                                  fontFamily: FigmaStyle.fontFamily,
                                  fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'اكتب اسم المستخدم أو البريد الإلكتروني',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: FigmaStyle.textSecondary,
                                  fontFamily: FigmaStyle.fontFamily,
                                  fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : _users.isEmpty
                      ? SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: SizedBox(
                            height: MediaQuery.of(context).size.height - 200,
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.person_search,
                                    size: 60,
                                    color: FigmaStyle.textSecondary.withOpacity(0.5),
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    'لا توجد نتائج',
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: FigmaStyle.textPrimary,
                                      fontFamily: FigmaStyle.fontFamily,
                                      fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                      itemCount: _users.length,
                      itemBuilder: (context, index) {
                        final user = _users[index];
                        final userMap = IdHelper.safeMap(user);
                        final userId = IdHelper.safeIdToString(userMap['_id']);
                        
                        final bool isValidId = userId.isNotEmpty;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          elevation: 0,
                          color: Colors.white.withOpacity(0.9),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(FigmaStyle.radiusMedium),
                          ),
                          child: InkWell(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ProfileScreen(userId: userId),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(FigmaStyle.radiusMedium),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Container(
                                    width: 56,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        colors: <Color>[
                                          FigmaStyle.primary,
                                          FigmaStyle.primary.withOpacity(0.75),
                                        ],
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        (userMap['username'] ?? 'U')
                                            .toString()
                                            .substring(0, 1)
                                            .toUpperCase(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 24,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          userMap['username']?.toString() ?? 'مستخدم',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 16,
                                            color: FigmaStyle.textPrimary,
                                            fontFamily: FigmaStyle.fontFamily,
                                            fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                                          ),
                                        ),
                                        if (userMap['firstName'] != null) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            '${userMap['firstName']} ${userMap['lastName'] ?? ''}',
                                            style: const TextStyle(
                                              fontSize: 14,
                                              color: FigmaStyle.textSecondary,
                                              fontFamily: FigmaStyle.fontFamily,
                                              fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                                            ),
                                          ),
                                        ],
                                        if (userMap['bio'] != null &&
                                            userMap['bio'].toString().isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            userMap['bio'].toString(),
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: FigmaStyle.textSecondary,
                                              fontFamily: FigmaStyle.fontFamily,
                                              fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton.icon(
                                    onPressed: isValidId
                                        ? () => _sendFriendRequest(userId)
                                        : null,
                                    icon: const Icon(Icons.person_add, size: 18),
                                    label: const Text('إضافة'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: isValidId ? FigmaStyle.primary : Colors.grey,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(FigmaStyle.radiusMedium),
                                      ),
                                      textStyle: const TextStyle(
                                        fontFamily: FigmaStyle.fontFamily,
                                        fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ),
    );
  }
}
