import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../utils/id_helper.dart';
import 'chat_screen.dart';

class NewConversationScreen extends StatefulWidget {
  const NewConversationScreen({super.key});

  @override
  State<NewConversationScreen> createState() => _NewConversationScreenState();
}

class _NewConversationScreenState extends State<NewConversationScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _users = [];
  List<String> _selectedUsers = [];
  bool _isLoading = false;

  Future<void> _searchUsers(String query) async {
    if (query.trim().isEmpty) {
      setState(() => _users = []);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final response = await ApiService.get('/users/search?q=$query');
      setState(() {
        _users = response['data'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _createConversation() async {
    if (_selectedUsers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء اختيار مستخدم واحد على الأقل')),
      );
      return;
    }

    try {
      final response = await ApiService.post('/messages/conversations', {
        'type': _selectedUsers.length == 1 ? 'private' : 'group',
        'participants': _selectedUsers,
      });

      if (!mounted) return;

      final conversation = IdHelper.safeMap(response['data']);
      final conversationId = IdHelper.safeIdToString(conversation['_id']) ??
                            IdHelper.safeIdToString(conversation['id']) ??
                            '';

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ChatScreen(
            conversationId: conversationId,
            conversationName: conversation['name']?.toString() ?? 'محادثة',
          ),
        ),
      );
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
        title: const Text('محادثة جديدة'),
        actions: [
          if (_selectedUsers.isNotEmpty)
            TextButton(
              onPressed: _createConversation,
              child: const Text(
                'إنشاء',
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'ابحث عن مستخدم...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              onChanged: _searchUsers,
            ),
          ),
          if (_selectedUsers.isNotEmpty)
            Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _selectedUsers.length,
                itemBuilder: (context, index) {
                  final userId = _selectedUsers[index];
                  final user = _users.firstWhere(
                    (u) => IdHelper.safeIdToString(IdHelper.safeMap(u)['_id']) == userId,
                    orElse: () => {'username': 'مستخدم'},
                  );
                  final userMap = IdHelper.safeMap(user);

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Chip(
                      label: Text(userMap['username']?.toString() ?? 'مستخدم'),
                      deleteIcon: const Icon(Icons.close, size: 18),
                      onDeleted: () {
                        setState(() => _selectedUsers.remove(userId));
                      },
                    ),
                  );
                },
              ),
            ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _users.isEmpty
                    ? Center(
                        child: Text(
                          'ابحث عن مستخدمين',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _users.length,
                        itemBuilder: (context, index) {
                          final user = _users[index];
                          final userMap = IdHelper.safeMap(user);
                          final userId = IdHelper.safeIdToString(userMap['_id']) ??
                                        IdHelper.safeIdToString(userMap['id']) ??
                                        '';
                          final isSelected = _selectedUsers.contains(userId);

                          return CheckboxListTile(
                            value: isSelected,
                            onChanged: (bool? value) {
                              setState(() {
                                if (value == true) {
                                  _selectedUsers.add(userId);
                                } else {
                                  _selectedUsers.remove(userId);
                                }
                              });
                            },
                            title: Text(userMap['username']?.toString() ?? 'مستخدم'),
                            subtitle: Text(userMap['email']?.toString() ?? ''),
                            secondary: CircleAvatar(
                              child: Text(
                                (userMap['username'] ?? 'U')
                                    .toString()
                                    .substring(0, 1)
                                    .toUpperCase(),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
