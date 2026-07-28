import 'package:equatable/equatable.dart';

import 'user.dart';

/// One fetched page of users, straight from reqres.in's `page`/`total_pages`
/// pagination fields. [hasMore] is derived so callers never compare
/// `page`/`totalPages` by hand.
class UserPage extends Equatable {
  final List<User> users;
  final int page;
  final int totalPages;

  const UserPage({
    required this.users,
    required this.page,
    required this.totalPages,
  });

  bool get hasMore => page < totalPages;

  @override
  List<Object?> get props => [users, page, totalPages];
}
