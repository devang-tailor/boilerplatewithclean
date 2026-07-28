import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/get_users.dart';
import 'user_event.dart';
import 'user_state.dart';

/// Feature's single Bloc: converts [UserEvent]s into [UserState]s by
/// delegating to [GetUsers]. Registered as a factory in
/// `core/di/injection_container.dart` and provided once, at the top of
/// `UsersPage`, via `BlocProvider`.
class UserBloc extends Bloc<UserEvent, UserState> {
  final GetUsers getUsers;

  UserBloc({required this.getUsers}) : super(const UserState()) {
    on<LoadUsers>(_onLoadUsers);
    on<LoadMoreUsers>(_onLoadMoreUsers);
  }

  Future<void> loadUsers() {
    final completer = Completer<void>();
    add(LoadUsers(completer: completer));
    return completer.future;
  }

  void loadMoreUsers() => add(const LoadMoreUsers());

  Future<void> _onLoadUsers(
      LoadUsers event, Emitter<UserState> emit) async {
    emit(state.copyWith(status: UserStatus.loading));
    final result = await getUsers(1);
    result.fold(
      (failure) => emit(state.copyWith(
        status: UserStatus.failure,
        errorMessage: failure.message,
      )),
      (userPage) => emit(state.copyWith(
        status: UserStatus.success,
        users: userPage.users,
        page: userPage.page,
        hasMore: userPage.hasMore,
      )),
    );
    event.completer?.complete();
  }

  Future<void> _onLoadMoreUsers(
      LoadMoreUsers event, Emitter<UserState> emit) async {
    if (state.status == UserStatus.loadingMore || !state.hasMore) return;

    emit(state.copyWith(status: UserStatus.loadingMore));
    final result = await getUsers(state.page + 1);
    result.fold(
      (failure) => emit(state.copyWith(
        status: UserStatus.failure,
        errorMessage: failure.message,
      )),
      (userPage) => emit(state.copyWith(
        status: UserStatus.success,
        users: [...state.users, ...userPage.users],
        page: userPage.page,
        hasMore: userPage.hasMore,
      )),
    );
  }
}
