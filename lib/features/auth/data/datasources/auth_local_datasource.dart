import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/user_model.dart';

/// Datasource abstracto para operaciones locales de autenticación
abstract class AuthLocalDataSource {
  /// Cachea los datos del usuario
  Future<void> cacheUser(UserModel user);

  /// Obtiene los datos del usuario en caché
  Future<UserModel?> getCachedUser();

  /// Remueve los datos del usuario en caché
  Future<void> removeCachedUser();

  /// Guarda el token de autenticación de forma segura
  Future<void> saveAuthToken(String token);

  /// Obtiene el token de autenticación guardado
  Future<String?> getAuthToken();

  /// Remueve el token de autenticación
  Future<void> removeAuthToken();

  /// Guarda la preferencia "Recordarme"
  Future<void> saveRememberMe(bool rememberMe);

  /// Obtiene la preferencia "Recordarme"
  Future<bool> getRememberMe();

  /// Limpia todas las preferencias de autenticación
  Future<void> clearAuthData();

  /// Verifica si hay datos de autenticación guardados
  Future<bool> hasAuthData();

  /// Guarda la última fecha de login
  Future<void> saveLastLoginDate();

  /// Obtiene la última fecha de login
  Future<DateTime?> getLastLoginDate();

  /// Incrementa el contador de intentos de login fallidos
  Future<void> incrementFailedLoginAttempts(String email);

  /// Obtiene el número de intentos de login fallidos
  Future<int> getFailedLoginAttempts(String email);

  /// Limpia los intentos de login fallidos
  Future<void> clearFailedLoginAttempts(String email);

  /// Verifica si el usuario está bloqueado por intentos fallidos
  Future<bool> isUserBlocked(String email);
}

