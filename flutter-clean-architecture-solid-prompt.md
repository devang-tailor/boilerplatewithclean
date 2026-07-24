# Flutter Clean Architecture + SOLID Principles — Master Prompt

Use this as a system/instruction prompt (for yourself, your team, or an AI coding assistant) to enforce Clean Architecture and SOLID principles on any Flutter/Dart project.

---

## 1. Layered Structure

```
lib/
├── core/
│   ├── constants/
│   ├── errors/            # Failure, Exception classes
│   ├── network/            # Dio/http client, interceptors
│   ├── usecases/           # Base UseCase<Type, Params>
│   └── utils/
│
├── features/
│   └── <feature_name>/
│       ├── data/
│       │   ├── datasources/    # remote & local data sources
│       │   ├── models/         # DTOs, extends domain entities
│       │   └── repositories/   # implements domain repository
│       │
│       ├── domain/
│       │   ├── entities/       # pure Dart, no Flutter/pkg imports
│       │   ├── repositories/   # abstract contracts
│       │   └── usecases/       # single-responsibility business logic
│       │
│       └── presentation/
│           ├── bloc/ (or riverpod/cubit/provider)
│           ├── pages/
│           └── widgets/
│
└── main.dart
```

**Dependency rule:** dependencies point inward only.
`presentation → domain ← data`. The domain layer never imports from data or presentation, and never imports Flutter/Firebase/Dio packages.

---

## 2. SOLID Principles Applied to Flutter

### S — Single Responsibility Principle
- Each UseCase does exactly one thing (`GetUserProfile`, `UpdateUserProfile` — not `UserUseCase` doing both).
- Widgets separate UI from logic — no business logic inside `build()`.
- A Bloc/Cubit handles one feature's state, not the whole app.

```dart
// Bad
class UserService {
  Future<User> getUser() {}
  Future<void> sendAnalytics() {}
  Future<void> cacheImage() {}
}

// Good
class GetUserUseCase { Future<Either<Failure, User>> call(String id) {} }
class AnalyticsService { void track(String event) {} }
```

### O — Open/Closed Principle
- Extend behavior via new classes/interfaces, don't modify existing tested code.
- Use abstract classes + strategy pattern for payment methods, auth providers, etc.

```dart
abstract class PaymentStrategy {
  Future<Either<Failure, void>> pay(double amount);
}

class RazorpayPayment implements PaymentStrategy { ... }
class StripePayment implements PaymentStrategy { ... }
// Adding ApplePay later = new class, zero changes to existing code
```

### L — Liskov Substitution Principle
- Any implementation of a repository interface must be swappable without breaking callers.
- Mock repositories in tests must behave contractually identical to real ones.

```dart
abstract class UserRepository {
  Future<Either<Failure, User>> getUser(String id);
}
// Both must honor the same contract (never throw where Either is expected, etc.)
class UserRepositoryImpl implements UserRepository { ... }
class FakeUserRepository implements UserRepository { ... } // for tests
```

### I — Interface Segregation Principle
- Split fat repository interfaces into focused ones instead of one giant `AppRepository`.

```dart
// Bad
abstract class AppRepository {
  Future<User> getUser();
  Future<List<Product>> getProducts();
  Future<void> sendNotification();
}

// Good — segregated
abstract class UserRepository { Future<Either<Failure, User>> getUser(); }
abstract class ProductRepository { Future<Either<Failure, List<Product>>> getProducts(); }
abstract class NotificationRepository { Future<Either<Failure, void>> send(); }
```

### D — Dependency Inversion Principle
- High-level modules (UseCases) depend on abstractions (repository interfaces), not concrete implementations.
- Inject dependencies via constructor + `get_it`/`injectable` or Riverpod providers — never instantiate directly inside a class.

