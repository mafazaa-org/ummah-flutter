import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/socket_service.dart';
import '../utils/id_helper.dart';
import '../constants/figma_style.dart';
import 'chat_screen.dart';
import 'new_conversation_screen.dart';
import 'create_group_chat_screen.dart';

class MessagesListScreen extends StatefulWidget {
  const MessagesListScreen({super.key});

  @override
  State<MessagesListScreen> createState() => _MessagesListScreenState();
}

class _MessagesListScreenState extends State<MessagesListScreen> with SingleTickerProviderStateMixin {
  List<dynamic> _conversations = [];
  List<dynamic> _friends = [];
  bool _isLoading = true;
  bool _isLoadingFriends = true;
  final SocketService _socketService = SocketService();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadConversations();
    _loadFriends();
    _setupSocketListeners();
  }

  void _setupSocketListeners() {
    _socketService.onNewMessage((data) {
      if (mounted) {
        _loadConversations();
      }
    });
  }

  Future<void> _loadConversations() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.get('/messages/conversations');
      setState(() {
        _conversations = response['data'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في تحميل المحادثات: $e')),
        );
      }
    }
  }

  Future<void> _loadFriends() async {
    setState(() => _isLoadingFriends = true);
    try {
      final response = await ApiService.get('/users/friends');
      setState(() {
        _friends = response['data'] ?? [];
        _isLoadingFriends = false;
      });
    } catch (e) {
      setState(() => _isLoadingFriends = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في تحميل الأصدقاء: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: FigmaStyle.textPrimary,
        title: Text(
          'الرسائل',
          style: TextStyle(
            fontFamily: FigmaStyle.fontFamily,
            fontFamilyFallback: FigmaStyle.fontFamilyFallback,
          ),
        ),
        actions: [
          PopupMenuButton(
            icon: Icon(
              Icons.add,
              color: FigmaStyle.textPrimary,
            ),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'private',
                child: Row(
                  children: [
                    Icon(Icons.person_add),
                    SizedBox(width: 8),
                    Text('محادثة خاصة'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'group',
                child: Row(
                  children: [
                    Icon(Icons.group_add),
                    SizedBox(width: 8),
                    Text('مجموعة شات'),
                  ],
                ),
              ),
            ],
            onSelected: (value) {
              if (value == 'private') {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const NewConversationScreen(),
                  ),
                ).then((_) => _loadConversations());
              } else if (value == 'group') {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const CreateGroupChatScreen(),
                  ),
                ).then((_) => _loadConversations());
              }
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: FigmaStyle.primary,
          labelColor: FigmaStyle.primary,
          unselectedLabelColor: FigmaStyle.textSecondary,
          labelStyle: TextStyle(
            fontFamily: FigmaStyle.fontFamily,
            fontFamilyFallback: FigmaStyle.fontFamilyFallback,
          ),
          tabs: const [
            Tab(text: 'الأصدقاء', icon: Icon(Icons.people)),
            Tab(text: 'المحادثات', icon: Icon(Icons.chat_bubble)),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: FigmaStyle.backgroundGradient),
        child: TabBarView(
          controller: _tabController,
          children: [
            // Tab 1: Friends
            _buildFriendsTab(),
            // Tab 2: Conversations
            _buildConversationsTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildFriendsTab() {
    return RefreshIndicator(
      onRefresh: _loadFriends,
      child: _isLoadingFriends
          ? const Center(child: CircularProgressIndicator())
          : _friends.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.people_outline,
                        size: 80,
                        color: Colors.grey[300],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'لا يوجد أصدقاء بعد',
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
                    
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        color: Colors.white.withOpacity(0.9),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(FigmaStyle.radiusMedium),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            radius: 28,
                            backgroundColor: FigmaStyle.primary.withOpacity(0.2),
                            backgroundImage: (friend['avatar'] != null && friend['avatar'].toString().startsWith('http'))
                                ? NetworkImage(friend['avatar'])
                                : null,
                            child: (friend['avatar'] == null || !friend['avatar'].toString().startsWith('http'))
                                ? Icon(
                                    Icons.person,
                                    color: FigmaStyle.primary,
                                    size: 28,
                                  )
                                : null,
                          ),
                          title: Text(
                            friend['username']?.toString() ?? 'صديق',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: FigmaStyle.textPrimary,
                              fontFamily: FigmaStyle.fontFamily,
                              fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                            ),
                          ),
                          subtitle: friend['bio'] != null && friend['bio'].toString().isNotEmpty
                              ? Text(
                                  friend['bio'].toString(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: FigmaStyle.textSecondary,
                                    fontFamily: FigmaStyle.fontFamily,
                                    fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                                  ),
                                )
                              : null,
                          trailing: Icon(
                            Icons.chat_bubble,
                            color: FigmaStyle.textSecondary,
                          ),
                          onTap: () async {
                          // Start conversation with this friend
                          try {
                            final response = await ApiService.post('/messages/conversations', {
                              'participants': [friendId],
                              'type': 'private',
                            });
                            
                            final conversationId = IdHelper.safeIdToString(response['data']['_id']);
                            
                            if (mounted) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ChatScreen(
                                    conversationId: conversationId,
                                    conversationName: friend['username']?.toString() ?? 'صديق',
                                  ),
                                ),
                              ).then((_) {
                                _loadConversations();
                                _tabController.animateTo(1); // Switch to conversations tab
                              });
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('خطأ في بدء المحادثة: $e')),
                              );
                            }
                          }
                        },
                      ),
                    );
                  },
                ),
    );
  }

  Widget _buildConversationsTab() {
    return RefreshIndicator(
      onRefresh: _loadConversations,
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _conversations.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 80,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'لا توجد محادثات',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const NewConversationScreen(),
                              ),
                            ).then((_) => _loadConversations());
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('محادثة جديدة'),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _conversations.length,
                    itemBuilder: (context, index) {
                      final conversation = _conversations[index];
                      final convMap = IdHelper.safeMap(conversation);
                      final participants = IdHelper.safeList(convMap['participants']);
                      final lastMessage = convMap['lastMessage'] != null
                          ? IdHelper.safeMap(convMap['lastMessage'])
                          : null;
                      
                      // Get other participant (for private chats)
                      final otherParticipant = participants.isNotEmpty
                          ? IdHelper.safeMap(participants[0])
                          : {};

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        color: Colors.white.withOpacity(0.9),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(FigmaStyle.radiusMedium),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            radius: 28,
                            backgroundColor: FigmaStyle.primary.withOpacity(0.2),
                            child: Icon(
                              convMap['type'] == 'group' ? Icons.group : Icons.person,
                              color: FigmaStyle.primary,
                              size: 28,
                            ),
                          ),
                          title: Text(
                            convMap['type'] == 'group'
                                ? (convMap['name']?.toString() ?? 'مجموعة')
                                : (otherParticipant['username']?.toString() ?? 'مستخدم'),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: FigmaStyle.textPrimary,
                              fontFamily: FigmaStyle.fontFamily,
                              fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                            ),
                          ),
                          subtitle: lastMessage != null
                              ? Text(
                                  lastMessage['content']?.toString() ?? 'رسالة',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: FigmaStyle.textSecondary,
                                    fontFamily: FigmaStyle.fontFamily,
                                    fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                                  ),
                                )
                              : null,
                          trailing: Icon(
                            Icons.chevron_right,
                            color: FigmaStyle.textSecondary,
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ChatScreen(
                                  conversationId: IdHelper.safeIdToString(convMap['_id']) ??
                                                  IdHelper.safeIdToString(convMap['id']) ??
                                                  '',
                                  conversationName: convMap['type'] == 'group'
                                      ? (convMap['name']?.toString() ?? 'مجموعة')
                                      : (otherParticipant['username']?.toString() ?? 'مستخدم'),
                                ),
                              ),
                            ).then((_) => _loadConversations());
                          },
                        ),
                      );
                    },
                  ),
    );
  }

  @override
  void dispose() {
    _socketService.removeListener('newMessage');
    _tabController.dispose();
    super.dispose();
  }
}
