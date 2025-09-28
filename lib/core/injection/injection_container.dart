import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/datasources/auth_local_datasource.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/confirm_email.dart';
import '../../features/auth/domain/usecases/register.dart';
import '../../features/auth/domain/usecases/resend_confirmation_email.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../network/api_client.dart';
import '../network/network_info.dart';

/// Service Locator global para dependency injection
/// Usando GetIt para Clean Architecture
final sl = GetIt.instance;

/// Inicializa todas las dependencias del sistema
/// Debe ser llamado antes del runApp() en main.dart
Future<void> init() async {
  //! Features - Auth

  // Bloc
  sl.registerFactory(
    () => AuthBloc(
      register: sl(),
      confirmEmail: sl(),
      resendConfirmationEmail: sl(),
    ),
  );

  // Use Cases para HU-001: Registro
  sl.registerLazySingleton(() => Register(sl()));
  sl.registerLazySingleton(() => ConfirmEmail(sl()));
  sl.registerLazySingleton(() => ResendConfirmationEmail(sl()));

  // TODO: Registrar use cases adicionales cuando se implementen
  // sl.registerLazySingleton(() => Login(sl()));
  // sl.registerLazySingleton(() => Logout(sl()));
  // sl.registerLazySingleton(() => RequestPasswordReset(sl()));
  // sl.registerLazySingleton(() => ResetPassword(sl()));
  // sl.registerLazySingleton(() => VerifyToken(sl()));
  // sl.registerLazySingleton(() => GetCurrentUser(sl()));

  // Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Data Sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(
      apiClient: sl(),
    ),
  );

  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(
      sharedPreferences: sl(),
      secureStorage: sl(),
    ),
  );

  //! Core

  // Network
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl());

  // API Client
  sl.registerLazySingleton(() => ApiClient());

  //! External

  // SharedPreferences - Singleton
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);

  // FlutterSecureStorage - Singleton
  const secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );
  sl.registerLazySingleton(() => secureStorage);
}

/// Resetea todas las dependencias (útil para testing)
Future<void> reset() async {
  await sl.reset();
}

/// Registra dependencias específicas para testing
Future<void> initForTesting() async {
  // Registrar mocks para testing
  // Se puede llamar desde test files para setup específico
}

/// Configuración específica para diferentes entornos
class DIConfig {
  /// Inicializa dependencias para entorno de desarrollo
  static Future<void> initForDevelopment() async {
    await init();

    // Configuraciones adicionales para desarrollo
    // Por ejemplo: logging más verboso, timeouts más largos, etc.
  }

  /// Inicializa dependencias para entorno de producción
  static Future<void> initForProduction() async {
    await init();

    // Configuraciones específicas para producción
    // Por ejemplo: configuraciones de seguridad, timeouts optimizados, etc.
  }

  /// Inicializa dependencias para testing
  static Future<void> initForTesting({
    AuthRepository? mockAuthRepository,
    AuthRemoteDataSource? mockRemoteDataSource,
    AuthLocalDataSource? mockLocalDataSource,
    NetworkInfo? mockNetworkInfo,
  }) async {
    // Limpiar dependencias existentes
    await reset();

    // Registrar mocks si se proporcionan
    if (mockAuthRepository != null) {
      sl.registerLazySingleton<AuthRepository>(() => mockAuthRepository);
    }

    if (mockRemoteDataSource != null) {
      sl.registerLazySingleton<AuthRemoteDataSource>(() => mockRemoteDataSource);
    }

    if (mockLocalDataSource != null) {
      sl.registerLazySingleton<AuthLocalDataSource>(() => mockLocalDataSource);
    }

    if (mockNetworkInfo != null) {
      sl.registerLazySingleton<NetworkInfo>(() => mockNetworkInfo);
    }

    // Inicializar dependencias normales para las que no hay mocks
    if (!sl.isRegistered<AuthRepository>()) {
      // Registrar implementaciones reales si no hay mocks
      await init();
    }
  }
}

/// Extension methods para facilitar el acceso a dependencias
extension ServiceLocatorExtensions on GetIt {
  /// Obtiene el AuthBloc
  AuthBloc get authBloc => get<AuthBloc>();

  /// Obtiene el AuthRepository
  AuthRepository get authRepository => get<AuthRepository>();

