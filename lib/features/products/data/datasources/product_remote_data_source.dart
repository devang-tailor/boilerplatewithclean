import '../../../../core/network/api_client_builder.dart';
import '../../domain/entities/product_input.dart';
import '../models/product_model.dart';

/// One method per REST call this feature needs. Returns/throws — no
/// `Either` here, that translation happens one layer up in
/// `ProductRepository`. Bound to an interface (rather than calling
/// [ProductRemoteDataSourceImpl] directly from the repository) so tests can
/// swap in a fake without touching [ApiClient].
abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> getProducts();
  Future<ProductModel> getProduct(String id);
  Future<ProductModel> createProduct(ProductInput input);
  Future<ProductModel> updateProduct(String id, ProductInput input);
  Future<void> deleteProduct(String id);
}

/// Concrete implementation backed by [ApiClient] (built via
/// `core/network/api_client_builder.dart`). Template for a new feature's
/// data source: each method is just "call [ApiClient], shape the
/// response" — no try/catch here, [ApiClient] already turns
/// [DioException]s into this app's `NetworkException`/`ServerException`
/// before they reach this class.
class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final ApiClient apiClient;
  const ProductRemoteDataSourceImpl(this.apiClient);

  static const _path = '/collections/products/records';

  @override
  Future<List<ProductModel>> getProducts() async {
    final response = await apiClient.get(_path);
    final records = response.data['data'] as List;
    return records
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<ProductModel> getProduct(String id) async {
    final response = await apiClient.get('$_path/$id');
    return ProductModel.fromJson(
        response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<ProductModel> createProduct(ProductInput input) async {
    final response =
        await apiClient.post(_path, data: ProductModel.toRequestBody(input));
    return ProductModel.fromJson(
        response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<ProductModel> updateProduct(String id, ProductInput input) async {
    final response = await apiClient.put('$_path/$id',
        data: ProductModel.toRequestBody(input));
    return ProductModel.fromJson(
        response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<void> deleteProduct(String id) async {
    await apiClient.delete('$_path/$id');
  }
}
