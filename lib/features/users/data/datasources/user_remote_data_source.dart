import '../../../../core/network/api_client_builder.dart';
import '../models/user_model.dart';
import '../models/user_page_model.dart';

abstract class UserRemoteDataSource {
  Future<UserPageModel> getUsers(int page);
  Future<UserModel> getUser(int id);
}

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  final ApiClient apiClient;
  const UserRemoteDataSourceImpl(this.apiClient);

  static const _path = '/users';
  static const _perPage = 7; // ponytail: fixed page size, add a param if UI needs to vary it

  @override
  Future<UserPageModel> getUsers(int page) async {
    final response = await apiClient.get(_path,
        queryParameters: {'page': page, 'per_page': _perPage});
    return UserPageModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<UserModel> getUser(int id) async {
    final response = await apiClient.get('$_path/$id');
    return UserModel.fromJson(
        response.data['data'] as Map<String, dynamic>);
  }
}
