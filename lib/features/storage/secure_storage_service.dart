import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../auth/domain/entities/auth_token.dart';
import '../auth/domain/entities/user.dart';
import 'dart:convert';

/// Servicio para manejo seguro de datos locales usando FlutterSecureStorage
/// Implementa CA-010 y CA-011 de HU-002 (persistencia segura)
class SecureStorageService {
  static const String _authTokenKey = 'auth_token';
  static const String _userKey = 'user_data';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _rememberMeKey = 'remember_me';
  static const String _lastLoginKey = 'last_login';

  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  // ========== AUTH TOKEN OPERATIONS ==========

  /// Guarda el token de autenticación de forma segura
  Future<Either<Failure, bool>> saveAuthToken(AuthToken token) async {
    try {
      final tokenData = {
        'accessToken': token.accessToken,
        'tokenType': token.tokenType,
        'expiresAt': token.expiresAt.toIso8601String(),
        'issuedAt': token.issuedAt.toIso8601String(),
        'refreshToken': token.refreshToken,
      };

      await _storage.write(
        key: _authTokenKey,
        value: jsonEncode(tokenData),
      );

      // Guardar refresh token por separado para mayor seguridad
      if (token.refreshToken != null) {
        await _storage.write(
          key: _refreshTokenKey,
          value: token.refreshToken!,
        );
      }

      return const Right(true);
    } catch (e) {
      return Left(StorageFailure('Error guardando token: ${e.toString()}'));
    }
  }

  /// Recupera el token de autenticación
  Future<Either<Failure, AuthToken?>> getAuthToken() async {
    try {
      final tokenData = await _storage.read(key: _authTokenKey);

      if (tokenData == null) {
        return const Right(null);
      }

      final data = jsonDecode(tokenData) as Map<String, dynamic>;

      final token = AuthToken(
        accessToken: data['accessToken'] as String,
        tokenType: data['tokenType'] as String,
        expiresAt: DateTime.parse(data['expiresAt'] as String),
        issuedAt: DateTime.parse(data['issuedAt'] as String),
        refreshToken: data['refreshToken'] as String?,
      );

      return Right(token);
    } catch (e) {
      return Left(StorageFailure('Error recuperando token: ${e.toString()}'));
    }
  }

  /// Elimina el token de autenticación
  Future<Either<Failure, bool>> deleteAuthToken() async {
    try {
      await _storage.delete(key: _authTokenKey);
      await _storage.delete(key: _refreshTokenKey);
      return const Right(true);
    } catch (e) {
      return Left(StorageFailure('Error eliminando token: ${e.toString()}'));
    }
  }

  /// Verifica si existe un token válido
  Future<bool> hasValidToken() async {
    final result = await getAuthToken();
    return result.fold(
      (failure) => false,
      (token) => token?.isValid ?? false,
    );
  }

  // ========== USER DATA OPERATIONS ==========

  /// Guarda los datos del usuario
  Future<Either<Failure, bool>> saveUser(User user) async {
    try {
      final userData = {
        'id': user.id,
        'email': user.email,
        'nombreCompleto': user.nombreCompleto,
        'rol': user.rol?.value,
        'estado': user.estado.value,
        'emailVerificado': user.emailVerificado,
        'tiendaId': user.tiendaId,
        'createdAt': user.createdAt.toIso8601String(),
        'updatedAt': user.updatedAt.toIso8601String(),
      };

      await _storage.write(
        key: _userKey,
        value: jsonEncode(userData),
      );

      return const Right(true);
    } catch (e) {
      return Left(StorageFailure('Error guardando usuario: ${e.toString()}'));
    }
  }

  /// Recupera los datos del usuario
  Future<Either<Failure, User?>> getUser() async {
    try {
      final userData = await _storage.read(key: _userKey);

      if (userData == null) {
        return const Right(null);
      }

      final data = jsonDecode(userData) as Map<String, dynamic>;

      final user = User(
        id: data['id'] as String,
        email: data['email'] as String,
        nombreCompleto: data['nombreCompleto'] as String,
        rol: data['rol'] != null ? UserRole.fromString(data['rol'] as String) : null,
        estado: UserStatus.fromString(data['estado'] as String),
        emailVerificado: data['emailVerificado'] as bool,
        tiendaId: data['tiendaId'] as String?,
        createdAt: DateTime.parse(data['createdAt'] as String),
        updatedAt: DateTime.parse(data['updatedAt'] as String),
      );

      return Right(user);
    } catch (e) {
      return Left(StorageFailure('Error recuperando usuario: ${e.toString()}'));
    }
  }

