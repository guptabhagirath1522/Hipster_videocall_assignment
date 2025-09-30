import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../data/user_list_local_data_source.dart';
import '../data/user_list_remote_data_source.dart';
import '../data/user_list_repository_impl.dart';
import '../domain/user_list_model.dart';
import '../domain/user_list_repository.dart';

// Data source providers
final userListRemoteDataSourceProvider = Provider<UserListRemoteDataSource>((
  ref,
) {
  final client = http.Client();
  return UserListRemoteDataSource(client: client);
});

final userListLocalDataSourceProvider = Provider<UserListLocalDataSource>((
  ref,
) {
  return UserListLocalDataSource();
});

// Repository provider
final userListRepositoryProvider = Provider<UserListRepository>((ref) {
  final remoteDataSource = ref.watch(userListRemoteDataSourceProvider);
  final localDataSource = ref.watch(userListLocalDataSourceProvider);
  return UserListRepositoryImpl(
    remoteDataSource: remoteDataSource,
    localDataSource: localDataSource,
  );
});

// User list state
class UserListState {
  final List<UserListItem> users;
  final bool isLoading;
  final String? error;
  final bool isLoadingMore;
  final bool hasMore;
  final int currentPage;
  final bool isOffline;

  const UserListState({
    this.users = const [],
    this.isLoading = false,
    this.error,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.currentPage = 1,
    this.isOffline = false,
  });

  UserListState copyWith({
    List<UserListItem>? users,
    bool? isLoading,
    String? error,
    bool? isLoadingMore,
    bool? hasMore,
    int? currentPage,
    bool? isOffline,
  }) {
    return UserListState(
      users: users ?? this.users,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
      isOffline: isOffline ?? this.isOffline,
    );
  }
}

// User list notifier
class UserListNotifier extends StateNotifier<UserListState> {
  final UserListRepository _repository;

  UserListNotifier(this._repository) : super(const UserListState()) {
    loadUsers();
  }

  Future<void> loadUsers({bool forceRefresh = false}) async {
    if (state.isLoading && !forceRefresh) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _repository.getUsers(page: 1);
      state = state.copyWith(
        users: response.data,
        isLoading: false,
        currentPage: response.page,
        hasMore: response.page < response.totalPages,
        isOffline: false,
      );
    } catch (e) {
      // Try to load cached users
      final cachedUsers = await _repository.getCachedUsers();
      if (cachedUsers.isNotEmpty) {
        state = state.copyWith(
          users: cachedUsers,
          isLoading: false,
          isOffline: true,
          error: null,
        );
      } else {
        state = state.copyWith(isLoading: false, error: e.toString());
      }
    }
  }

  Future<void> loadMoreUsers() async {
    if (state.isLoadingMore || !state.hasMore || state.isOffline) return;

    state = state.copyWith(isLoadingMore: true);

    try {
      final response = await _repository.getUsers(page: state.currentPage + 1);

      final updatedUsers = [...state.users, ...response.data];

      state = state.copyWith(
        users: updatedUsers,
        isLoadingMore: false,
        currentPage: response.page,
        hasMore: response.page < response.totalPages,
      );
    } catch (e) {
      state = state.copyWith(isLoadingMore: false, error: e.toString());
    }
  }

  Future<void> refreshUsers() async {
    await loadUsers(forceRefresh: true);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

// User list provider
final userListProvider = StateNotifierProvider<UserListNotifier, UserListState>(
  (ref) {
    final repository = ref.watch(userListRepositoryProvider);
    return UserListNotifier(repository);
  },
);
