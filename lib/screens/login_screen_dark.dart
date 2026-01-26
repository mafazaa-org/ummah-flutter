import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../theme/app_theme_dark.dart';
import '../constants/figma_style.dart';
import 'main_screen_dark.dart';
import 'register_screen_dark.dart';

/// Login Screen - Dark Edition
class LoginScreenDark extends StatefulWidget {
  const LoginScreenDark({Key? key}) : super(key: key);

  @override
  State<LoginScreenDark> createState() => _LoginScreenDarkState();
}

class _LoginScreenDarkState extends State<LoginScreenDark> {
  final _formKey = GlobalKey<FormState>();
  final _authCodeController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _authCodeController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final success = await authService.login(_authCodeController.text);

      if (!mounted) return;

      if (success) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MainScreenDark()),
        );
      } else {
        setState(() {
          _errorMessage = 'فشل تسجيل الدخول. يرجى التحقق من رمز المصادقة.';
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

                    const SizedBox(height: 48),

                    // Auth Code Input
                    TextFormField(
                      controller: _authCodeController,
                      decoration: InputDecoration(
                        labelText: 'رمز المصادقة',
                        hintText: 'أدخل رمز المصادقة (70 حرف)',
                        prefixIcon: const Icon(Icons.lock_outline),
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
                      maxLength: 70,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'يرجى إدخال رمز المصادقة';
                        }
                        if (value.trim().length != 70) {
                          return 'يجب أن يكون رمز المصادقة 70 حرفاً بالضبط';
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

                    // Login Button
                    Container(
                      decoration: BoxDecoration(
                        gradient: AppThemeDark.primaryGradient,
                        borderRadius: BorderRadius.circular(AppThemeDark.radiusLarge),
                        boxShadow: AppThemeDark.floatingButtonShadow,
                      ),
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleLogin,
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
                                'تسجيل الدخول',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Create Account Button
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const RegisterScreenDark()),
                        );
                      },
                      child: const Text(
                        'إنشاء حساب جديد',
                        style: TextStyle(
                          color: AppThemeDark.primaryIndigo,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Help Text
                    Text(
                      'رمز المصادقة هو رمز مكون من 70 حرف يتم الحصول عليه من النظام',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppThemeDark.textSecondary.withOpacity(0.7),
                        fontSize: 12,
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