  /// Elimina los datos del usuario
  Future<Either<Failure, bool>> deleteUser() async {
    try {
      await _storage.delete(key: _userKey);
      return const Right(true);
    } catch (e) {
      return Left(StorageFailure('Error eliminando usuario: ${e.toString()}'));
    }
  }

  // ========== SESSION MANAGEMENT ==========

  /// Guarda preferencia de "Recordarme"
  Future<Either<Failure, bool>> saveRememberMe(bool rememberMe) async {
    try {
      await _storage.write(
        key: _rememberMeKey,
        value: rememberMe.toString(),
      );
      return const Right(true);
    } catch (e) {
      return Left(StorageFailure('Error guardando preferencia: ${e.toString()}'));
    }
  }

  /// Recupera preferencia de "Recordarme"
  Future<bool> getRememberMe() async {
    try {
      final value = await _storage.read(key: _rememberMeKey);
      return value == 'true';
    } catch (e) {
      return false;
    }
  }

  /// Guarda fecha del último login
  Future<Either<Failure, bool>> saveLastLogin(DateTime lastLogin) async {
    try {
      await _storage.write(
        key: _lastLoginKey,
        value: lastLogin.toIso8601String(),
      );
      return const Right(true);
    } catch (e) {
      return Left(StorageFailure('Error guardando último login: ${e.toString()}'));
    }
  }

  /// Recupera fecha del último login
  Future<DateTime?> getLastLogin() async {
    try {
      final value = await _storage.read(key: _lastLoginKey);
      return value != null ? DateTime.parse(value) : null;
    } catch (e) {
      return null;
    }
  }

  /// Limpia toda la sesión (logout completo)
  Future<Either<Failure, bool>> clearSession() async {
    try {
      await Future.wait([
        _storage.delete(key: _authTokenKey),
        _storage.delete(key: _userKey),
        _storage.delete(key: _refreshTokenKey),
        _storage.delete(key: _rememberMeKey),
        // No eliminamos _lastLoginKey para estadísticas
      ]);
      return const Right(true);
    } catch (e) {
      return Left(StorageFailure('Error limpiando sesión: ${e.toString()}'));
    }
  }

  /// Verifica si hay una sesión persistente válida
  Future<bool> hasValidSession() async {
    final tokenResult = await getAuthToken();
    final userResult = await getUser();
    final rememberMe = await getRememberMe();

    return tokenResult.fold(
      (failure) => false,
      (token) => userResult.fold(
        (failure) => false,
        (user) => token?.isValid == true &&
                  user != null &&
                  user.canLogin &&
                  rememberMe,
      ),
    );
  }

  // ========== DIAGNOSTIC METHODS ==========

  /// Obtiene información de diagnóstico del storage
  Future<Map<String, dynamic>> getStorageInfo() async {
    try {
      final hasToken = await _storage.containsKey(key: _authTokenKey);
      final hasUser = await _storage.containsKey(key: _userKey);
      final hasRefreshToken = await _storage.containsKey(key: _refreshTokenKey);
      final rememberMe = await getRememberMe();
      final lastLogin = await getLastLogin();

      return {
        'hasToken': hasToken,
        'hasUser': hasUser,
        'hasRefreshToken': hasRefreshToken,
        'rememberMe': rememberMe,
        'lastLogin': lastLogin?.toIso8601String(),
        'hasValidSession': await hasValidSession(),
        'timestamp': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      return {
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }

  /// Limpia completamente todo el storage (para testing/debug)
  Future<Either<Failure, bool>> clearAllStorage() async {
    try {
      await _storage.deleteAll();
      return const Right(true);
    } catch (e) {
      return Left(StorageFailure('Error limpiando storage: ${e.toString()}'));
    }
  }
}

/// Failure específico para operaciones de storage
class StorageFailure extends Failure {
  StorageFailure(super.message);
}