import 'user_list_model.dart';

abstract class UserListRepository {
  Future<UserListResponse> getUsers({int page = 1});
  Future<List<UserListItem>> getCachedUsers();
  Future<void> cacheUsers(List<UserListItem> users);
  Future<void> clearCache();
}
