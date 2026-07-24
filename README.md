# cleandemowithbloc

A Flutter Clean Architecture + BLoC boilerplate. It ships one working
feature ("Products": list, search, filter, create, edit, delete against a
REST backend) that exists to be **copied**, not extended — treat
`lib/features/products/` as the template for every new feature you add.

This document explains what every folder is for and, at the bottom, walks
through adding a brand-new feature end to end.

## Stack

| Concern | Package |
|---|---|
| HTTP client | `dio` |
| State management | `flutter_bloc` |
| Either/functional error type | `dartz` |
| Value equality | `equatable` |
| Dependency injection | `get_it` |

## Layers, outer to inner

```
lib/
├── core/                     # Shared across every feature
│   ├── constants/            # API config
│   ├── di/                   # get_it service locator setup
│   ├── errors/                # Exception (data layer) + Failure (domain layer) types
│   ├── network/               # ApiClientBuilder — builds the shared ApiClient
│   └── usecases/              # Base UseCase<Type, Params> contract
│
└── features/
    └── products/               # One folder per feature. Copy this whole folder for a new one.
        ├── data/
        │   ├── datasources/    # Talks to ApiClient/REST, throws Exceptions
        │   ├── models/         # Entity subclass + JSON (de)serialization
        │   └── repositories/   # Implements the domain repository, catches Exceptions -> Failures
        ├── domain/
        │   ├── entities/       # Plain Dart objects, no JSON/API knowledge
        │   ├── repositories/   # Abstract contract the data layer implements
        │   └── usecases/       # One class per user action, wraps a repository call
        └── presentation/
            ├── bloc/           # Event, State, Bloc
            ├── pages/          # Screen-level widgets, own the BlocProvider
            └── widgets/        # Bloc-agnostic display/input widgets
```

**The dependency rule:** each layer only imports inward.
`presentation -> domain -> data` is fine to *implement* against interfaces
(`data` implements a `domain` interface), but `domain` never imports
anything from `data` or `presentation`, and `presentation` never imports
`ApiClient`, `Dio`, `DioException`, or a `*Model` type directly. If you
find yourself importing `dio` or `api_client_builder.dart` in a widget,
something's in the wrong layer.

### `core/`

- **`constants/api_constants.dart`** — base URL, API key, project id. Swap
  for `--dart-define`/flavors in a real project instead of literals.
- **`network/api_client_builder.dart`** — two things:
  - `ApiClientBuilder`, a fluent builder
    (`.baseUrl(...).header(...).queryParameter(...).build()`) that
    assembles the `Dio` instance's `BaseOptions`. Adding a second backend
    means writing a second builder chain, not touching `BaseOptions`
    construction in multiple places.
  - `ApiClient`, what `.build()` actually returns — a thin
    `get`/`post`/`put`/`delete` wrapper around that `Dio` instance. It's
    what data sources depend on, and it's the *only* place `DioException`
    is caught and mapped to `NetworkException`/`ServerException` (once,
    centrally, instead of once per data-source method).
- **`errors/exceptions.dart`** — `ServerException` / `NetworkException`,
  thrown by data sources. Data-layer-only vocabulary.
- **`errors/failures.dart`** — `ServerFailure` / `NetworkFailure`, the
  `Left` side of every repository method's `Either<Failure, T>`.
  Domain/presentation-layer vocabulary. A repository's job is converting
  the former into the latter.
- **`usecases/usecase.dart`** — `abstract class UseCase<Type, Params>` with
  a single `call(Params)` method, plus `NoParams` for usecases that take no
  input. Every usecase in every feature implements this.
- **`di/injection_container.dart`** — the `sl` (service locator) global and
  `setupInjection()`, called once from `main()`. Registers, in order: core
  clients, then each feature's data -> domain -> presentation layers.

### `features/<name>/data/`

- **`datasources/`** — the only place that imports `ApiClient`. One method
  per REST call: `await apiClient.get/post/put/delete(...)`, then shape the
  response. No try/catch here — `ApiClient` already turns `DioException`
  into `NetworkException`/`ServerException` before it reaches this layer
  (see `_mapDioException` in `core/network/api_client_builder.dart`, which
  decides `NetworkException` for connection failures vs `ServerException`
  for anything the backend itself returned as an error).
- **`models/`** — extends the matching domain entity and adds
  `fromJson`/`toRequestBody`. This is the only place API JSON shape is
  known; everything above a model treats it as its plain entity.
- **`repositories/`** — implements the domain repository interface. Every
  method: call the data source, `Right(...)` on success, `catch` each known
  exception type and `Left(...)` the matching `Failure` on error.

