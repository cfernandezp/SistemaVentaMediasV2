import 'package:equatable/equatable.dart';

// Enumeraciones según especificaciones HU-001 y HU-002
enum UserRole {
  admin('ADMIN'),
  gerente('GERENTE'),
  vendedor('VENDEDOR');

  const UserRole(this.value);
  final String value;

  static UserRole fromString(String? value) {
    switch (value?.toUpperCase()) {
      case 'ADMIN':
        return UserRole.admin;
      case 'GERENTE':
        return UserRole.gerente;
      case 'VENDEDOR':
        return UserRole.vendedor;
      default:
        throw ArgumentError('Rol de usuario inválido: $value');
    }
  }

  static UserRole? fromStringNullable(String? value) {
    try {
      return fromString(value);
    } catch (e) {
      return null;
    }
  }

  @override
  String toString() => value;
}

enum UserStatus {
  registrado('REGISTRADO'),
  aprobado('APROBADO'),
  rechazado('RECHAZADO'),
  suspendido('SUSPENDIDO');

  const UserStatus(this.value);
  final String value;

  static UserStatus fromString(String value) {
    switch (value.toUpperCase()) {
      case 'REGISTRADO':
        return UserStatus.registrado;
      case 'APROBADO':
        return UserStatus.aprobado;
      case 'RECHAZADO':
        return UserStatus.rechazado;
      case 'SUSPENDIDO':
        return UserStatus.suspendido;
      default:
        throw ArgumentError('Estado de usuario inválido: $value');
    }
  }

  @override
  String toString() => value;
}

// Entity User según especificaciones HU-001
class User extends Equatable {
  final String id;
  final String email;
  final String nombreCompleto;
  final UserRole? rol;
  final UserStatus estado;
  final bool emailVerificado;
  final String? tokenConfirmacion;
  final DateTime? tokenExpiracion;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? tiendaId; // Para futura implementación de tiendas

  const User({
    required this.id,
    required this.email,
    required this.nombreCompleto,
    this.rol,
    required this.estado,
    required this.emailVerificado,
    this.tokenConfirmacion,
    this.tokenExpiracion,
    required this.createdAt,
    required this.updatedAt,
    this.tiendaId,
  });

  @override
  List<Object?> get props => [
        id,
        email,
        nombreCompleto,
        rol,
        estado,
        emailVerificado,
        tokenConfirmacion,
        tokenExpiracion,
        createdAt,
        updatedAt,
        tiendaId,
      ];

  // Métodos de lógica de negocio según especificaciones

  /// Verifica si el usuario puede hacer login según CA-003, CA-006, CA-007, CA-008, CA-009
  bool get canLogin {
    return emailVerificado && estado == UserStatus.aprobado;
  }

  /// Verifica si el usuario necesita confirmación de email según CA-006
  bool get needsEmailConfirmation {
    return !emailVerificado;
  }

  /// Verifica si el usuario está esperando aprobación según CA-007
  bool get isWaitingApproval {
    return emailVerificado && estado == UserStatus.registrado;
  }

  /// Verifica si el usuario fue rechazado según CA-008
  bool get isRejected {
    return estado == UserStatus.rechazado;
  }

  /// Verifica si el usuario está suspendido según CA-009
  bool get isSuspended {
    return estado == UserStatus.suspendido;
  }

  /// Verifica si el token de confirmación está vigente
  bool get hasValidConfirmationToken {
    if (tokenConfirmacion == null || tokenExpiracion == null) {
      return false;
    }
    return DateTime.now().isBefore(tokenExpiracion!);
  }

  /// Obtiene el mensaje de error apropiado para el login según el estado
  String get loginErrorMessage {
    if (!emailVerificado) {
      return 'Debes confirmar tu email antes de iniciar sesión';
    }

    switch (estado) {
      case UserStatus.registrado:
        return 'Tu cuenta está esperando aprobación del administrador';
      case UserStatus.rechazado:
        return 'Tu cuenta ha sido rechazada. Contacta al administrador';
      case UserStatus.suspendido:
        return 'Tu cuenta está suspendida temporalmente';
      case UserStatus.aprobado:
        return 'Email o contraseña incorrectos';
    }
  }

  /// Verifica si el usuario puede acceder a una tienda específica (para futura implementación)
  bool canAccessTienda(String tiendaId) {
    return rol == UserRole.admin || this.tiendaId == tiendaId;
  }

  /// Obtiene el dashboard route según el rol del usuario (CA-003)
  String get dashboardRoute {
    switch (rol) {
      case UserRole.admin:
        return '/admin';
      case UserRole.gerente:
        return '/gerente';
      case UserRole.vendedor:
        return '/vendedor';
      case null:
        throw StateError('Usuario sin rol asignado no puede hacer login');
    }
  }

  /// Crea una copia del usuario con campos actualizados
  User copyWith({
    String? id,
    String? email,
    String? nombreCompleto,
    UserRole? rol,
    UserStatus? estado,
    bool? emailVerificado,
    String? tokenConfirmacion,
    DateTime? tokenExpiracion,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? tiendaId,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      nombreCompleto: nombreCompleto ?? this.nombreCompleto,
      rol: rol ?? this.rol,
      estado: estado ?? this.estado,
      emailVerificado: emailVerificado ?? this.emailVerificado,
      tokenConfirmacion: tokenConfirmacion ?? this.tokenConfirmacion,
      tokenExpiracion: tokenExpiracion ?? this.tokenExpiracion,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      tiendaId: tiendaId ?? this.tiendaId,
    );
  }

  @override
  String toString() {
    return 'User(id: $id, email: $email, nombreCompleto: $nombreCompleto, rol: $rol, estado: $estado)';
  }
}