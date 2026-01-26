import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/socket_service.dart';
import '../utils/id_helper.dart';
import '../constants/figma_style.dart';

class ChatScreen extends StatefulWidget {
  final String conversationId;
  final String conversationName;

  const ChatScreen({
    super.key,
    required this.conversationId,
    required this.conversationName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final SocketService _socketService = SocketService();
  
  List<dynamic> _messages = [];
  bool _isLoading = true;
  bool _isTyping = false;
  String? _userId;

  @override
  void initState() {
    super.initState();
    _loadUser();
    _loadMessages();
    _setupSocketListeners();
  }

  Future<void> _loadUser() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    setState(() => _userId = IdHelper.safeIdToString(authService.user?['_id']));
  }

  void _setupSocketListeners() {
    _socketService.onNewMessage((data) {
      if (mounted) {
        final message = IdHelper.safeMap(data);
        if (IdHelper.safeIdToString(message['conversation']) == widget.conversationId) {
          setState(() {
            _messages.add(message); // Add new messages at the end (bottom)
          });
          _scrollToBottom();
        }
      }
    });

    _socketService.onTyping(widget.conversationId, (data) {
      final typingData = IdHelper.safeMap(data);
      if (typingData['userId'] != _userId && mounted) {
        setState(() => _isTyping = typingData['isTyping'] == true);
      }
    });
  }

  Future<void> _loadMessages() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.get(
        '/messages/conversations/${widget.conversationId}/messages?limit=50',
      );
      setState(() {
        // Messages should be in chronological order (oldest first, newest last)
        _messages = List<dynamic>.from(response['data'] ?? []);
        _isLoading = false;
      });
      _scrollToBottom();
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  void _sendMessage() {
    final content = _messageController.text.trim();
    if (content.isEmpty) {
      return;
    }
    
    if (_userId == null || _userId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('خطأ: لا يمكن إرسال الرسالة. يرجى تسجيل الدخول مرة أخرى')),
      );
      return;
    }

    if (!_socketService.isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('خطأ: الاتصال غير متاح. يرجى المحاولة لاحقاً')),
      );
      return;
    }

    _socketService.sendMessage(
      conversationId: widget.conversationId,
      content: content,
      type: 'text',
      senderId: _userId!,
    );

    _messageController.clear();
  }

  void _onTypingChanged(String text) {
    if (_userId != null) {
      _socketService.sendTyping(
        conversationId: widget.conversationId,
        userId: _userId!,
        isTyping: text.isNotEmpty,
      );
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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.conversationName,
              style: const TextStyle(
                color: FigmaStyle.textPrimary,
                fontWeight: FontWeight.w700,
                fontFamily: FigmaStyle.fontFamily,
                fontFamilyFallback: FigmaStyle.fontFamilyFallback,
              ),
            ),
            if (_isTyping)
              const Text(
                'يكتب...',
                style: TextStyle(
                  fontSize: 12,
                  color: FigmaStyle.textSecondary,
                  fontFamily: FigmaStyle.fontFamily,
                  fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                ),
              ),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: FigmaStyle.backgroundGradient),
        child: Column(
          children: [
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _messages.isEmpty
                      ? const Center(
                          child: Text(
                            'ابدأ المحادثة',
                            style: TextStyle(
                              color: FigmaStyle.textSecondary,
                              fontFamily: FigmaStyle.fontFamily,
                              fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                            ),
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          reverse: true, // Reverse list so newest messages appear at bottom
                          padding: const EdgeInsets.all(12),
                          itemCount: _messages.length,
                          itemBuilder: (context, index) {
                            // Reverse index to show newest at bottom
                            final reversedIndex = _messages.length - 1 - index;
                            final message = _messages[reversedIndex];
                            final messageMap = IdHelper.safeMap(message);
                            final sender = IdHelper.safeMap(messageMap['sender']);
                            final senderId = IdHelper.safeIdToString(sender['_id']) ??
                                IdHelper.safeIdToString(sender['id']);
                            final isMe = senderId == _userId;

                            return Align(
                              alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                constraints: BoxConstraints(
                                  maxWidth: MediaQuery.of(context).size.width * 0.74,
                                ),
                                decoration: BoxDecoration(
                                  color: isMe ? FigmaStyle.primary : FigmaStyle.bubbleOther,
                                  borderRadius: BorderRadius.only(
                                    topLeft: const Radius.circular(FigmaStyle.radiusMedium),
                                    topRight: const Radius.circular(FigmaStyle.radiusMedium),
                                    bottomLeft:
                                        Radius.circular(isMe ? FigmaStyle.radiusMedium : 8),
                                    bottomRight:
                                        Radius.circular(isMe ? 8 : FigmaStyle.radiusMedium),
                                  ),
                                  boxShadow: FigmaStyle.cardShadow,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (!isMe)
                                      Text(
                                        sender['username']?.toString() ?? 'مستخدم',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: FigmaStyle.primary,
                                          fontFamily: FigmaStyle.fontFamily,
                                          fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                                        ),
                                      ),
                                    Text(
                                      messageMap['content']?.toString() ?? '',
                                      style: TextStyle(
                                        color: isMe ? Colors.white : Colors.black87,
                                        fontSize: 15,
                                        height: 1.3,
                                        fontFamily: FigmaStyle.fontFamily,
                                        fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.92),
                border: const Border(top: BorderSide(color: FigmaStyle.divider)),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(FigmaStyle.radiusLarge),
                  topRight: Radius.circular(FigmaStyle.radiusLarge),
                ),
                boxShadow: FigmaStyle.floatingBarShadow,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: InputDecoration(
                        hintText: 'اكتب رسالة...',
                        hintStyle: const TextStyle(
                          color: FigmaStyle.textSecondary,
                          fontFamily: FigmaStyle.fontFamily,
                          fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(FigmaStyle.radiusLarge),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                      onChanged: _onTypingChanged,
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  CircleAvatar(
                    backgroundColor: FigmaStyle.primary,
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white),
                      onPressed: _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _socketService.removeListener('newMessage');
    _socketService.removeListener('typing:${widget.conversationId}');
    super.dispose();
  }
}