### `features/<name>/domain/`

- **`entities/`** — plain `Equatable` data classes. No JSON, no
  nullability inherited from an API response.
- **`repositories/`** — the abstract interface the data layer implements
  and usecases depend on. Never import the concrete `*RepositoryImpl` from
  outside `data/`.
- **`usecases/`** — one class per user-facing action
  (`GetProducts`, `CreateProduct`, ...), each just forwarding to a
  repository method. When an action needs more than one argument, bundle
  them in an `Equatable` params class (see `UpdateProductParams`) rather
  than widening `UseCase` itself.

### `features/<name>/presentation/`

- **`bloc/`** — `<Feature>Event` (one class per user intent),
  `<Feature>State` (one class holding everything the UI renders, plus an
  enum status field for loading/success/failure), and `<Feature>Bloc`
  (registers `on<Event>(handler)` for each event; each handler awaits its
  usecase and `result.fold(...)`s into a state emission).

  One nonstandard thing here worth calling out: several events
  (`ProductAdded`, `ProductEdited`, `ProductRemoved`, `LoadProducts`) carry
  a `Completer` so the bloc's public methods (`addProduct`, `editProduct`,
  ...) can return a normal `Future<bool>`/`Future<void>` instead of being
  fire-and-forget. Plain state-only events (`ProductSearchChanged`) skip
  the completer entirely — only add one when a caller genuinely needs to
  await the outcome.

- **`pages/`** — the screen. Creates the `BlocProvider` once at the top,
  reads the bloc via `context.read`, renders via `BlocConsumer`
  (`builder` for the UI, `listener` for one-off effects like a failure
  snackbar).
- **`widgets/`** — everything else. Deliberately bloc-agnostic: they take
  data and `VoidCallback`/`Future<bool> Function(...)` params, never
  `context.read<SomeBloc>()` themselves. That keeps them previewable and
  testable without a bloc in scope, and reusable if the same widget is ever
  needed from a different screen wired to a different bloc.

## Error handling, end to end

```
Dio throws DioException
   -> ApiClient catches it, throws ServerException or NetworkException
      -> repository catches that, returns Left(ServerFailure) or Left(NetworkFailure)
         -> usecase passes the Either straight through
            -> bloc's result.fold(...) emits state with status: failure, errorMessage: failure.message
               -> BlocConsumer's listener shows a SnackBar with that message
```

Nothing above `ApiClient` ever sees a `DioException`, and nothing above the
data source ever sees an `Exception` at all — by the time an error reaches
the UI it's plain data (`Failure.message`), not a thrown object.

## How to add a new feature

Using an example `orders` feature that lists and cancels orders:

1. **Copy the folder shape.** `mkdir -p lib/features/orders/{data/{datasources,models,repositories},domain/{entities,repositories,usecases},presentation/{bloc,pages,widgets}}`.
2. **Domain first.** Write the entity (`Order`), the repository interface
   (`OrderRepository` with `getOrders()`, `cancelOrder(id)`), and one usecase
   class per action (`GetOrders`, `CancelOrder`) implementing `UseCase`.
3. **Data.** Write `OrderModel extends Order` with `fromJson`. Write
   `OrderRemoteDataSource`/`OrderRemoteDataSourceImpl` following
   `product_remote_data_source.dart`'s shape: inject the shared `ApiClient`
   (don't build a new one — reuse `sl<ApiClient>()`), call
   `apiClient.get/post/put/delete(...)`, no try/catch needed. Write
   `OrderRepositoryImpl` following `product_repository_impl.dart`'s
   try/catch-per-exception-type shape.
4. **Presentation.** Write `OrderEvent`/`OrderState`/`OrderBloc` following
   `product_bloc.dart`: constructor takes the usecases, `on<Event>` per
   event, public methods wrap `add()`, handlers `fold()` results into
   state. Write `OrdersPage` following `products_page.dart`: `BlocProvider`
   at the top, `BlocConsumer` below.
5. **Wire it up in `injection_container.dart`**: register the data source,
   repository, usecases, and bloc in that order (each `sl()` call needs
   what it depends on already registered above it).
6. **Navigate to it** from wherever makes sense (a new route, a button on
   `ProductsPage`, etc.) — `main.dart` only needs to change if the new
   feature becomes the home screen.

If a step above doesn't have a clear one-to-one match in `products/`,
that's a sign the new feature needs something genuinely different — extend
the pattern deliberately rather than forcing it to fit.
