import 'package:get_it/get_it.dart';

import '../../features/products/data/datasources/product_remote_data_source.dart';
import '../../features/products/data/repositories/product_repository_impl.dart';
import '../../features/products/domain/repositories/product_repository.dart';
import '../../features/products/domain/usecases/create_product.dart';
import '../../features/products/domain/usecases/delete_product.dart';
import '../../features/products/domain/usecases/get_products.dart';
import '../../features/products/domain/usecases/update_product.dart';
import '../../features/products/presentation/bloc/product_bloc.dart';
import '../../features/users/data/datasources/user_remote_data_source.dart';
import '../../features/users/data/repositories/user_repository_impl.dart';
import '../../features/users/domain/repositories/user_repository.dart';
import '../../features/users/domain/usecases/get_user.dart';
import '../../features/users/domain/usecases/get_users.dart';
import '../../features/users/presentation/bloc/user_bloc.dart';
import '../../features/users/presentation/cubit/user_detail_cubit.dart';
import '../constants/api_constants.dart';
import '../network/api_client_builder.dart';

/// Global service locator. Every dependency below is resolved through this
/// instance instead of being constructed by hand at the widget that needs
/// it — that's what lets a [ProductBloc] ask for a [GetProducts] usecase
/// without knowing it's backed by Dio and REST underneath.
final sl = GetIt.instance;

/// Registers every dependency the app needs with [sl]. Call once, before
/// [runApp].
///
/// Order below is deliberate: core clients first, then each feature's
/// data -> domain -> presentation layers, outer to inner. `registerFactory`
/// builders call `sl()` for their own dependencies, so anything a builder
/// depends on must already be registered above it in this function.
void setupInjection() {
  // --- Core ---------------------------------------------------------------
  // ApiClientBuilder assembles the single ApiClient every data source
  // shares. Adding a second backend means adding a second builder chain
  // (its own baseUrl/headers) and registering it under a distinct type.
  sl.registerLazySingleton<ApiClient>(() => ApiClientBuilder()
      .baseUrl(ApiConstants.baseUrl)
      .header('x-api-key', ApiConstants.apiKey)
      .queryParameter('project_id', ApiConstants.projectId)
      .build());

  // --- Products feature -----------------------------------------------
  // Data layer: talks to the network (or any real backend) and returns
  // domain entities, translating transport exceptions into `Either`s
  // upstream in the repository. Bound to its abstract interface so the
  // domain/presentation layers below never import ApiClient or
  // `ProductModel`.
  sl.registerLazySingleton<ProductRemoteDataSource>(
      () => ProductRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<ProductRepository>(
      () => ProductRepositoryImpl(sl()));

  // Domain layer: one usecase per user action, each a thin wrapper around
  // a single repository call. Add a new usecase class here whenever the UI
  // needs a new capability (e.g. `GetProduct`, `SearchProducts`).
  sl.registerLazySingleton(() => GetProducts(sl()));
  sl.registerLazySingleton(() => CreateProduct(sl()));
  sl.registerLazySingleton(() => UpdateProduct(sl()));
  sl.registerLazySingleton(() => DeleteProduct(sl()));

  // Presentation layer: `registerFactory` (not `registerLazySingleton`)
  // because a Bloc is scoped to whichever screen creates it via
  // `BlocProvider` — each visit to `ProductsPage` should get a fresh
  // `ProductBloc` with its own state, not a shared app-wide instance.
  sl.registerFactory(() => ProductBloc(
        getProducts: sl(),
        createProduct: sl(),
        updateProduct: sl(),
        deleteProduct: sl(),
      ));

  // --- Users feature ---------------------------------------------------
  sl.registerLazySingleton<UserRemoteDataSource>(
      () => UserRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<UserRepository>(() => UserRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetUsers(sl()));
  sl.registerLazySingleton(() => GetUser(sl()));
  sl.registerFactory(() => UserBloc(getUsers: sl()));
  sl.registerFactory(() => UserDetailCubit(sl()));
}
