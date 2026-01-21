import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../utils/id_helper.dart';
import '../theme/app_theme_dark.dart';

class ManagePageScreen extends StatefulWidget {
  final String pageId;
  final Map<String, dynamic> pageData;

  const ManagePageScreen({
    super.key,
    required this.pageId,
    required this.pageData,
  });

  @override
  State<ManagePageScreen> createState() => _ManagePageScreenState();
}

class _ManagePageScreenState extends State<ManagePageScreen> {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  bool _isLoading = false;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Admins Management
  List<dynamic> _admins = [];
  bool _loadingAdmins = true;
  final TextEditingController _adminSearchController = TextEditingController();
  List<dynamic> _adminSearchResults = [];
  bool _isSearchingAdmins = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.pageData['name']);
    _descriptionController = TextEditingController(text: widget.pageData['description']);
    _loadAdmins();
  }

  Future<void> _loadAdmins() async {
    setState(() => _loadingAdmins = true);
    try {
      final response = await ApiService.get('/pages/${widget.pageId}');
      final page = response['data'];
      setState(() {
        final admin = IdHelper.safeMap(page['admin']); // Owner
        final adminsList = IdHelper.safeList(page['admins']); // Additional admins
        
        // Combine them for display, marking owner
        _admins = [
          {...admin, 'isOwner': true},
          ...adminsList.map((a) => {...IdHelper.safeMap(a), 'isOwner': false}),
        ];
        _loadingAdmins = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _loadingAdmins = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ في تحميل المسؤولين: $e')));
      }
    }
  }

  Future<void> _updatePageInfo() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await ApiService.patch('/pages/${widget.pageId}', {
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم تحديث بيانات الصفحة بنجاح'), backgroundColor: AppThemeDark.successGreen),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
      }
    }
  }

  Future<void> _searchUsersForAdmin(String query) async {
    if (query.trim().isEmpty) {
      setState(() => _adminSearchResults = []);
      return;
    }
    setState(() => _isSearchingAdmins = true);
    try {
      final response = await ApiService.get('/users/search?q=${Uri.encodeComponent(query)}');
      setState(() {
        _adminSearchResults = response['data'] ?? [];
        _isSearchingAdmins = false;
      });
    } catch (e) {
      setState(() => _isSearchingAdmins = false);
    }
  }

  Future<void> _addAdmin(String userId) async {
    try {
      await ApiService.post('/pages/${widget.pageId}/admins', {'userId': userId});
      _adminSearchController.clear();
      setState(() => _adminSearchResults = []);
      await _loadAdmins();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إضافة المسؤول بنجاح'), backgroundColor: AppThemeDark.successGreen),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
      }
    }
  }

  Future<void> _removeAdmin(String userId) async {
    try {
      await ApiService.delete('/pages/${widget.pageId}/admins/$userId');
      await _loadAdmins();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إزالة المسؤول بنجاح'), backgroundColor: AppThemeDark.successGreen),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeDark.backgroundMain,
      appBar: AppBar(
        title: const Text('إدارة الصفحة'),
        backgroundColor: AppThemeDark.surfaceCard,
        foregroundColor: AppThemeDark.textPrimary,
        bottom: TabBar(
          controller: DefaultTabController.of(context),
          labelColor: AppThemeDark.primaryIndigo,
          unselectedLabelColor: AppThemeDark.textSecondary,
          indicatorColor: AppThemeDark.primaryIndigo,
          tabs: const [
            Tab(text: 'الإعدادات'),
            Tab(text: 'المسؤولين'),
          ],
        ),
      ),
      body: DefaultTabController(
        length: 2,
        child: TabBarView(
          children: [
            // Settings Tab
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      style: const TextStyle(color: AppThemeDark.textPrimary),
                      decoration: InputDecoration(
                        labelText: 'اسم الصفحة',
                        labelStyle: const TextStyle(color: AppThemeDark.textSecondary),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppThemeDark.radiusMedium),
                          borderSide: const BorderSide(color: AppThemeDark.borderColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppThemeDark.radiusMedium),
                          borderSide: const BorderSide(color: AppThemeDark.primaryIndigo),
                        ),
                      ),
                      validator: (value) => value == null || value.isEmpty ? 'يرجى إدخال اسم الصفحة' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      style: const TextStyle(color: AppThemeDark.textPrimary),
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: 'وصف الصفحة',
                        labelStyle: const TextStyle(color: AppThemeDark.textSecondary),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppThemeDark.radiusMedium),
                          borderSide: const BorderSide(color: AppThemeDark.borderColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppThemeDark.radiusMedium),
                          borderSide: const BorderSide(color: AppThemeDark.primaryIndigo),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _updatePageInfo,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppThemeDark.primaryIndigo,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppThemeDark.radiusMedium)),
                        ),
                        child: _isLoading 
                           ? const CircularProgressIndicator(color: Colors.white) 
                           : const Text('حفظ التغييرات', style: TextStyle(color: Colors.white, fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Admins Tab
            Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  color: AppThemeDark.surfaceCard,
                  child: Column(
                    children: [
                      TextField(
                        controller: _adminSearchController,
                        style: const TextStyle(color: AppThemeDark.textPrimary),
                        decoration: InputDecoration(
                          hintText: 'ابحث لإضافة مسؤول...',
                          hintStyle: const TextStyle(color: AppThemeDark.textSecondary),
                          prefixIcon: const Icon(Icons.search, color: AppThemeDark.textSecondary),
                          filled: true,
                          fillColor: AppThemeDark.surfaceCard,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppThemeDark.radiusLarge),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onChanged: (val) {
                           if (val.length > 2) _searchUsersForAdmin(val);
                           else setState(() => _adminSearchResults = []);
                        },
                      ),
                      if (_adminSearchResults.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 8),
                          constraints: const BoxConstraints(maxHeight: 200),
                          decoration: BoxDecoration(
                             color: AppThemeDark.surfaceCardSecondary,
                             borderRadius: BorderRadius.circular(AppThemeDark.radiusMedium),
                             border: Border.all(color: AppThemeDark.borderColor),
                          ),
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: _adminSearchResults.length,
                            itemBuilder: (context, index) {
                               final user = _adminSearchResults[index];
                               final userId = IdHelper.safeIdToString(user['_id']);
                               return ListTile(
                                 leading: const CircleAvatar(child: Icon(Icons.person)),
                                 title: Text(user['username'] ?? '', style: const TextStyle(color: AppThemeDark.textPrimary)),
                                 trailing: IconButton(
                                   icon: const Icon(Icons.add_circle, color: AppThemeDark.successGreen),
                                   onPressed: () => _addAdmin(userId),
                                 ),
                               );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: _loadingAdmins 
                     ? const Center(child: CircularProgressIndicator(color: AppThemeDark.primaryIndigo)) 
                     : ListView.builder(
                         padding: const EdgeInsets.all(16),
                         itemCount: _admins.length,
                         itemBuilder: (context, index) {
                           final admin = _admins[index];
                           final isOwner = admin['isOwner'] == true;
                           final userId = IdHelper.safeIdToString(admin['_id']);
                           
                           return Card(
                             color: AppThemeDark.surfaceCard,
                             margin: const EdgeInsets.only(bottom: 8),
                             child: ListTile(
                               leading: CircleAvatar(
                                 backgroundColor: AppThemeDark.primaryIndigo.withOpacity(0.2),
                                 child: const Icon(Icons.manage_accounts, color: AppThemeDark.primaryIndigo),
                               ),
                               title: Text(admin['username'] ?? 'مستخدم', style: const TextStyle(color: AppThemeDark.textPrimary)),
                               subtitle: Text(isOwner ? 'المالك' : 'مسؤول', style: const TextStyle(color: AppThemeDark.textSecondary)),
                               trailing: !isOwner 
                                 ? IconButton(
                                     icon: const Icon(Icons.remove_circle_outline, color: AppThemeDark.dangerRed),
                                     onPressed: () => _removeAdmin(userId),
                                   )
                                 : null,
                             ),
                           );
                         },
                     ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _adminSearchController.dispose();
    super.dispose();
  }
}
