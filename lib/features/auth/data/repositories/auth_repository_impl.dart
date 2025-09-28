import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

/// Implementación del AuthRepository usando Clean Architecture
/// Orquesta las operaciones entre remote y local data sources
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  const AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  // ========== MÉTODOS PARA HU-001: REGISTRO ==========

  @override
  Future<Either<Failure, User>> register({
    required String email,
    required String password,
    required String nombreCompleto,
  }) async {
    try {
      // Validar campos antes de hacer la petición
      final emailValidation = validateEmail(email);
      if (emailValidation.isLeft()) {
        return Left(emailValidation.fold((failure) => failure, (r) => throw Exception()));
      }

      final passwordValidation = validatePassword(password);
      if (passwordValidation.isLeft()) {
        return Left(passwordValidation.fold((failure) => failure, (r) => throw Exception()));
      }

      final nameValidation = validateFullName(nombreCompleto);
      if (nameValidation.isLeft()) {
        return Left(nameValidation.fold((failure) => failure, (r) => throw Exception()));
      }

      // Verificar conectividad
      if (!await networkInfo.isConnected) {
        return const Left(ConnectionFailure(
          'No hay conexión a internet. Verifica tu conectividad e intenta nuevamente.',
        ));
      }

      // Formatear datos antes de enviar
      final formattedEmail = Validators.formatEmail(email);
      final formattedName = Validators.formatFullName(nombreCompleto);

      // Registrar usuario usando remote data source
      final userModel = await remoteDataSource.register(
        email: formattedEmail,
        password: password,
        nombreCompleto: formattedName,
      );

      // Cachear usuario registrado (sin token de autenticación aún)
      await localDataSource.cacheUser(userModel);

      return Right(userModel);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on AuthException catch (e) {
      // Mapear errores específicos de registro
      switch (e.code) {
        case 'EMAIL_ALREADY_EXISTS':
          return const Left(AuthFailure('Este email ya está registrado'));
        case 'INVALID_EMAIL_FORMAT':
          return const Left(ValidationFailure('Formato de email inválido'));
        case 'WEAK_PASSWORD':
          return const Left(ValidationFailure('La contraseña es muy débil'));
        default:
          return Left(AuthFailure(e.message, code: e.code));
      }
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message, fieldErrors: e.fieldErrors));
    } on ConnectionException catch (e) {
      return Left(ConnectionFailure(e.message));
    } on CacheException catch (e) {
      // Si falla el cache, log del error pero no falla la operación
      return Left(CacheFailure('Error al guardar datos localmente: ${e.message}'));
    } catch (e) {
      return Left(ServerFailure('Error inesperado durante el registro: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, User>> confirmEmail({required String token}) async {
    try {
      // Validar token
      final tokenValidation = Validators.validateConfirmationToken(token);
      if (tokenValidation != null) {
        return Left(ValidationFailure(tokenValidation));
      }

      // Verificar conectividad
      if (!await networkInfo.isConnected) {
        return const Left(ConnectionFailure(
          'No hay conexión a internet. Verifica tu conectividad e intenta nuevamente.',
        ));
      }

      // Confirmar email usando remote data source
      final userModel = await remoteDataSource.confirmEmail(token: token);

      // Actualizar datos del usuario en caché
      await localDataSource.cacheUser(userModel);

      return Right(userModel);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on AuthException catch (e) {
      // Mapear errores específicos de confirmación
      switch (e.code) {
        case 'INVALID_TOKEN':
          return const Left(AuthFailure('Enlace de confirmación inválido o expirado'));
        case 'TOKEN_EXPIRED':
          return const Left(AuthFailure('El enlace de confirmación ha expirado'));
        case 'EMAIL_ALREADY_CONFIRMED':
          return const Left(AuthFailure('Este email ya fue confirmado anteriormente'));
        default:
          return Left(AuthFailure(e.message, code: e.code));
      }
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message));
    } on ConnectionException catch (e) {
      return Left(ConnectionFailure(e.message));
    } on CacheException catch (e) {
      // Si falla el cache, log del error pero no falla la operación
      return Left(CacheFailure('Error al actualizar datos locales: ${e.message}'));
    } catch (e) {
      return Left(ServerFailure('Error inesperado durante la confirmación: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> resendConfirmationEmail({required String email}) async {
    try {
      // Validar email
      final emailValidation = validateEmail(email);
      if (emailValidation.isLeft()) {
        return Left(emailValidation.fold((failure) => failure, (r) => throw Exception()));
      }

      // Verificar conectividad
      if (!await networkInfo.isConnected) {
        return const Left(ConnectionFailure(
          'No hay conexión a internet. Verifica tu conectividad e intenta nuevamente.',
        ));
      }

      // Formatear email
      final formattedEmail = Validators.formatEmail(email);

      // Reenviar confirmación usando remote data source
      await remoteDataSource.resendConfirmationEmail(email: formattedEmail);

      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on AuthException catch (e) {
      // Mapear errores específicos de reenvío
      switch (e.code) {
        case 'EMAIL_NOT_FOUND':
          return const Left(AuthFailure('No se encontró una cuenta con este email'));
        case 'EMAIL_ALREADY_CONFIRMED':
          return const Left(AuthFailure('Este email ya fue confirmado'));
        case 'TOO_MANY_REQUESTS':
          return const Left(AuthFailure('Demasiados reenvíos. Intenta nuevamente en unos minutos'));
        default:
          return Left(AuthFailure(e.message, code: e.code));
      }
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message));
    } on ConnectionException catch (e) {
      return Left(ConnectionFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Error inesperado durante el reenvío: ${e.toString()}'));
    }
  }

  // ========== MÉTODOS PARA HU-002: LOGIN ==========

  @override
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    try {
      // Validar campos
      final emailValidation = validateEmail(email);
      if (emailValidation.isLeft()) {
        return Left(emailValidation.fold((failure) => failure, (r) => throw Exception()));
      }

      final passwordValidation = validatePassword(password);
      if (passwordValidation.isLeft()) {
        return Left(passwordValidation.fold((failure) => failure, (r) => throw Exception()));
      }

      // Verificar si el usuario está bloqueado por intentos fallidos
      final formattedEmail = Validators.formatEmail(email);
      if (await localDataSource.getFailedLoginAttempts(formattedEmail) >= 5) {
        return const Left(AuthFailure(
          'Demasiados intentos fallidos. Intenta nuevamente en 15 minutos.',
        ));
      }

      // Verificar conectividad
      if (!await networkInfo.isConnected) {
        return const Left(ConnectionFailure(
          'No hay conexión a internet. Verifica tu conectividad e intenta nuevamente.',
        ));
      }

      // Intentar login usando remote data source
      final userModel = await remoteDataSource.login(
        email: formattedEmail,
        password: password,
        rememberMe: rememberMe,
      );

      // Limpiar intentos fallidos después de login exitoso
      await localDataSource.clearFailedLoginAttempts(formattedEmail);

      // Guardar datos del usuario y preferencias
      await localDataSource.cacheUser(userModel);
      await localDataSource.saveRememberMe(rememberMe);
      await localDataSource.saveLastLoginDate();

      return Right(userModel);
    } on ServerException catch (e) {
      await _handleFailedLogin(email);
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on AuthException catch (e) {
      await _handleFailedLogin(email);

      // Mapear errores específicos de login según CA de HU-002
      switch (e.code) {
        case 'EMAIL_NOT_VERIFIED':
          return const Left(AuthFailure('Debes confirmar tu email antes de iniciar sesión'));
        case 'USER_NOT_APPROVED':
          return const Left(AuthFailure('Tu cuenta está esperando aprobación del administrador'));
        case 'USER_REJECTED':
          return const Left(AuthFailure('Tu cuenta ha sido rechazada. Contacta al administrador'));
        case 'USER_SUSPENDED':
          return const Left(AuthFailure('Tu cuenta está suspendida temporalmente'));
        case 'INVALID_CREDENTIALS':
          return const Left(AuthFailure('Email o contraseña incorrectos'));
        default:
          return Left(AuthFailure(e.message, code: e.code));
      }
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message));
    } on ConnectionException catch (e) {
      return Left(ConnectionFailure(e.message));
    } on CacheException catch (e) {
      return Left(CacheFailure('Error al guardar datos de sesión: ${e.message}'));
    } catch (e) {
      await _handleFailedLogin(email);
      return Left(ServerFailure('Error inesperado durante el login: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, User>> verifyToken() async {
    try {
      // Obtener token guardado
      final token = await localDataSource.getAuthToken();
      if (token == null) {
        return const Left(AuthFailure('No hay sesión activa'));
      }

      // Verificar conectividad
      if (!await networkInfo.isConnected) {
        // Sin conexión, intentar usar datos en caché
        final cachedUser = await localDataSource.getCachedUser();
        if (cachedUser != null) {
          return Right(cachedUser);
        }

        return const Left(ConnectionFailure(
          'No hay conexión y no se encontraron datos en caché',
        ));
      }

      // Verificar token usando remote data source
      final userModel = await remoteDataSource.verifyToken(token: token);

      // Actualizar datos en caché
      await localDataSource.cacheUser(userModel);

      return Right(userModel);
    } on TokenExpiredException catch (e) {
      // Token expirado, limpiar datos locales
      await clearSession();
      return Left(TokenExpiredFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Error al verificar token: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, User?>> getCurrentUser() async {
    try {
      // Intentar obtener usuario desde caché
      final cachedUser = await localDataSource.getCachedUser();
      return Right(cachedUser);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Error al obtener usuario actual: ${e.toString()}'));
    }
  }

  // ========== MÉTODOS PARA HU-003: LOGOUT ==========

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      final token = await localDataSource.getAuthToken();

      // Si hay token y hay conexión, notificar al servidor
      if (token != null && await networkInfo.isConnected) {
        try {
          await remoteDataSource.logout(token: token);
        } catch (e) {
          // No fallar el logout si hay error en el servidor
          // El logout local siempre debe completarse
        }
      }

      // Limpiar datos locales
      await clearSession();

      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Error durante el logout: ${e.toString()}'));
    }
  }

  // ========== MÉTODOS PARA HU-004: RECUPERAR CONTRASEÑA ==========

  @override
  Future<Either<Failure, void>> requestPasswordReset({required String email}) async {
    try {
      // Validar email
      final emailValidation = validateEmail(email);
      if (emailValidation.isLeft()) {
        return Left(emailValidation.fold((failure) => failure, (r) => throw Exception()));
      }

      // Verificar conectividad
      if (!await networkInfo.isConnected) {
        return const Left(ConnectionFailure(
          'No hay conexión a internet. Verifica tu conectividad e intenta nuevamente.',
        ));
      }

      // Formatear email
      final formattedEmail = Validators.formatEmail(email);

      // Solicitar reset usando remote data source
      await remoteDataSource.requestPasswordReset(email: formattedEmail);

      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message));
    } on ConnectionException catch (e) {
      return Left(ConnectionFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Error al solicitar recuperación: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      // Validar nueva contraseña
      final passwordValidation = validatePassword(newPassword);
      if (passwordValidation.isLeft()) {
        return passwordValidation.fold((failure) => Left(failure), (_) => null)!;
      }

      // Verificar conectividad
      if (!await networkInfo.isConnected) {
        return const Left(ConnectionFailure(
          'No hay conexión a internet. Verifica tu conectividad e intenta nuevamente.',
        ));
      }

      // Resetear contraseña usando remote data source
      await remoteDataSource.resetPassword(
        token: token,
        newPassword: newPassword,
      );

      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message));
    } on ConnectionException catch (e) {
      return Left(ConnectionFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Error al restablecer contraseña: ${e.toString()}'));
    }
  }

  // ========== MÉTODOS DE GESTIÓN DE SESIÓN ==========

  @override
  Future<Either<Failure, bool>> isAuthenticated() async {
    try {
      final hasAuthData = await localDataSource.hasAuthData();
      return Right(hasAuthData);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Error al verificar autenticación: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, User>> refreshToken() async {
    try {
      // Obtener token actual
      final currentToken = await localDataSource.getAuthToken();
      if (currentToken == null) {
        return const Left(AuthFailure('No hay sesión activa para refrescar'));
      }

      // Verificar conectividad
      if (!await networkInfo.isConnected) {
        return const Left(ConnectionFailure(
          'No hay conexión para refrescar el token',
        ));
      }

      // Verificar/refrescar token
      final userModel = await remoteDataSource.verifyToken(token: currentToken);

      // Actualizar datos en caché
      await localDataSource.cacheUser(userModel);

      return Right(userModel);
    } on TokenExpiredException catch (e) {
      await clearSession();
      return Left(TokenExpiredFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Error al refrescar token: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> clearSession() async {
    try {
      await localDataSource.clearAuthData();
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Error al limpiar sesión: ${e.toString()}'));
    }
  }

  // ========== MÉTODOS DE ALMACENAMIENTO LOCAL ==========

  @override
  Future<Either<Failure, void>> saveAuthToken(String token) async {
    try {
      await localDataSource.saveAuthToken(token);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Error al guardar token: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, String?>> getAuthToken() async {
    try {
      final token = await localDataSource.getAuthToken();
      return Right(token);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Error al obtener token: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> removeAuthToken() async {
    try {
      await localDataSource.removeAuthToken();
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Error al remover token: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> saveUserData(User user) async {
    try {
      final userModel = user is UserModel ? user : UserModel(
        id: user.id,
        email: user.email,
        nombreCompleto: user.nombreCompleto,
        rol: user.rol,
        estado: user.estado,
        emailVerificado: user.emailVerificado,
        tokenConfirmacion: user.tokenConfirmacion,
        tokenExpiracion: user.tokenExpiracion,
        createdAt: user.createdAt,
        updatedAt: user.updatedAt,
        tiendaId: user.tiendaId,
      );

      await localDataSource.cacheUser(userModel);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Error al guardar usuario: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, User?>> getUserData() async {
    try {
      final user = await localDataSource.getCachedUser();
      return Right(user);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Error al obtener usuario: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> removeUserData() async {
    try {
      await localDataSource.removeCachedUser();
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Error al remover usuario: ${e.toString()}'));
    }
  }

  // ========== MÉTODOS DE VALIDACIÓN ==========

  @override
  Either<Failure, void> validateEmail(String email) {
    final error = Validators.validateEmail(email);
    if (error != null) {
      return Left(ValidationFailure(error));
    }
    return const Right(null);
  }

  @override
  Either<Failure, void> validatePassword(String password) {
    final error = Validators.validatePassword(password);
    if (error != null) {
      return Left(ValidationFailure(error));
    }
    return const Right(null);
  }

  @override
  Either<Failure, void> validateFullName(String fullName) {
    final error = Validators.validateFullName(fullName);
    if (error != null) {
      return Left(ValidationFailure(error));
    }
    return const Right(null);
  }

  @override
  Future<Either<Failure, bool>> checkEmailExists(String email) async {
    try {
      // Validar email
      final emailValidation = validateEmail(email);
      if (emailValidation.isLeft()) {
        return Left(emailValidation.fold((failure) => failure, (r) => throw Exception()));
      }

      // Verificar conectividad
      if (!await networkInfo.isConnected) {
        return const Left(ConnectionFailure(
          'No hay conexión para verificar el email',
        ));
      }

      // Formatear email
      final formattedEmail = Validators.formatEmail(email);

      // Verificar usando remote data source
      final exists = await remoteDataSource.checkEmailExists(email: formattedEmail);

      return Right(exists);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message));
    } on ConnectionException catch (e) {
      return Left(ConnectionFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Error al verificar email: ${e.toString()}'));
    }
  }

  // ========== MÉTODOS PRIVADOS ==========

  /// Maneja intentos de login fallidos
  Future<void> _handleFailedLogin(String email) async {
    try {
      final formattedEmail = Validators.formatEmail(email);
      await localDataSource.incrementFailedLoginAttempts(formattedEmail);
    } catch (e) {
      // No propagar errores de manejo de intentos fallidos
    }
  }
}