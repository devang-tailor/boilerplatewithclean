import 'package:dio/dio.dart';

import '../errors/exceptions.dart';

/// Fluent builder that assembles the app's [ApiClient].
///
/// Why a builder: [Dio]'s constructor takes a single [BaseOptions] object,
/// which gets awkward once you have optional pieces (extra headers, a
/// per-environment timeout, interceptors for logging/auth/retry) that
/// different call sites may or may not need. The builder lets each concern
/// be set with one readable, chainable call and keeps `Dio(BaseOptions(...))`
/// construction in exactly one place. To wire up a second API (e.g. a
/// separate microservice), create another `ApiClientBuilder()` chain instead
/// of duplicating options objects.
///
/// Example:
/// ```dart
/// final apiClient = ApiClientBuilder()
///     .baseUrl(ApiConstants.baseUrl)
///     .header('x-api-key', ApiConstants.apiKey)
///     .queryParameter('project_id', ApiConstants.projectId)
///     .connectTimeout(const Duration(seconds: 15))
///     .interceptor(LogInterceptor())
///     .build();
/// ```
class ApiClientBuilder {
  String _baseUrl = '';
  final Map<String, dynamic> _headers = {};
  final Map<String, dynamic> _queryParameters = {};
  Duration _connectTimeout = const Duration(seconds: 15);
  Duration _receiveTimeout = const Duration(seconds: 15);
  final List<Interceptor> _interceptors = [];

  /// The base URL every request is resolved against. Required — [build]
  /// asserts this was called first.
  ApiClientBuilder baseUrl(String baseUrl) {
    _baseUrl = baseUrl;
    return this;
  }

  /// Adds one header sent with every request. Call again to add more.
  ApiClientBuilder header(String key, dynamic value) {
    _headers[key] = value;
    return this;
  }

  /// Adds one query parameter appended to every request. Call again to add
  /// more.
  ApiClientBuilder queryParameter(String key, dynamic value) {
    _queryParameters[key] = value;
    return this;
  }

  /// How long to wait while establishing the connection before failing with
  /// [DioExceptionType.connectionTimeout]. Defaults to 15 seconds.
  ApiClientBuilder connectTimeout(Duration timeout) {
    _connectTimeout = timeout;
    return this;
  }

  /// How long to wait for a response after the connection is open before
  /// failing with [DioExceptionType.receiveTimeout]. Defaults to 15 seconds.
  ApiClientBuilder receiveTimeout(Duration timeout) {
    _receiveTimeout = timeout;
    return this;
  }

  /// Registers an interceptor (logging, auth-token refresh, retry, etc.)
  /// that runs on every request/response. Call again to add more; they run
  /// in the order added.
  ApiClientBuilder interceptor(Interceptor interceptor) {
    _interceptors.add(interceptor);
    return this;
  }

  /// Builds the configured [ApiClient]. Call once, after setting the
  /// options this client needs.
  ApiClient build() {
    assert(_baseUrl.isNotEmpty,
        'ApiClientBuilder: call baseUrl() before build().');
    final dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        headers: _headers,
        queryParameters: _queryParameters,
        connectTimeout: _connectTimeout,
        receiveTimeout: _receiveTimeout,
      ),
    );
    dio.interceptors.addAll(_interceptors);
    return ApiClient(dio);
  }
}

/// Thin wrapper around [Dio] that data sources call instead of using `Dio`
/// directly. Two things live here so every data source doesn't repeat
/// them: the get/post/put/delete surface data sources actually need, and
/// the one place [DioException] gets caught and turned into this app's own
/// [NetworkException]/[ServerException] — see [_mapDioException]. A data
/// source method becomes just "make the call, shape the response",
/// nothing about `DioException` leaks past this class.
///
/// Built exclusively via [ApiClientBuilder.build] — construct a builder,
/// configure it, call `.build()`.
class ApiClient {
  final Dio _dio;
  const ApiClient(this._dio);

  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) {
    return _guard(() => _dio.get(path, queryParameters: queryParameters));
  }

  Future<Response> post(String path, {dynamic data}) {
    return _guard(() => _dio.post(path, data: data));
  }

  Future<Response> put(String path, {dynamic data}) {
    return _guard(() => _dio.put(path, data: data));
  }

  Future<Response> delete(String path) {
    return _guard(() => _dio.delete(path));
  }

  Future<Response> _guard(Future<Response> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  /// Distinguishes "never reached the server" from "server said no" so the
  /// UI can show "No internet connection" instead of a generic error
  /// message.
  Exception _mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
        return const NetworkException();
      default:
        return const ServerException();
    }
  }
}
