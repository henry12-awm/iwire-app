import 'api/api_client.dart';
import 'api/repositories/auth_repository.dart';
import 'api/repositories/content_repository.dart';
import 'api/repositories/library_repository.dart';
import 'api/prefs_session_store.dart';
import 'api/session_store.dart';
import 'config/api_config.dart';
import 'session/auth_controller.dart';

/// One place that wires the dependency graph.
///
/// The existing screens already use singletons (`UserProfileService.instance`), so a static
/// holder keeps this consistent with the codebase instead of introducing a DI container.
class AppServices {
  const AppServices._();

  static bool _configured = false;

  static late final SessionStore sessionStore;
  static late final ApiClient apiClient;
  static late final AuthRepository authRepository;
  static late final ContentRepository contentRepository;
  static late final LibraryRepository libraryRepository;
  static late final AuthController authController;

  static bool get isConfigured => _configured;

  /// Safe to call more than once; later calls are ignored.
  static void configure({
    String? baseUrl,
    SessionStore? sessionStoreOverride,
    ApiClient? apiClientOverride,
  }) {
    if (_configured) return;

    sessionStore = sessionStoreOverride ?? PrefsSessionStore();
    apiClient = apiClientOverride ??
        ApiClient(baseUrl: baseUrl ?? ApiConfig.baseUrl, sessionStore: sessionStore);
    authRepository = AuthRepository(client: apiClient, sessionStore: sessionStore);
    contentRepository = ContentRepository(client: apiClient);
    libraryRepository = LibraryRepository(client: apiClient);
    authController = AuthController(repository: authRepository);

    _configured = true;
  }
}