/// Implementación del datasource local usando SharedPreferences y SecureStorage
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SharedPreferences sharedPreferences;
  final FlutterSecureStorage secureStorage;

  const AuthLocalDataSourceImpl({
    required this.sharedPreferences,
    required this.secureStorage,
  });

  @override
  Future<void> cacheUser(UserModel user) async {
    try {
      final userJson = json.encode(user.toJson());
      await sharedPreferences.setString(AppConstants.userKey, userJson);
    } catch (e) {
      throw CacheException('Error al guardar datos del usuario: ${e.toString()}');
    }
  }

  @override
  Future<UserModel?> getCachedUser() async {
    try {
      final userJson = sharedPreferences.getString(AppConstants.userKey);

      if (userJson == null) {
        return null;
      }

      final userMap = json.decode(userJson) as Map<String, dynamic>;
      return UserModel.fromJson(userMap);
    } catch (e) {
      throw CacheException('Error al leer datos del usuario: ${e.toString()}');
    }
  }

  @override
  Future<void> removeCachedUser() async {
    try {
      await sharedPreferences.remove(AppConstants.userKey);
    } catch (e) {
      throw CacheException('Error al eliminar datos del usuario: ${e.toString()}');
    }
  }

  @override
  Future<void> saveAuthToken(String token) async {
    try {
      await secureStorage.write(key: AppConstants.tokenKey, value: token);
    } catch (e) {
      throw CacheException('Error al guardar token: ${e.toString()}');
    }
  }

  @override
  Future<String?> getAuthToken() async {
    try {
      return await secureStorage.read(key: AppConstants.tokenKey);
    } catch (e) {
      throw CacheException('Error al leer token: ${e.toString()}');
    }
  }

  @override
  Future<void> removeAuthToken() async {
    try {
      await secureStorage.delete(key: AppConstants.tokenKey);
    } catch (e) {
      throw CacheException('Error al eliminar token: ${e.toString()}');
    }
  }

  @override
  Future<void> saveRememberMe(bool rememberMe) async {
    try {
      await sharedPreferences.setBool(AppConstants.rememberMeKey, rememberMe);
    } catch (e) {
      throw CacheException('Error al guardar preferencia: ${e.toString()}');
    }
  }

  @override
  Future<bool> getRememberMe() async {
    try {
      return sharedPreferences.getBool(AppConstants.rememberMeKey) ?? false;
    } catch (e) {
      throw CacheException('Error al leer preferencia: ${e.toString()}');
    }
  }

  @override
  Future<void> clearAuthData() async {
    try {
      await Future.wait([
        removeCachedUser(),
        removeAuthToken(),
        sharedPreferences.remove(AppConstants.rememberMeKey),
      ]);
    } catch (e) {
      throw CacheException('Error al limpiar datos de autenticación: ${e.toString()}');
    }
  }

  @override
  Future<bool> hasAuthData() async {
    try {
      final token = await getAuthToken();
      final user = await getCachedUser();

      return token != null && user != null;
    } catch (e) {
      return false;
    }
  }

  // Métodos adicionales de utilidad

  /// Guarda la última fecha de login
  Future<void> saveLastLoginDate() async {
    try {
      final now = DateTime.now().toIso8601String();
      await sharedPreferences.setString('last_login_date', now);
    } catch (e) {
      throw CacheException('Error al guardar fecha de login: ${e.toString()}');
    }
  }

  /// Obtiene la última fecha de login
  Future<DateTime?> getLastLoginDate() async {
    try {
      final dateString = sharedPreferences.getString('last_login_date');
      if (dateString == null) return null;

      return DateTime.parse(dateString);
    } catch (e) {
      return null;
    }
  }

  /// Incrementa el contador de intentos de login fallidos
  Future<void> incrementFailedLoginAttempts(String email) async {
    try {
      final key = 'failed_attempts_$email';
      final currentAttempts = sharedPreferences.getInt(key) ?? 0;
      await sharedPreferences.setInt(key, currentAttempts + 1);

      // Guardar timestamp del último intento fallido
      final timestampKey = 'failed_attempts_timestamp_$email';
      await sharedPreferences.setString(
        timestampKey,
        DateTime.now().toIso8601String(),
      );
    } catch (e) {
      throw CacheException('Error al registrar intento fallido: ${e.toString()}');
    }
  }

  /// Obtiene el número de intentos de login fallidos
  Future<int> getFailedLoginAttempts(String email) async {
    try {
      final key = 'failed_attempts_$email';
      return sharedPreferences.getInt(key) ?? 0;
    } catch (e) {
      return 0;
    }
  }

  /// Limpia los intentos de login fallidos
  Future<void> clearFailedLoginAttempts(String email) async {
    try {
      final attemptsKey = 'failed_attempts_$email';
      final timestampKey = 'failed_attempts_timestamp_$email';

      await Future.wait([
        sharedPreferences.remove(attemptsKey),
        sharedPreferences.remove(timestampKey),
      ]);
    } catch (e) {
      throw CacheException('Error al limpiar intentos fallidos: ${e.toString()}');
    }
  }

  /// Verifica si el usuario está bloqueado por intentos fallidos
  Future<bool> isUserBlocked(String email) async {
    try {
      final attempts = await getFailedLoginAttempts(email);
      if (attempts < 5) return false; // Máximo 5 intentos

      final timestampKey = 'failed_attempts_timestamp_$email';
      final timestampString = sharedPreferences.getString(timestampKey);
      if (timestampString == null) return false;

      final lastAttempt = DateTime.parse(timestampString);
      final now = DateTime.now();
      final difference = now.difference(lastAttempt);

      // Bloqueo por 15 minutos
      return difference.inMinutes < 15;
    } catch (e) {
      return false;
    }
  }

  /// Guarda configuraciones de la aplicación
  Future<void> saveAppConfig(Map<String, dynamic> config) async {
    try {
      final configJson = json.encode(config);
      await sharedPreferences.setString('app_config', configJson);
    } catch (e) {
      throw CacheException('Error al guardar configuración: ${e.toString()}');
    }
  }

  /// Obtiene configuraciones de la aplicación
  Future<Map<String, dynamic>?> getAppConfig() async {
    try {
      final configJson = sharedPreferences.getString('app_config');
      if (configJson == null) return null;

      return json.decode(configJson) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }
}