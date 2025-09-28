import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../models/user_model.dart';

/// Datasource abstracto para operaciones remotas de autenticación
abstract class AuthRemoteDataSource {
  /// Registra un nuevo usuario
  Future<UserModel> register({
    required String email,
    required String password,
    required String nombreCompleto,
  });

  /// Confirma el email del usuario
  Future<UserModel> confirmEmail({required String token});

  /// Reenvía el email de confirmación
  Future<void> resendConfirmationEmail({required String email});

  /// Inicia sesión del usuario
  Future<UserModel> login({
    required String email,
    required String password,
    bool rememberMe = false,
  });

  /// Verifica si el token es válido
  Future<UserModel> verifyToken({required String token});

  /// Cierra la sesión del usuario
  Future<void> logout({required String token});

  /// Solicita recuperación de contraseña
  Future<void> requestPasswordReset({required String email});

  /// Restablece la contraseña
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  });

  /// Verifica si un email ya existe
  Future<bool> checkEmailExists({required String email});
}

/// Implementación del datasource usando Supabase Edge Functions
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;

  const AuthRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<UserModel> register({
    required String email,
    required String password,
    required String nombreCompleto,
  }) async {
    try {
      // Generar token de confirmación UUID
      final tokenConfirmacion = _generateConfirmationToken();
      final tokenExpiracion = DateTime.now().add(const Duration(hours: 24));

      // Preparar el modelo para registro
      final userModel = UserModel.forRegistration(
        email: email.toLowerCase().trim(),
        nombreCompleto: nombreCompleto.trim(),
        passwordHash: password, // El Edge Function se encargará del hash
        tokenConfirmacion: tokenConfirmacion,
        tokenExpiracion: tokenExpiracion,
      );

      // Llamar Edge Function de registro
      final response = await apiClient.callEdgeFunction(
        'auth/register',
        userModel.toRegistrationJson(passwordHash: password),
      );

      // Validar respuesta exitosa
      if (!response.containsKey('success') || response['success'] != true) {
        throw ServerException(
          response['message'] ?? 'Error en el registro',
          statusCode: response['status'] as int?,
        );
      }

      // Extraer datos del usuario creado
      final userData = response['data']['user'] as Map<String, dynamic>;
      return UserModel.fromJson(userData);
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Error al registrar usuario: ${e.toString()}');
    }
  }

  @override
  Future<UserModel> confirmEmail({required String token}) async {
    try {
      final response = await apiClient.callEdgeFunction(
        'auth/confirm-email',
        {'token_confirmacion': token},
      );

      if (!response.containsKey('success') || response['success'] != true) {
        throw ServerException(
          response['message'] ?? 'Token de confirmación inválido',
          statusCode: response['status'] as int?,
        );
      }

      final userData = response['data']['user'] as Map<String, dynamic>;
      return UserModel.fromJson(userData);
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Error al confirmar email: ${e.toString()}');
    }
  }

  @override
  Future<void> resendConfirmationEmail({required String email}) async {
    try {
      final response = await apiClient.callEdgeFunction(
        'auth/resend-confirmation',
        {'email': email.toLowerCase().trim()},
      );

      if (!response.containsKey('success') || response['success'] != true) {
        throw ServerException(
          response['message'] ?? 'Error al reenviar confirmación',
          statusCode: response['status'] as int?,
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Error al reenviar confirmación: ${e.toString()}');
    }
  }

  @override
  Future<UserModel> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    try {
      final response = await apiClient.callEdgeFunction(
        'auth/login',
        {
          'email': email.toLowerCase().trim(),
          'password': password,
          'remember_me': rememberMe,
        },
      );

      if (!response.containsKey('success') || response['success'] != true) {
        final errorCode = response['error_code'] as String?;
        String message = response['message'] ?? 'Error de autenticación';

        // Mapear códigos de error específicos según los criterios de aceptación
        switch (errorCode) {
          case 'EMAIL_NOT_VERIFIED':
            message = 'Debes confirmar tu email antes de iniciar sesión';
            break;
          case 'USER_NOT_APPROVED':
            message = 'Tu cuenta está esperando aprobación del administrador';
            break;
          case 'USER_REJECTED':
            message = 'Tu cuenta ha sido rechazada. Contacta al administrador';
            break;
          case 'USER_SUSPENDED':
            message = 'Tu cuenta está suspendida temporalmente';
            break;
          case 'INVALID_CREDENTIALS':
            message = 'Email o contraseña incorrectos';
            break;
        }

        throw AuthException(message, code: errorCode);
      }

      // Extraer token y datos del usuario
      final authToken = response['data']['token'] as String;
      final userData = response['data']['user'] as Map<String, dynamic>;

      // Configurar el token en el cliente API
      apiClient.setAuthToken(authToken);

      return UserModel.fromJson(userData);
    } catch (e) {
      if (e is AuthException || e is ServerException) rethrow;
      throw ServerException('Error al iniciar sesión: ${e.toString()}');
    }
  }

  @override
  Future<UserModel> verifyToken({required String token}) async {
    try {
      // Configurar el token en el cliente
      apiClient.setAuthToken(token);

      final response = await apiClient.callEdgeFunction(
        'auth/verify-token',
        {},
      );

      if (!response.containsKey('success') || response['success'] != true) {
        throw TokenExpiredException(
          response['message'] ?? 'Token expirado o inválido',
        );
      }

      final userData = response['data']['user'] as Map<String, dynamic>;
      return UserModel.fromJson(userData);
    } catch (e) {
      if (e is TokenExpiredException || e is ServerException) rethrow;
      throw TokenExpiredException('Error al verificar token: ${e.toString()}');
    }
  }

  @override
  Future<void> logout({required String token}) async {
    try {
      apiClient.setAuthToken(token);

      await apiClient.callEdgeFunction('auth/logout', {});

      // Remover el token del cliente
      apiClient.removeAuthToken();
    } catch (e) {
      // El logout siempre debe completarse, incluso si hay error en el servidor
      apiClient.removeAuthToken();

      if (e is ServerException) rethrow;
      throw ServerException('Error al cerrar sesión: ${e.toString()}');
    }
  }

  @override
  Future<void> requestPasswordReset({required String email}) async {
    try {
      final response = await apiClient.callEdgeFunction(
        'auth/forgot-password',
        {'email': email.toLowerCase().trim()},
      );

      if (!response.containsKey('success') || response['success'] != true) {
        throw ServerException(
          response['message'] ?? 'Error al solicitar recuperación',
          statusCode: response['status'] as int?,
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Error al solicitar recuperación: ${e.toString()}');
    }
  }

  @override
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      final response = await apiClient.callEdgeFunction(
        'auth/reset-password',
        {
          'token': token,
          'new_password': newPassword,
        },
      );

      if (!response.containsKey('success') || response['success'] != true) {
        throw ServerException(
          response['message'] ?? 'Error al restablecer contraseña',
          statusCode: response['status'] as int?,
        );
      }
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Error al restablecer contraseña: ${e.toString()}');
    }
  }

  @override
  Future<bool> checkEmailExists({required String email}) async {
    try {
      final response = await apiClient.callEdgeFunction(
        'auth/check-email',
        {'email': email.toLowerCase().trim()},
      );

      return response['data']['exists'] as bool? ?? false;
    } catch (e) {
      // Si hay error al verificar, asumir que el email no existe
      return false;
    }
  }

  /// Genera un token de confirmación UUID v4
  String _generateConfirmationToken() {
    // En una implementación real, usarías un paquete como 'uuid'
    // Por ahora, genero un token simple para la estructura
    final now = DateTime.now().millisecondsSinceEpoch;
    return 'token_$now'; // Placeholder - reemplazar con UUID real
  }
}