```dart
class GetUserUseCase {
  final UserRepository repository; // abstraction, not UserRepositoryImpl
  GetUserUseCase(this.repository);

  Future<Either<Failure, User>> call(String id) => repository.getUser(id);
}

// DI setup (get_it)
sl.registerLazySingleton<UserRepository>(() => UserRepositoryImpl(sl()));
sl.registerLazySingleton(() => GetUserUseCase(sl()));
```

---

## 3. Standard Building Blocks

**Entity (domain)**
```dart
class User extends Equatable {
  final String id;
  final String name;
  const User({required this.id, required this.name});
  @override
  List<Object?> get props => [id, name];
}
```

**Repository contract (domain)**
```dart
abstract class UserRepository {
  Future<Either<Failure, User>> getUser(String id);
}
```

**UseCase (domain)**
```dart
class GetUserUseCase implements UseCase<User, String> {
  final UserRepository repository;
  GetUserUseCase(this.repository);
  @override
  Future<Either<Failure, User>> call(String params) => repository.getUser(params);
}
```

**Model (data, extends entity)**
```dart
class UserModel extends User {
  const UserModel({required super.id, required super.name});
  factory UserModel.fromJson(Map<String, dynamic> json) =>
      UserModel(id: json['id'], name: json['name']);
}
```

**Repository implementation (data)**
```dart
class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource remote;
  final NetworkInfo networkInfo;
  UserRepositoryImpl(this.remote, this.networkInfo);

  @override
  Future<Either<Failure, User>> getUser(String id) async {
    if (!await networkInfo.isConnected) return Left(NetworkFailure());
    try {
      final model = await remote.getUser(id);
      return Right(model);
    } on ServerException {
      return Left(ServerFailure());
    }
  }
}
```

**Bloc/Cubit (presentation)**
```dart
class UserCubit extends Cubit<UserState> {
  final GetUserUseCase getUser;
  UserCubit(this.getUser) : super(UserInitial());

  Future<void> fetchUser(String id) async {
    emit(UserLoading());
    final result = await getUser(id);
    result.fold(
      (failure) => emit(UserError(failure.message)),
      (user) => emit(UserLoaded(user)),
    );
  }
}
```

---

## 4. Rules Checklist (enforce in code review / AI prompt)

- [ ] Domain layer has zero Flutter/package imports (pure Dart).
- [ ] Every use case is a single-purpose callable class.
- [ ] All repository access happens through abstract interfaces.
- [ ] Errors modeled as `Failure` types (via `dartz`/`fpdart` `Either`), not thrown exceptions crossing layers.
- [ ] Data models never leak into the presentation layer directly — only entities do.
- [ ] Dependency injection is used everywhere (no `SomeClass()` inside another class's internals).
- [ ] State management (Bloc/Riverpod/Cubit) contains no direct API/DB calls — only calls use cases.
- [ ] Widgets are dumb: they render state and dispatch events/intents, nothing else.
- [ ] New features are added by creating new files/classes, not editing stable core abstractions.
- [ ] Unit tests exist for use cases and repositories using mocked interfaces (`mocktail`/`mockito`).

---

## 5. Prompt Template (for AI-assisted generation)

```
You are a senior Flutter architect. Generate code for the feature "<FEATURE_NAME>"
strictly following Clean Architecture (data/domain/presentation) and SOLID principles:

- Domain layer: entity, abstract repository, single-purpose use case(s). Pure Dart only.
- Data layer: model (extends entity), remote/local data source, repository implementation
  using Either<Failure, T> for error handling.
- Presentation layer: <Bloc/Cubit/Riverpod> managing state, dumb widgets only.
- Use dependency injection (get_it + injectable) for all bindings.
- Include unit tests for the use case and repository with mocked dependencies.
- Do not let data or presentation types leak into the domain layer.
- Follow SRP, OCP, LSP, ISP, DIP explicitly — briefly comment where each is applied.

Feature requirements: <describe the feature here>
```

---

### Recommended packages
`flutter_bloc` / `riverpod`, `get_it` + `injectable`, `dartz` or `fpdart`, `equatable`, `dio`, `mocktail`, `freezed` (optional, for models/states).
