import '../domain/auth_repository.dart';
import '../domain/user_model.dart';
import 'auth_local_data_source.dart';
import 'auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<User> login(String email, String password) async {
    try {
      final user = await remoteDataSource.login(email, password);
      await localDataSource.saveUser(user);
      return user;
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await localDataSource.clearUser();
    } catch (e) {
      throw Exception('Logout failed: $e');
    }
  }

  @override
  Future<User?> getCurrentUser() async {
    try {
      return await localDataSource.getUser();
    } catch (e) {
      return null;
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    try {
      return await localDataSource.isLoggedIn();
    } catch (e) {
      return false;
    }
  }

  @override
  Future<void> saveUser(User user) async {
    try {
      await localDataSource.saveUser(user);
    } catch (e) {
      throw Exception('Failed to save user: $e');
    }
  }

  @override
  Future<void> clearUser() async {
    try {
      await localDataSource.clearUser();
    } catch (e) {
      throw Exception('Failed to clear user: $e');
    }
  }
}
