import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String baseUrl = 'http://localhost:8000/api';
  static const String tokenKey = 'auth_token';
  static const String roleKey = 'user_role';
  static const String userKey = 'user_data';
  static const String userIdKey = 'user_id';
  static const String userNameKey = 'user_name';
  static const String userEmailKey = 'user_email';
  
  // Supported roles
  static const String bendaharaRole = 'bendahara';
  static const String pimpinanRole = 'pimpinan';
  static const String anggotaRole = 'anggota';

  /// Login with email and password
  /// Returns user data on success, throws exception on failure
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final token = responseData['token'];
        final user = responseData['user'];
        final role = user['role'] ?? 'anggota';

        // Save token, role, and user data to SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(tokenKey, token);
        await prefs.setString(roleKey, role);
        await prefs.setInt(userIdKey, user['id'] ?? 0);
        await prefs.setString(userNameKey, user['name'] ?? '');
        await prefs.setString(userEmailKey, user['email'] ?? '');
        await prefs.setString(userKey, jsonEncode(user));

        return {
          'success': true,
          'token': token,
          'user': user,
          'role': role,
        };
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Login failed');
      }
    } catch (e) {
      throw Exception('Login error: $e');
    }
  }

  /// Get stored token from SharedPreferences
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenKey);
  }

  /// Get stored role from SharedPreferences
  Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(roleKey);
  }

  /// Get stored user data from SharedPreferences
  Future<Map<String, dynamic>?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(userKey);
    if (userJson != null) {
      return jsonDecode(userJson);
    }
    return null;
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// Logout user (delete stored data)
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(tokenKey);
    await prefs.remove(roleKey);
    await prefs.remove(userKey);
    await prefs.remove(userIdKey);
    await prefs.remove(userNameKey);
    await prefs.remove(userEmailKey);
  }

  /// Get current user ID
  Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(userIdKey);
  }

  /// Get current user name
  Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(userNameKey);
  }

  /// Get current user email
  Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(userEmailKey);
  }

  /// Check if user is bendahara (treasurer)
  Future<bool> isBendahara() async {
    final role = await getRole();
    return role == bendaharaRole;
  }

  /// Check if user is pimpinan (leader)
  Future<bool> isPimpinan() async {
    final role = await getRole();
    return role == pimpinanRole;
  }

  /// Check if user is anggota (member)
  Future<bool> isAnggota() async {
    final role = await getRole();
    return role == anggotaRole;
  }

  /// Check if user has admin privileges (bendahara or pimpinan)
  Future<bool> hasAdminPrivileges() async {
    final role = await getRole();
    return role == bendaharaRole || role == pimpinanRole;
  }
}
