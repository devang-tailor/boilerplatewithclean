/// Static backend configuration shared by every data source.
///
/// These are demo/free-tier credentials for the sample backend
/// (https://reqres.in) this boilerplate ships wired up to. In a real
/// project, replace with values loaded from `--dart-define` / a `.env`
/// file / build flavors — don't commit real API keys as string literals.
class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://reqres.in/api';
  static const int projectId = 39917;
  static const String apiKey = 'Add you own api key here';
}
