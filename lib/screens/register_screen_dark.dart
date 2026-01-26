import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../theme/app_theme_dark.dart';
import '../constants/figma_style.dart';
import 'login_screen_dark.dart';
import 'main_screen_dark.dart';

/// Register Screen - Dark Edition
class RegisterScreenDark extends StatefulWidget {
  const RegisterScreenDark({Key? key}) : super(key: key);

  @override
  State<RegisterScreenDark> createState() => _RegisterScreenDarkState();
}

class _RegisterScreenDarkState extends State<RegisterScreenDark> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _usernameController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final result = await authService.register(
        username: _usernameController.text,
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
      );

      if (!mounted) return;

      if (result != null && result['success'] == true) {
        final authCode = result['authCode'] as String?;
        
        // Show auth code dialog
        if (authCode != null) {
          _showAuthCodeDialog(authCode);
        } else {
          // If no auth code, just show success message
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم إنشاء الحساب بنجاح! يرجى تسجيل الدخول'),
              backgroundColor: AppThemeDark.successGreen,
            ),
          );
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const LoginScreenDark()),
          );
        }
      } else {
        setState(() {
          _errorMessage = 'فشل في إنشاء الحساب. يرجى المحاولة مرة أخرى.';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'حدث خطأ: $e';
        _isLoading = false;
      });
    }
  }

  void _showAuthCodeDialog(String authCode) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: AppThemeDark.surfaceCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppThemeDark.radiusLarge),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 500),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'تم إنشاء الحساب بنجاح!',
                  style: TextStyle(
                    color: AppThemeDark.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'احفظ رمز المصادقة التالي لتسجيل الدخول:',
                  style: TextStyle(
                    color: AppThemeDark.textSecondary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppThemeDark.backgroundMain,
                    borderRadius: BorderRadius.circular(AppThemeDark.radiusMedium),
                    border: Border.all(color: AppThemeDark.borderColor),
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SelectableText(
                      authCode,
                      style: const TextStyle(
                        color: AppThemeDark.textPrimary,
                        fontSize: 14,
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: authCode));
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('تم نسخ الرمز!'),
                                duration: Duration(seconds: 2),
                                backgroundColor: AppThemeDark.successGreen,
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.copy, size: 18),
                        label: const Text('نسخ الرمز'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppThemeDark.primaryIndigo,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(builder: (_) => const LoginScreenDark()),
                          );
                        },
                        child: const Text(
                          'تم، الانتقال لتسجيل الدخول',
                          style: TextStyle(
                            color: AppThemeDark.primaryIndigo,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: FigmaStyle.backgroundGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // App Name
                    const Text(
                      'أمة واحدة',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppThemeDark.textPrimary,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'إنشاء حساب جديد',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppThemeDark.textSecondary,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 48),

                    // First Name Input
                    TextFormField(
                      controller: _firstNameController,
                      decoration: InputDecoration(
                        labelText: 'الاسم الأول',
                        hintText: 'أدخل اسمك الأول',
                        prefixIcon: const Icon(Icons.person_outline),
                        filled: true,
                        fillColor: AppThemeDark.surfaceCard,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppThemeDark.radiusLarge),
                          borderSide: const BorderSide(color: AppThemeDark.borderColor),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppThemeDark.radiusLarge),
                          borderSide: const BorderSide(color: AppThemeDark.borderColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppThemeDark.radiusLarge),
                          borderSide: const BorderSide(
                            color: AppThemeDark.primaryIndigo,
                            width: 2,
                          ),
                        ),
                        labelStyle: const TextStyle(
                          color: AppThemeDark.textSecondary,
                        ),
                        hintStyle: const TextStyle(
                          color: AppThemeDark.textSecondary,
                        ),
                      ),
                      style: const TextStyle(
                        color: AppThemeDark.textPrimary,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'يرجى إدخال الاسم الأول';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // Last Name Input
                    TextFormField(
                      controller: _lastNameController,
                      decoration: InputDecoration(
                        labelText: 'اسم العائلة',
                        hintText: 'أدخل اسم العائلة',
                        prefixIcon: const Icon(Icons.person_outline),
                        filled: true,
                        fillColor: AppThemeDark.surfaceCard,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppThemeDark.radiusLarge),
                          borderSide: const BorderSide(color: AppThemeDark.borderColor),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppThemeDark.radiusLarge),
                          borderSide: const BorderSide(color: AppThemeDark.borderColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppThemeDark.radiusLarge),
                          borderSide: const BorderSide(
                            color: AppThemeDark.primaryIndigo,
                            width: 2,
                          ),
                        ),
                        labelStyle: const TextStyle(
                          color: AppThemeDark.textSecondary,
                        ),
                        hintStyle: const TextStyle(
                          color: AppThemeDark.textSecondary,
                        ),
                      ),
                      style: const TextStyle(
                        color: AppThemeDark.textPrimary,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'يرجى إدخال اسم العائلة';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // Username Input
                    TextFormField(
                      controller: _usernameController,
                      decoration: InputDecoration(
                        labelText: 'اسم المستخدم',
                        hintText: 'اختر اسم مستخدم فريد',
                        prefixIcon: const Icon(Icons.account_circle_outlined),
                        filled: true,
                        fillColor: AppThemeDark.surfaceCard,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppThemeDark.radiusLarge),
                          borderSide: const BorderSide(color: AppThemeDark.borderColor),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppThemeDark.radiusLarge),
                          borderSide: const BorderSide(color: AppThemeDark.borderColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppThemeDark.radiusLarge),
                          borderSide: const BorderSide(
                            color: AppThemeDark.primaryIndigo,
                            width: 2,
                          ),
                        ),
                        labelStyle: const TextStyle(
                          color: AppThemeDark.textSecondary,
                        ),
                        hintStyle: const TextStyle(
                          color: AppThemeDark.textSecondary,
                        ),
                      ),
                      style: const TextStyle(
                        color: AppThemeDark.textPrimary,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'يرجى إدخال اسم المستخدم';
                        }
                        if (value.length < 3) {
                          return 'يجب أن يكون اسم المستخدم 3 أحرف على الأقل';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 24),

                    // Error Message
                    if (_errorMessage != null)
                      Container(
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: AppThemeDark.dangerRed.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(AppThemeDark.radiusMedium),
                          border: Border.all(
                            color: AppThemeDark.dangerRed.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: AppThemeDark.dangerRed,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: const TextStyle(
                                  color: AppThemeDark.dangerRed,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Register Button
                    Container(
                      decoration: BoxDecoration(
                        gradient: AppThemeDark.primaryGradient,
                        borderRadius: BorderRadius.circular(AppThemeDark.radiusLarge),
                        boxShadow: AppThemeDark.floatingButtonShadow,
                      ),
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleRegister,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppThemeDark.radiusLarge),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : const Text(
                                'إنشاء الحساب',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Back to Login Button
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (_) => const LoginScreenDark()),
                        );
                      },
                      child: const Text(
                        'لديك حساب بالفعل؟ تسجيل الدخول',
                        style: TextStyle(
                          color: AppThemeDark.primaryIndigo,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}