import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../constants/app_colors.dart';
import '../utils/id_helper.dart';
import 'chat_screen.dart';

class CreateGroupChatScreen extends StatefulWidget {
  const CreateGroupChatScreen({super.key});

  @override
  State<CreateGroupChatScreen> createState() => _CreateGroupChatScreenState();
}

class _CreateGroupChatScreenState extends State<CreateGroupChatScreen> {
  final TextEditingController _nameController = TextEditingController();
  List<dynamic> _friends = [];
  List<String> _selectedFriends = [];
  bool _isLoading = true;
  bool _isCreating = false;

  @override
  void initState() {
    super.initState();
    _loadFriends();
  }

  Future<void> _loadFriends() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.get('/users/friends');
      setState(() {
        _friends = IdHelper.safeList(response['data']);
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في تحميل الأصدقاء: $e')),
        );
      }
    }
  }

  Future<void> _createGroupChat() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال اسم المجموعة')),
      );
      return;
    }

    if (_selectedFriends.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار صديق واحد على الأقل')),
      );
      return;
    }

    setState(() => _isCreating = true);
    
    try {
      final response = await ApiService.post('/messages/group-chats', {
        'name': _nameController.text.trim(),
        'participants': _selectedFriends,
      });

      final conversationId = IdHelper.safeIdToString(response['data']['_id']);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ تم إنشاء المجموعة بنجاح')),
        );

        // Navigate to chat screen
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => ChatScreen(
              conversationId: conversationId,
              conversationName: _nameController.text.trim(),
            ),
          ),
        );
      }
    } catch (e) {
      setState(() => _isCreating = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في إنشاء المجموعة: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundMain,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceCard,
        elevation: 0,
        title: const Text(
          'إنشاء مجموعة شات',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Group name input
                Container(
                  padding: const EdgeInsets.all(16),
                  color: AppColors.surfaceCard,
                  child: TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      hintText: 'اسم المجموعة',
                      prefixIcon: const Icon(Icons.group, color: AppColors.primaryIndigo),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.primaryIndigo, width: 2),
                      ),
                      filled: true,
                      fillColor: AppColors.backgroundMain,
                    ),
                    style: const TextStyle(color: AppColors.textPrimary),
                  ),
                ),
                
                // Selected friends count
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  color: AppColors.surfaceCard.withOpacity(0.5),
                  child: Row(
                    children: [
                      const Icon(Icons.people, color: AppColors.textSecondary, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'تم اختيار ${_selectedFriends.length} من ${_friends.length}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),

                // Friends list
                Expanded(
                  child: _friends.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.people_outline, size: 80, color: Colors.grey[300]),
                              const SizedBox(height: 16),
                              Text(
                                'لا يوجد أصدقاء',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: _friends.length,
                          itemBuilder: (context, index) {
                            final friend = IdHelper.safeMap(_friends[index]);
                            final friendId = IdHelper.safeIdToString(friend['_id']);
                            final isSelected = _selectedFriends.contains(friendId);

                            return CheckboxListTile(
                              value: isSelected,
                              onChanged: (bool? value) {
                                setState(() {
                                  if (value == true) {
                                    _selectedFriends.add(friendId);
                                  } else {
                                    _selectedFriends.remove(friendId);
                                  }
                                });
                              },
                              title: Text(
                                friend['username']?.toString() ?? 'صديق',
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: friend['bio'] != null && friend['bio'].toString().isNotEmpty
                                  ? Text(
                                      friend['bio'].toString(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(color: AppColors.textSecondary),
                                    )
                                  : null,
                              secondary: CircleAvatar(
                                radius: 24,
                                backgroundColor: AppColors.primaryIndigo.withOpacity(0.2),
                                backgroundImage: (friend['avatar'] != null &&
                                        friend['avatar'].toString().startsWith('http'))
                                    ? NetworkImage(friend['avatar'])
                                    : null,
                                child: (friend['avatar'] == null ||
                                        !friend['avatar'].toString().startsWith('http'))
                                    ? const Icon(Icons.person, color: AppColors.primaryIndigo)
                                    : null,
                              ),
                              activeColor: AppColors.primaryIndigo,
                              checkColor: Colors.white,
                            );
                          },
                        ),
                ),

                // Create button
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    top: false,
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isCreating ? null : _createGroupChat,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryIndigo,
                          disabledBackgroundColor: AppColors.textSecondary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isCreating
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : const Text(
                                'إنشاء المجموعة',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
}

