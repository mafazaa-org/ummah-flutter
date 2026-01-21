import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../utils/id_helper.dart';
import '../constants/figma_style.dart';

class FriendRequestsScreen extends StatefulWidget {
  const FriendRequestsScreen({super.key});

  @override
  State<FriendRequestsScreen> createState() => _FriendRequestsScreenState();
}

class _FriendRequestsScreenState extends State<FriendRequestsScreen> {
  List<dynamic> _receivedRequests = [];
  List<dynamic> _sentRequests = [];
  bool _isLoading = true;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() => _isLoading = true);
    try {
      final received = await ApiService.get('/friend-requests/received');
      final sent = await ApiService.get('/friend-requests/sent');
      
      setState(() {
        _receivedRequests = received['data'] ?? [];
        _sentRequests = sent['data'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في تحميل الطلبات: $e')),
        );
      }
    }
  }

  Future<void> _acceptRequest(String requestId) async {
    if (requestId.isEmpty) {
      return;
    }
    
    try {
      await ApiService.post('/friend-requests/$requestId/accept', {});
      await _loadRequests();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ تم قبول طلب الصداقة بنجاح'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في قبول الطلب: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _rejectRequest(String requestId) async {
    if (requestId.isEmpty) {
      return;
    }
    
    try {
      await ApiService.post('/friend-requests/$requestId/reject', {});
      await _loadRequests();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم رفض طلب الصداقة'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في رفض الطلب: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _cancelRequest(String requestId) async {
    if (requestId.isEmpty) {
      return;
    }
    
    try {
      await ApiService.post('/friend-requests/$requestId/cancel', {});
      await _loadRequests();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إلغاء طلب الصداقة'),
            backgroundColor: Colors.grey,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في إلغاء الطلب: $e'),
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
        title: Text(
          'طلبات الصداقة',
          style: TextStyle(
            fontFamily: FigmaStyle.fontFamily,
            fontFamilyFallback: FigmaStyle.fontFamilyFallback,
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: FigmaStyle.backgroundGradient),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  // Tabs
                  Container(
                    margin: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(FigmaStyle.radiusMedium),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => setState(() => _currentIndex = 0),
                            child: Container(
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: _currentIndex == 0
                                    ? FigmaStyle.primary
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(FigmaStyle.radiusMedium),
                              ),
                              child: Text(
                                'الواردة (${_receivedRequests.length})',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _currentIndex == 0 ? Colors.white : FigmaStyle.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: FigmaStyle.fontFamily,
                                  fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: () => setState(() => _currentIndex = 1),
                            child: Container(
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: _currentIndex == 1
                                    ? FigmaStyle.primary
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(FigmaStyle.radiusMedium),
                              ),
                              child: Text(
                                'المرسلة (${_sentRequests.length})',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _currentIndex == 1 ? Colors.white : FigmaStyle.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: FigmaStyle.fontFamily,
                                  fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // القائمة
                  Expanded(
                    child: _currentIndex == 0
                        ? _buildReceivedRequests()
                        : _buildSentRequests(),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildReceivedRequests() {
    if (_receivedRequests.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_add_disabled, size: 80, color: Colors.grey),
            SizedBox(height: 20),
            Text(
              'لا توجد طلبات صداقة واردة',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: _receivedRequests.length,
      itemBuilder: (context, index) {
        final request = _receivedRequests[index];
        final requestMap = IdHelper.safeMap(request);
        final sender = IdHelper.safeMap(requestMap['sender']);
        final requestId = IdHelper.safeIdToString(requestMap['_id']);
        
        // Check if requestId is valid
        final bool isValidId = requestId.isNotEmpty;

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          color: Colors.white.withOpacity(0.9),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(FigmaStyle.radiusMedium),
          ),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: FigmaStyle.primary.withOpacity(0.2),
                  child: Text(
                    (sender['username'] ?? 'U')
                        .toString()
                        .substring(0, 1)
                        .toUpperCase(),
                    style: TextStyle(
                      color: FigmaStyle.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sender['username']?.toString() ?? 'مستخدم',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: FigmaStyle.textPrimary,
                          fontFamily: FigmaStyle.fontFamily,
                          fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                        ),
                      ),
                      if (sender['firstName'] != null)
                        Text(
                          '${sender['firstName']} ${sender['lastName'] ?? ''}',
                          style: TextStyle(
                            fontSize: 13,
                            color: FigmaStyle.textSecondary,
                            fontFamily: FigmaStyle.fontFamily,
                            fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                          ),
                        ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('قبول'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(FigmaStyle.radiusMedium),
                        ),
                        textStyle: TextStyle(
                          fontFamily: FigmaStyle.fontFamily,
                          fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                        ),
                      ),
                      onPressed: isValidId
                          ? () => _acceptRequest(requestId)
                          : null,
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text('رفض'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(FigmaStyle.radiusMedium),
                        ),
                        textStyle: TextStyle(
                          fontFamily: FigmaStyle.fontFamily,
                          fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                        ),
                      ),
                      onPressed: isValidId
                          ? () => _rejectRequest(requestId)
                          : null,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSentRequests() {
    if (_sentRequests.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.send, size: 80, color: Colors.grey),
            SizedBox(height: 20),
            Text(
              'لا توجد طلبات صداقة مرسلة',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: _sentRequests.length,
      itemBuilder: (context, index) {
        final request = _sentRequests[index];
        final requestMap = IdHelper.safeMap(request);
        final receiver = IdHelper.safeMap(requestMap['receiver']);
        final requestId = IdHelper.safeIdToString(requestMap['_id']);
        
        final bool isValidId = requestId.isNotEmpty;

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          color: Colors.white.withOpacity(0.9),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(FigmaStyle.radiusMedium),
          ),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: FigmaStyle.primary.withOpacity(0.2),
                  child: Text(
                    (receiver['username'] ?? 'U')
                        .toString()
                        .substring(0, 1)
                        .toUpperCase(),
                    style: TextStyle(
                      color: FigmaStyle.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        receiver['username']?.toString() ?? 'مستخدم',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: FigmaStyle.textPrimary,
                          fontFamily: FigmaStyle.fontFamily,
                          fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                        ),
                      ),
                      if (receiver['firstName'] != null)
                        Text(
                          '${receiver['firstName']} ${receiver['lastName'] ?? ''}',
                          style: TextStyle(
                            fontSize: 13,
                            color: FigmaStyle.textSecondary,
                            fontFamily: FigmaStyle.fontFamily,
                            fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                          ),
                        ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.cancel, size: 18),
                  label: const Text('إلغاء'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(FigmaStyle.radiusMedium),
                    ),
                    textStyle: TextStyle(
                      fontFamily: FigmaStyle.fontFamily,
                      fontFamilyFallback: FigmaStyle.fontFamilyFallback,
                    ),
                  ),
                  onPressed: isValidId
                      ? () => _cancelRequest(requestId)
                      : null,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

}
