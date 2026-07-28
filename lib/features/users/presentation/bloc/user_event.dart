import 'dart:async';

import 'package:equatable/equatable.dart';

abstract class UserEvent extends Equatable {
  const UserEvent();

  @override
  List<Object?> get props => [];
}

/// Triggers [GetUsers] for page 1, replacing whatever's currently loaded.
/// Optional completer lets callers (e.g. `RefreshIndicator.onRefresh`) await
/// the fetch finishing.
class LoadUsers extends UserEvent {
  final Completer<void>? completer;

  const LoadUsers({this.completer});
}

/// Fire-and-forget: triggers [GetUsers] for `state.page + 1` and appends the
/// result. The handler no-ops if a page is already loading or `hasMore` is
/// false, so this is safe to call repeatedly (e.g. from a scroll listener).
class LoadMoreUsers extends UserEvent {
  const LoadMoreUsers();
}
