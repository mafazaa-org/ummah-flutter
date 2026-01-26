import 'package:flutter/foundation.dart';
import 'api_service.dart';

class AuthService extends ChangeNotifier {
  String? _token;
  String? _refreshToken;
  Map<String, dynamic>? _user;
  bool _isGuest = false;

  String? get token => _token;
  String? get refreshToken => _refreshToken;
  Map<String, dynamic>? get user => _user;
  bool get isAuthenticated => _token != null;
  bool get isGuest => _isGuest;
  bool get isGuestOrAuthenticated => isAuthenticated || isGuest;

  // Ensure _id and id are always set (backend might send userId only)
  void _normalizeUserIds() {
    if (_user == null) return;
    // If _id missing but userId exists
    if (_user!['_id'] == null && _user!['userId'] != null) {
      _user!['_id'] = _user!['userId'];
    }
    // If _id still missing but id exists
    if (_user!['_id'] == null && _user!['id'] != null) {
      _user!['_id'] = _user!['id'];
    }
    // Ensure id mirrors _id
    if (_user!['id'] == null && _user!['_id'] != null) {
      _user!['id'] = _user!['_id'];
    }
  }

  // تسجيل الدخول
  Future<bool> login(String authCode) async {
    try {
      // Trim auth code to remove any whitespace
      final trimmedCode = authCode.trim();

      if (trimmedCode.isEmpty) {
        print('Login error: Auth code is empty');
        return false;
      }

      if (trimmedCode.length != 70) {
        print('Login error: Auth code must be exactly 70 characters');
        return false;
      }

      final response = await ApiService.post('/auth/login', {
        'authCode': trimmedCode,
      });

      // Handle response wrapped in 'data' or direct
      final responseData = response.containsKey('data') ? response['data'] : response;
      _token = responseData['access_token'];
      _refreshToken = responseData['refresh_token'];
      _user = responseData['user'];

      _normalizeUserIds();

      if (_token != null) {
        await ApiService.saveToken(_token!);
        if (_refreshToken != null) {
          await ApiService.saveRefreshToken(_refreshToken!);
        }
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print('Login error: $e');
      // ... (error handling remains)
      return false;
    }
  }

  // التسجيل
  Future<Map<String, dynamic>?> register({
    required String username,
    String? firstName,
    String? lastName,
  }) async {
    try {
      final response = await ApiService.post('/auth/register', {
        'username': username,
        if (firstName != null && firstName.isNotEmpty) 'firstName': firstName,
        if (lastName != null && lastName.isNotEmpty) 'lastName': lastName,
      });

      // Handle response wrapped in 'data' or direct
      final responseData = response.containsKey('data') ? response['data'] : response;
      _token = responseData['access_token'];
      _refreshToken = responseData['refresh_token'];
      _user = responseData['user'];

      // Store the auth code in user data
      String? authCode;
      if (_user != null && responseData.containsKey('authCode')) {
        authCode = responseData['authCode'];
        _user!['authCode'] = authCode;
      }

      _normalizeUserIds();

      if (_token != null) {
        await ApiService.saveToken(_token!);
        if (_refreshToken != null) {
          await ApiService.saveRefreshToken(_refreshToken!);
        }
        notifyListeners();
        return {
          'success': true,
          'authCode': authCode,
        };
      }
      return null;
    } catch (e) {
      print('Register error: $e');
      return null;
    }
  }

  // تسجيل الخروج
  Future<void> logout() async {
    _token = null;
    _user = null;
    _isGuest = false;
    await ApiService.deleteToken();
    notifyListeners();
  }

  // وضع الضيف
  void enableGuestMode() {
    _isGuest = true;
    _token = null;
    _user = null;
    notifyListeners();
  }

  // التحقق من إمكانية التفاعل (للضيوف والمستخدمين المسجلين)
  bool canInteract() {
    return isAuthenticated;
  }

  // تحميل Token من التخزين المحلي
  Future<void> loadToken() async {
    _token = await ApiService.getToken();
    if (_token != null) {
      // تحميل بيانات المستخدم
      try {
        final response = await ApiService.get('/auth/profile');
        
        // Handle response wrapped in 'data' or direct
        _user = response.containsKey('data') ? response['data'] : response;

        _normalizeUserIds();
      } catch (e) {
        print('Load token error: $e');
        _token = null;
        await ApiService.deleteToken();
      }
    }
    notifyListeners();
  }

  // تحميل البيانات من التخزين المحلي عند بدء التطبيق
  Future<void> loadFromStorage() async {
    _token = await ApiService.getToken();
    _refreshToken = await ApiService.getRefreshToken();

    // إذا كان لدينا refresh token، حاول تجديده للحصول على access token جديد
    if (_refreshToken != null && _token == null) {
      try {
        await ApiService.refreshToken(_refreshToken!);
        _token = await ApiService.getToken();
        _refreshToken = await ApiService.getRefreshToken();
      } catch (e) {
        print('Failed to refresh token on startup: $e');
        // Clear invalid tokens
        await ApiService.deleteToken();
        _token = null;
        _refreshToken = null;
      }
    }

    notifyListeners();
  }
}
