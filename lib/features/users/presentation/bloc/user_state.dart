import 'package:equatable/equatable.dart';

import '../../domain/entities/user.dart';

/// `loading` -> first page in flight. `loadingMore` -> a next-page fetch is
/// in flight while page 1..N are already shown. `success`/`failure` ->
/// outcome of the last call.
enum UserStatus { initial, loading, loadingMore, success, failure }

class UserState extends Equatable {
  final UserStatus status;
  final List<User> users;
  final int page;
  final bool hasMore;
  final String? errorMessage;

  const UserState({
    this.status = UserStatus.initial,
    this.users = const [],
    this.page = 0,
    this.hasMore = true,
    this.errorMessage,
  });

  /// `errorMessage` is intentionally *not* defaulted to `this.errorMessage`
  /// — every `copyWith` call clears it unless explicitly passed, so a stale
  /// error can't linger into an unrelated later state.
  UserState copyWith({
    UserStatus? status,
    List<User>? users,
    int? page,
    bool? hasMore,
    String? errorMessage,
  }) {
    return UserState(
      status: status ?? this.status,
      users: users ?? this.users,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, users, page, hasMore, errorMessage];
}