  /// Obtiene el NetworkInfo
  NetworkInfo get networkInfo => get<NetworkInfo>();

  /// Obtiene el SharedPreferences
  SharedPreferences get sharedPreferences => get<SharedPreferences>();

  /// Obtiene el FlutterSecureStorage
  FlutterSecureStorage get secureStorage => get<FlutterSecureStorage>();
}

/// Helper class para registrar dependencias específicas por features
class FeatureDependencies {
  /// Registra todas las dependencias del feature Auth
  static void registerAuthDependencies() {
    // Bloc
    sl.registerFactory(
      () => AuthBloc(
        register: sl(),
        confirmEmail: sl(),
        resendConfirmationEmail: sl(),
      ),
    );

    // Use Cases
    sl.registerLazySingleton(() => Register(sl()));
    sl.registerLazySingleton(() => ConfirmEmail(sl()));
    sl.registerLazySingleton(() => ResendConfirmationEmail(sl()));

    // Repository
    sl.registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        remoteDataSource: sl(),
        localDataSource: sl(),
        networkInfo: sl(),
      ),
    );

    // Data Sources
    sl.registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(
        apiClient: sl(),
      ),
    );

    sl.registerLazySingleton<AuthLocalDataSource>(
      () => AuthLocalDataSourceImpl(
        sharedPreferences: sl(),
        secureStorage: sl(),
      ),
    );
  }

  /// Registra dependencias de red y core
  static void registerCoreDependencies() {
    // Network
    sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl());

    // API Client
    sl.registerLazySingleton(() => ApiClient());
  }

  /// Registra dependencias externas (SharedPreferences, etc.)
  static Future<void> registerExternalDependencies() async {
    // SharedPreferences
    final sharedPreferences = await SharedPreferences.getInstance();
    sl.registerLazySingleton(() => sharedPreferences);

    // FlutterSecureStorage
    const secureStorage = FlutterSecureStorage(
      aOptions: AndroidOptions(
        encryptedSharedPreferences: true,
      ),
      iOptions: IOSOptions(
        accessibility: KeychainAccessibility.first_unlock_this_device,
      ),
    );
    sl.registerLazySingleton(() => secureStorage);
  }
}

/// Utility para verificar el estado de las dependencias
class DependencyChecker {
  /// Verifica que todas las dependencias críticas estén registradas
  static bool areAllDependenciesRegistered() {
    try {
      // Verificar dependencias críticas
      sl.get<AuthRepository>();
      sl.get<AuthRemoteDataSource>();
      sl.get<AuthLocalDataSource>();
      sl.get<NetworkInfo>();
      sl.get<SharedPreferences>();
      sl.get<FlutterSecureStorage>();

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Lista todas las dependencias registradas (para debugging)
  static List<String> getRegisteredDependencies() {
    final registeredTypes = <String>[];

    // Lista de tipos que queremos verificar
    final typesToCheck = [
      'AuthRepository',
      'AuthRemoteDataSource',
      'AuthLocalDataSource',
      'NetworkInfo',
      'SharedPreferences',
      'FlutterSecureStorage',
      'Register',
      'ConfirmEmail',
      'ResendConfirmationEmail',
    ];

    for (final type in typesToCheck) {
      try {
        switch (type) {
          case 'AuthRepository':
            sl.get<AuthRepository>();
            break;
          case 'AuthRemoteDataSource':
            sl.get<AuthRemoteDataSource>();
            break;
          case 'AuthLocalDataSource':
            sl.get<AuthLocalDataSource>();
            break;
          case 'NetworkInfo':
            sl.get<NetworkInfo>();
            break;
          case 'SharedPreferences':
            sl.get<SharedPreferences>();
            break;
          case 'FlutterSecureStorage':
            sl.get<FlutterSecureStorage>();
            break;
          case 'Register':
            sl.get<Register>();
            break;
          case 'ConfirmEmail':
            sl.get<ConfirmEmail>();
            break;
          case 'ResendConfirmationEmail':
            sl.get<ResendConfirmationEmail>();
            break;
        }
        registeredTypes.add(type);
      } catch (e) {
        // Tipo no registrado
      }
    }

    return registeredTypes;
  }
}