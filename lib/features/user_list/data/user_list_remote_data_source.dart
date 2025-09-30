import 'dart:convert';
import 'package:http/http.dart' as http;
import '../domain/user_list_model.dart';

class UserListRemoteDataSource {
  static const String baseUrl = 'https://reqres.in/api';

  final http.Client client;

  UserListRemoteDataSource({required this.client});

  Future<UserListResponse> getUsers({int page = 1}) async {
    try {
      final response = await client.get(
        Uri.parse('$baseUrl/users?page=$page'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return UserListResponse.fromJson(data);
      } else {
        throw Exception('Failed to fetch users: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}
