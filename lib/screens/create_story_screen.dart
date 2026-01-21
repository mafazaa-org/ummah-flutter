import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CreateStoryScreen extends StatefulWidget {
  const CreateStoryScreen({super.key});

  @override
  State<CreateStoryScreen> createState() => _CreateStoryScreenState();
}

class _CreateStoryScreenState extends State<CreateStoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _mediaUrlController = TextEditingController();
  final _captionController = TextEditingController();
  String _mediaType = 'image';
  bool _isLoading = false;

  @override
  void dispose() {
    _mediaUrlController.dispose();
    _captionController.dispose();
    super.dispose();
  }

  Future<void> _createStory() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await ApiService.post('/stories', {
        'mediaUrl': _mediaUrlController.text.trim(),
        'mediaType': _mediaType,
        if (_captionController.text.trim().isNotEmpty)
          'caption': _captionController.text.trim(),
      });

      if (!mounted) return;

      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم إنشاء الستوري بنجاح'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إنشاء ستوري'),
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(),
            )
          else
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: _createStory,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                value: _mediaType,
                decoration: const InputDecoration(
                  labelText: 'نوع الميديا',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'image', child: Text('صورة')),
                  DropdownMenuItem(value: 'video', child: Text('فيديو')),
                ],
                onChanged: (value) {
                  setState(() => _mediaType = value ?? 'image');
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _mediaUrlController,
                decoration: const InputDecoration(
                  labelText: 'رابط الميديا (URL)',
                  hintText: 'https://example.com/image.jpg',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'أدخل رابط الميديا';
                  }
                  if (!value.startsWith('http://') &&
                      !value.startsWith('https://')) {
                    return 'الرابط يجب أن يبدأ بـ http:// أو https://';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _captionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'تعليق (اختياري)',
                  border: OutlineInputBorder(),
                ),
                maxLength: 500,
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _isLoading ? null : _createStory,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: const Text('نشر'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
