import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../domain/user_model.dart';

class AuthLocalDataSource {
  static const String _userKey = 'current_user';
  static const String _tokenKey = 'auth_token';

  final FlutterSecureStorage storage;

  const AuthLocalDataSource({required this.storage});

  Future<void> saveUser(User user) async {
    try {
      await storage.write(key: _userKey, value: jsonEncode(user.toJson()));
      await storage.write(key: _tokenKey, value: user.token);
    } catch (e) {
      throw Exception('Failed to save user: $e');
    }
  }

  Future<User?> getUser() async {
    try {
      final userString = await storage.read(key: _userKey);
      if (userString != null) {
        final userJson = jsonDecode(userString);
        return User.fromJson(userJson);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<String?> getToken() async {
    try {
      return await storage.read(key: _tokenKey);
    } catch (e) {
      return null;
    }
  }

  Future<bool> isLoggedIn() async {
    try {
      final token = await getToken();
      final user = await getUser();
      return token != null && user != null;
    } catch (e) {
      return false;
    }
  }

  Future<void> clearUser() async {
    try {
      await storage.delete(key: _userKey);
      await storage.delete(key: _tokenKey);
    } catch (e) {
      throw Exception('Failed to clear user: $e');
    }
  }
}
