import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CreatePageScreen extends StatefulWidget {
  const CreatePageScreen({super.key});

  @override
  State<CreatePageScreen> createState() => _CreatePageScreenState();
}

class _CreatePageScreenState extends State<CreatePageScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _category = 'other';
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _createPage() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await ApiService.post('/pages', {
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'category': _category,
      });

      if (!mounted) return;

      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم إنشاء الصفحة بنجاح'),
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
        title: const Text('إنشاء صفحة'),
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            TextButton(
              onPressed: _createPage,
              child: const Text(
                'إنشاء',
                style: TextStyle(fontSize: 16),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'اسم الصفحة',
                  hintText: 'أدخل اسم الصفحة',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'الرجاء إدخال اسم الصفحة';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                maxLength: 500,
                decoration: const InputDecoration(
                  labelText: 'الوصف (اختياري)',
                  hintText: 'أدخل وصفاً للصفحة',
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'الفئة',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              RadioListTile<String>(
                title: const Text('أعمال'),
                subtitle: const Text('شركة أو مؤسسة'),
                value: 'business',
                groupValue: _category,
                onChanged: (value) {
                  setState(() => _category = value!);
                },
              ),
              RadioListTile<String>(
                title: const Text('مجتمع'),
                subtitle: const Text('مجتمع أو منظمة'),
                value: 'community',
                groupValue: _category,
                onChanged: (value) {
                  setState(() => _category = value!);
                },
              ),
              RadioListTile<String>(
                title: const Text('علامة تجارية'),
                subtitle: const Text('منتج أو خدمة'),
                value: 'brand',
                groupValue: _category,
                onChanged: (value) {
                  setState(() => _category = value!);
                },
              ),
              RadioListTile<String>(
                title: const Text('شخصية عامة'),
                subtitle: const Text('فنان، رياضي، إلخ'),
                value: 'public_figure',
                groupValue: _category,
                onChanged: (value) {
                  setState(() => _category = value!);
                },
              ),
              RadioListTile<String>(
                title: const Text('أخرى'),
                value: 'other',
                groupValue: _category,
                onChanged: (value) {
                  setState(() => _category = value!);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
