import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiService {
  // غيّر هذا إلى رابط الباك إند الخاص بك
  // للويب: http://localhost:3000/api
  // للأندرويد Emulator: http://10.0.2.2:3000/api
  // للاي فون Simulator: http://localhost:3000/api
  // للأجهزة الحقيقية: استخدم IP الكمبيوتر على الشبكة
  // أو استخدم ملف .env وأضف BASE_URL=your_url
  static String get baseUrl {
    // Try to get baseUrl from .env file first
    final envBaseUrl = dotenv.env['BASE_URL'];
    if (envBaseUrl != null && envBaseUrl.isNotEmpty) {
      return envBaseUrl;
    }

    // Fallback to default values if .env doesn't exist or BASE_URL is not set
    if (kIsWeb) {
      return 'http://localhost:3000/api';
    }
    return 'http://192.168.1.15:3000/api';
  }
  
  // الحصول على Token من التخزين المحلي
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    // Check for new key first, then fallback to old key for compatibility
    String? token = prefs.getString('auth_token');
    if (token == null) {
      token = prefs.getString('token');
      // Migrate old token to new key
      if (token != null) {
        await prefs.setString('auth_token', token);
        await prefs.remove('token');
      }
    }
    return token;
  }

  // حفظ Token في التخزين المحلي
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  // الحصول على Refresh Token
  static Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('refresh_token');
  }

  // حفظ Refresh Token
  static Future<void> saveRefreshToken(String refreshToken) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('refresh_token', refreshToken);
  }

  // حذف Token و Refresh Token
  static Future<void> deleteToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('refresh_token');
  }

  // إرسال طلب GET
  static Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final token = await getToken();
      final response = await http.get(
        Uri.parse('$baseUrl$endpoint'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return _normalizeIds(data);
      } else if (response.statusCode == 401) {
        // Token expired, try to refresh only if we have a token
        final currentToken = await getToken();
        if (currentToken != null) {
          // User was authenticated, try to refresh
          try {
            final refreshToken = await getRefreshToken();
            if (refreshToken != null) {
              await ApiService.refreshToken(refreshToken);
              // Retry the request with new token
              final newToken = await getToken();
              final retryResponse = await http.get(
                Uri.parse('$baseUrl$endpoint'),
                headers: {
                  'Content-Type': 'application/json',
                  if (newToken != null) 'Authorization': 'Bearer $newToken',
                },
              );
              if (retryResponse.statusCode == 200) {
                final data = json.decode(retryResponse.body);
                return _normalizeIds(data);
              }
            }
          } catch (e) {
            print('Token refresh failed: $e');
          }
          throw Exception('انتهت صلاحية الجلسة، يرجى تسجيل الدخول مرة أخرى');
        } else {
          // Guest user, 401 is expected for some endpoints, just throw the error without session message
          final errorBody = response.body.isNotEmpty 
              ? json.decode(response.body) 
              : {};
          throw Exception(errorBody['message'] ?? 'HTTP Error: ${response.statusCode}');
        }
      } else {
        throw Exception('HTTP Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // تجديد التوكن
  static Future<Map<String, dynamic>> refreshToken(String refreshToken) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/refresh'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refreshToken': refreshToken}),
      );

      if (response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        final data = responseData.containsKey('data') ? responseData['data'] : responseData;

        // Save new tokens
        if (data['access_token'] != null) {
          await saveToken(data['access_token']);
        }
        if (data['refresh_token'] != null) {
          await saveRefreshToken(data['refresh_token']);
        }

        return data;
      } else {
        throw Exception('فشل في تجديد التوكن: ${response.statusCode}');
      }
    } catch (e) {
      print('Refresh token error: $e');
      throw Exception('فشل في تجديد الجلسة: $e');
    }
  }

  // إرسال طلب POST
  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final token = await getToken();
      final response = await http.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: json.encode(body),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        return _normalizeIds(data);
      } else {
        final errorBody = json.decode(response.body);
        throw Exception(errorBody['message'] ?? 'Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // إرسال طلب PATCH
  static Future<Map<String, dynamic>> patch(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final token = await getToken();
      final response = await http.patch(
        Uri.parse('$baseUrl$endpoint'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: json.encode(body),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = json.decode(response.body);
        return _normalizeIds(data);
      } else {
        final errorBody = json.decode(response.body);
        throw Exception(errorBody['message'] ?? 'Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // تحويل جميع _id إلى String
  static dynamic _normalizeIds(dynamic data) {
    if (data == null) return null;
    
    if (data is Map) {
      final Map<String, dynamic> normalized = {};
      data.forEach((key, value) {
        if (key == '_id' || key == 'id') {
          normalized[key] = _convertIdToString(value);
        } else {
          normalized[key] = _normalizeIds(value);
        }
      });
      return normalized;
    } else if (data is List) {
      return data.map((item) => _normalizeIds(item)).toList();
    }
    return data;
  }

  static String _convertIdToString(dynamic id) {
    if (id == null) return '';
    if (id is String) return id;
    if (id is int) return id.toString();
    if (id is Map) {
      if (id.containsKey('\$oid')) {
        return id['\$oid'].toString();
      }
      if (id.containsKey('_id')) {
        return _convertIdToString(id['_id']);
      }
      if (id.containsKey('id')) {
        return _convertIdToString(id['id']);
      }
    }
    try {
      return id.toString();
    } catch (e) {
      return '';
    }
  }

  // إرسال طلب DELETE
  static Future<void> delete(String endpoint) async {
    try {
      final token = await getToken();
      final response = await http.delete(
        Uri.parse('$baseUrl$endpoint'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        final errorBody = response.body.isNotEmpty 
            ? json.decode(response.body) 
            : {};
        throw Exception(errorBody['message'] ?? 'Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}
