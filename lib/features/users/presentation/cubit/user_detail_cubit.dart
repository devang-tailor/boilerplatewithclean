import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/user.dart';
import '../../domain/usecases/get_user.dart';

enum UserDetailStatus { loading, success, failure }

class UserDetailState extends Equatable {
  final UserDetailStatus status;
  final User? user;
  final String? errorMessage;

  const UserDetailState({
    this.status = UserDetailStatus.loading,
    this.user,
    this.errorMessage,
  });

  @override
  List<Object?> get props => [status, user, errorMessage];
}

/// Fetches a single user by id for [UserDetailPage]. A Cubit (not a Bloc)
/// since the page has exactly one thing to do — load — with no other user
/// intents to model as events.
class UserDetailCubit extends Cubit<UserDetailState> {
  final GetUser getUser;
  UserDetailCubit(this.getUser) : super(const UserDetailState());

  Future<void> loadUser(int id) async {
    emit(const UserDetailState(status: UserDetailStatus.loading));
    final result = await getUser(id);
    result.fold(
      (failure) => emit(UserDetailState(
        status: UserDetailStatus.failure,
        errorMessage: failure.message,
      )),
      (user) =>
          emit(UserDetailState(status: UserDetailStatus.success, user: user)),
    );
  }
}
