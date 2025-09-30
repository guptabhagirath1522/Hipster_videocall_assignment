import '../domain/user_list_model.dart';
import '../domain/user_list_repository.dart';
import 'user_list_local_data_source.dart';
import 'user_list_remote_data_source.dart';

class UserListRepositoryImpl implements UserListRepository {
  final UserListRemoteDataSource remoteDataSource;
  final UserListLocalDataSource localDataSource;

  UserListRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<UserListResponse> getUsers({int page = 1}) async {
    try {
      // Try to fetch from remote
      final response = await remoteDataSource.getUsers(page: page);

      // Cache the users for offline access
      if (response.data.isNotEmpty) {
        await localDataSource.cacheUsers(response.data);
      }

      return response;
    } catch (e) {
      // If remote fails, try to get cached users
      final cachedUsers = await localDataSource.getCachedUsers();
      if (cachedUsers.isNotEmpty) {
        return UserListResponse(
          page: 1,
          perPage: cachedUsers.length,
          total: cachedUsers.length,
          totalPages: 1,
          data: cachedUsers,
        );
      }

      throw Exception('Failed to fetch users: $e');
    }
  }

  @override
  Future<List<UserListItem>> getCachedUsers() async {
    try {
      return await localDataSource.getCachedUsers();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<void> cacheUsers(List<UserListItem> users) async {
    try {
      await localDataSource.cacheUsers(users);
    } catch (e) {
      throw Exception('Failed to cache users: $e');
    }
  }

  @override
  Future<void> clearCache() async {
    try {
      await localDataSource.clearCache();
    } catch (e) {
      throw Exception('Failed to clear cache: $e');
    }
  }
}
