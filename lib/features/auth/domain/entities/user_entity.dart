import 'package:equatable/equatable.dart';

enum UserRole {
  admin('ADMIN'),
  gerente('GERENTE'),
  vendedor('VENDEDOR');

  const UserRole(this.value);
  final String value;

  static UserRole fromString(String value) {
    return UserRole.values.firstWhere(
      (role) => role.value == value,
      orElse: () => UserRole.vendedor,
    );
  }
}

enum UserStatus {
  registrado('REGISTRADO'),
  aprobado('APROBADO'),
  rechazado('RECHAZADO'),
  suspendido('SUSPENDIDO');

  const UserStatus(this.value);
  final String value;

  static UserStatus fromString(String value) {
    return UserStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => UserStatus.registrado,
    );
  }
}

class UserEntity extends Equatable {
  final String id;
  final String email;
  final String nombreCompleto;
  final String telefono;
  final UserRole rol;
  final UserStatus estado;
  final bool emailVerificado;
  final String? tiendaAsignada;
  final DateTime fechaRegistro;
  final DateTime? fechaAprobacion;

  const UserEntity({
    required this.id,
    required this.email,
    required this.nombreCompleto,
    required this.telefono,
    required this.rol,
    required this.estado,
    required this.emailVerificado,
    this.tiendaAsignada,
    required this.fechaRegistro,
    this.fechaAprobacion,
  });

  bool get isApproved => estado == UserStatus.aprobado;
  bool get canLogin => emailVerificado && isApproved;

  String get statusMessage {
    switch (estado) {
      case UserStatus.registrado:
        return 'Tu cuenta está esperando aprobación del administrador';
      case UserStatus.aprobado:
        return 'Cuenta activa';
      case UserStatus.rechazado:
        return 'Tu cuenta ha sido rechazada. Contacta al administrador';
      case UserStatus.suspendido:
        return 'Tu cuenta está suspendida temporalmente';
    }
  }

  String get roleDisplayName {
    switch (rol) {
      case UserRole.admin:
        return 'Administrador';
      case UserRole.gerente:
        return 'Gerente';
      case UserRole.vendedor:
        return 'Vendedor';
    }
  }

  @override
  List<Object?> get props => [
        id,
        email,
        nombreCompleto,
        telefono,
        rol,
        estado,
        emailVerificado,
        tiendaAsignada,
        fechaRegistro,
        fechaAprobacion,
      ];
}