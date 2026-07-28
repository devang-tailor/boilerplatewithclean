import '../../domain/entities/user_page.dart';
import 'user_model.dart';

/// Parses reqres.in's `GET /users?page=N` response shape:
/// `{page, per_page, total, total_pages, data: [...]}`.
class UserPageModel extends UserPage {
  const UserPageModel({
    required super.users,
    required super.page,
    required super.totalPages,
  });

  factory UserPageModel.fromJson(Map<String, dynamic> json) => UserPageModel(
        users: (json['data'] as List)
            .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        page: json['page'] as int,
        totalPages: json['total_pages'] as int,
      );
}
