import 'dart:convert';
import 'package:http/http.dart' as http;
import '../domain/user_model.dart';

class AuthRemoteDataSource {
  static const String baseUrl = 'https://reqres.in/api';

  final http.Client client;

  AuthRemoteDataSource({required this.client});

  Future<User> login(String email, String password) async {
    try {
      // Using ReqRes API for mock authentication
      final response = await client.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Since ReqRes doesn't return user details in login,
        // we'll fetch user details separately
        final userResponse = await client.get(
          Uri.parse('$baseUrl/users/2'), // Using user ID 2 as default
        );

        if (userResponse.statusCode == 200) {
          final userData = jsonDecode(userResponse.body)['data'];

          return User(
            id: userData['id'],
            email: userData['email'],
            firstName: userData['first_name'],
            lastName: userData['last_name'],
            avatar: userData['avatar'],
            token: data['token'], // Token from login response
          );
        }
      }

      throw Exception('Login failed: ${response.body}');
    } catch (e) {
      // For demo purposes, if ReqRes fails, use hardcoded credentials
      if (email == 'eve.holt@reqres.in' && password == 'cityslicka') {
        return const User(
          id: 2,
          email: 'eve.holt@reqres.in',
          firstName: 'Eve',
          lastName: 'Holt',
          avatar: 'https://reqres.in/img/faces/4-image.jpg',
          token: 'QpwL5tke4Pnpja7X4',
        );
      }

      // Alternative hardcoded user for testing
      if (email == 'test@example.com' && password == 'password') {
        return const User(
          id: 1,
          email: 'test@example.com',
          firstName: 'Test',
          lastName: 'User',
          avatar: 'https://reqres.in/img/faces/1-image.jpg',
          token: 'test-token-123',
        );
      }

      throw Exception('Invalid credentials');
    }
  }
}
