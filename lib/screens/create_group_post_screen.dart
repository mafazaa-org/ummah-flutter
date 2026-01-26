import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../theme/app_theme_dark.dart';
import '../components/custom_text_field.dart';

class CreateGroupPostScreen extends StatefulWidget {
  final String groupId;
  final String groupName;

  const CreateGroupPostScreen({
    super.key,
    required this.groupId,
    required this.groupName,
  });

  @override
  State<CreateGroupPostScreen> createState() => _CreateGroupPostScreenState();
}

class _CreateGroupPostScreenState extends State<CreateGroupPostScreen> {
  final TextEditingController _contentController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  bool _isPosting = false;
  List<XFile> _selectedFiles = [];

  Future<void> _pickImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage(
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      setState(() {
        _selectedFiles.addAll(images);
        if (_selectedFiles.length > 10) {
          _selectedFiles = _selectedFiles.sublist(0, 10);
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في اختيار الصور: $e')),
        );
      }
    }
  }

  Future<void> _pickVideo() async {
    try {
      final XFile? video = await _picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(minutes: 5),
      );
      if (video != null) {
        setState(() {
          _selectedFiles.add(video);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في اختيار الفيديو: $e')),
        );
      }
    }
  }

  void _removeFile(int index) {
    setState(() {
      _selectedFiles.removeAt(index);
    });
  }

  Future<void> _createPost() async {
    if (_contentController.text.trim().isEmpty && _selectedFiles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى كتابة شيء ما أو إضافة صورة/فيديو')),
      );
      return;
    }

    setState(() => _isPosting = true);

    try {
      List<String> uploadedUrls = [];

      // Upload files if any
      if (_selectedFiles.isNotEmpty) {
        final authService = Provider.of<AuthService>(context, listen: false);
        final token = authService.token;

        final dio = Dio();
        final formData = FormData.fromMap({
          'files': await Future.wait(
            _selectedFiles.map((file) async {
              return await MultipartFile.fromFile(
                file.path,
                filename: file.name,
              );
            }),
          ),
        });

        final uploadResponse = await dio.post(
          'http://192.168.1.15:3000/api/posts/upload',
          data: formData,
          options: Options(
            headers: {
              'Authorization': 'Bearer $token',
            },
          ),
        );

        if (uploadResponse.data['files'] != null) {
          uploadedUrls = (uploadResponse.data['files'] as List)
              .map((f) {
                final baseUrl = kIsWeb ? 'http://localhost:3000' : 'http://192.168.1.15:3000';
                return '$baseUrl${f['url']}' as String;
              })
              .toList();
        }
      }

      // Create post
      await ApiService.post('/posts', {
        'content': _contentController.text.trim(),
        'group': widget.groupId,
        'images': uploadedUrls,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ تم نشر المنشور بنجاح'),
            backgroundColor: AppThemeDark.successGreen,
          ),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      setState(() => _isPosting = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في النشر: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeDark.backgroundMain,
      appBar: AppBar(
        backgroundColor: AppThemeDark.surfaceCard,
        elevation: 0,
        title: Text(
          'نشر في ${widget.groupName}',
          style: const TextStyle(
            color: AppThemeDark.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppThemeDark.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            child: ElevatedButton(
              onPressed: _isPosting ? null : _createPost,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppThemeDark.primaryIndigo,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                elevation: 0,
              ),
              child: _isPosting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('نشر'),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _contentController,
              maxLines: null,
              autofocus: true,
              style: const TextStyle(
                color: AppThemeDark.textPrimary,
                fontSize: 16,
              ),
              decoration: const InputDecoration(
                hintText: 'ماذا تريد أن تقول؟',
                hintStyle: TextStyle(color: AppThemeDark.textSecondary),
                border: InputBorder.none,
              ),
            ),
            const SizedBox(height: 16),
            
            // Media buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickImages,
                    icon: const Icon(Icons.image, color: AppThemeDark.primaryIndigo),
                    label: const Text('صور', style: TextStyle(color: AppThemeDark.textPrimary)),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: const BorderSide(color: AppThemeDark.borderColor),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickVideo,
                    icon: const Icon(Icons.videocam, color: AppThemeDark.primaryIndigo),
                    label: const Text('فيديو', style: TextStyle(color: AppThemeDark.textPrimary)),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: const BorderSide(color: AppThemeDark.borderColor),
                    ),
                  ),
                ),
              ],
            ),
            
            // Selected files preview
            if (_selectedFiles.isNotEmpty) ...[
              const SizedBox(height: 16),
              SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _selectedFiles.length,
                  itemBuilder: (context, index) {
                    final file = _selectedFiles[index];
                    final isVideo = file.path.toLowerCase().endsWith('.mp4') ||
                                   file.path.toLowerCase().endsWith('.mov') ||
                                   file.path.toLowerCase().endsWith('.avi');
                    
                    return Container(
                      margin: const EdgeInsets.only(right: 8),
                      width: 100,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppThemeDark.borderColor),
                      ),
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: isVideo
                                ? Container(
                                    color: AppThemeDark.surfaceCard,
                                    child: const Center(
                                      child: Icon(Icons.play_circle_outline, 
                                        size: 40, 
                                        color: AppThemeDark.primaryIndigo),
                                    ),
                                  )
                                : Image.file(
                                    File(file.path),
                                    width: 100,
                                    height: 100,
                                    fit: BoxFit.cover,
                                  ),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: IconButton(
                              icon: const Icon(Icons.close, size: 20),
                              color: AppThemeDark.dangerRed,
                              onPressed: () => _removeFile(index),
                              style: IconButton.styleFrom(
                                backgroundColor: AppThemeDark.surfaceCard,
                                padding: const EdgeInsets.all(4),
                                minimumSize: const Size(24, 24),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }
}
