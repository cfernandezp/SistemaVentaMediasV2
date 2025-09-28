import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/user.dart';

/// Repository abstracto para autenticación
/// Define los contratos que debe cumplir la implementación
abstract class AuthRepository {
  // ========== MÉTODOS PARA HU-001: REGISTRO ==========

  /// Registra un nuevo usuario en el sistema
  /// Implementa CA-003, CA-004 de HU-001
  Future<Either<Failure, User>> register({
    required String email,
    required String password,
    required String nombreCompleto,
  });

  /// Confirma el email del usuario con el token
  /// Implementa CA-005, CA-006 de HU-001
  Future<Either<Failure, User>> confirmEmail({
    required String token,
  });

  /// Reenvía el email de confirmación
  /// Implementa CA-007 de HU-001
  Future<Either<Failure, void>> resendConfirmationEmail({
    required String email,
  });

  // ========== MÉTODOS PARA HU-002: LOGIN ==========

  /// Inicia sesión del usuario
  /// Implementa CA-003, CA-004, CA-005, CA-006, CA-007, CA-008, CA-009 de HU-002
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
    bool rememberMe = false,
  });

  /// Verifica si el token actual es válido
  /// Implementa CA-012 de HU-002
  Future<Either<Failure, User>> verifyToken();

  /// Obtiene el usuario actual desde el token guardado
  /// Implementa CA-011 de HU-002
  Future<Either<Failure, User?>> getCurrentUser();

  // ========== MÉTODOS PARA HU-003: LOGOUT ==========

  /// Cierra la sesión del usuario
  Future<Either<Failure, void>> logout();

  // ========== MÉTODOS PARA HU-004: RECUPERAR CONTRASEÑA ==========

  /// Solicita recuperación de contraseña
  Future<Either<Failure, void>> requestPasswordReset({
    required String email,
  });

  /// Restablece la contraseña con el token
  Future<Either<Failure, void>> resetPassword({
    required String token,
    required String newPassword,
  });

  // ========== MÉTODOS DE GESTIÓN DE SESIÓN ==========

  /// Verifica si hay una sesión activa
  Future<Either<Failure, bool>> isAuthenticated();

  /// Refresca el token de autenticación
  Future<Either<Failure, User>> refreshToken();

  /// Limpia todos los datos de sesión
  Future<Either<Failure, void>> clearSession();

  // ========== MÉTODOS DE ALMACENAMIENTO LOCAL ==========

  /// Guarda el token de autenticación
  Future<Either<Failure, void>> saveAuthToken(String token);

  /// Obtiene el token de autenticación guardado
  Future<Either<Failure, String?>> getAuthToken();

  /// Remueve el token de autenticación
  Future<Either<Failure, void>> removeAuthToken();

  /// Guarda los datos del usuario
  Future<Either<Failure, void>> saveUserData(User user);

  /// Obtiene los datos del usuario guardados
  Future<Either<Failure, User?>> getUserData();

  /// Remueve los datos del usuario
  Future<Either<Failure, void>> removeUserData();

  // ========== MÉTODOS DE VALIDACIÓN ==========

  /// Valida el formato del email
  Either<Failure, void> validateEmail(String email);

  /// Valida la fortaleza de la contraseña
  Either<Failure, void> validatePassword(String password);

  /// Valida el nombre completo
  Either<Failure, void> validateFullName(String fullName);

  /// Verifica si un email ya está registrado (sin hacer la petición real)
  Future<Either<Failure, bool>> checkEmailExists(String email);
}