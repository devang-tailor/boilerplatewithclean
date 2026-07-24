/// Thrown by the **data layer** (data sources) when a remote call fails.
///
/// Exceptions are a data-layer-only concept: they get caught in the
/// repository implementation and converted into a [Failure]
/// (see `core/errors/failures.dart`) before crossing into the domain layer.
/// Domain and presentation code should never see a raw exception type.
library;

import 'failures.dart';

/// The backend responded but with an error (4xx/5xx, malformed payload,
/// etc). Mapped to [ServerFailure].
class ServerException implements Exception {
  final String message;
  const ServerException([this.message = 'Server error']);
}

/// The request never reached the backend — no connectivity, DNS failure,
/// or a connect/receive timeout. Mapped to [NetworkFailure]. See
/// `product_remote_data_source.dart` for how `DioException.type` decides
/// which of the two exceptions to throw.
class NetworkException implements Exception {
  final String message;
  const NetworkException([this.message = 'No internet connection']);
}
