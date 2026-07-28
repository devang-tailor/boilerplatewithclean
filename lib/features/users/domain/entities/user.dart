import 'package:equatable/equatable.dart';

/// The domain's representation of a reqres.in user. Backend-agnostic: no
/// JSON keys here, just the fields the app needs.
///
/// `UserModel` (`data/models/user_model.dart`) extends this and adds JSON
/// deserialization; that's the only place API shape leaks in.
class User extends Equatable {
  final int id;
  final String email;
  final String firstName;
  final String lastName;
  final String avatar;

  const User({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.avatar,
  });

  @override
  List<Object?> get props => [id, email, firstName, lastName, avatar];
}
