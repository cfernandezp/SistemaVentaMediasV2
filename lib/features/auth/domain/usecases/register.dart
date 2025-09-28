import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';
import 'use_case.dart';

/// Use case para registrar un nuevo usuario en el sistema
/// Implementa CA-003, CA-004 de HU-001
class Register implements UseCase<User, RegisterParams> {
  final AuthRepository repository;

  const Register(this.repository);

  @override
  Future<Either<Failure, User>> call(RegisterParams params) async {
    return await repository.register(
      email: params.email,
      password: params.password,
      nombreCompleto: params.nombreCompleto,
    );
  }
}

/// Parámetros para el use case Register
class RegisterParams extends Equatable {
  final String email;
  final String password;
  final String nombreCompleto;

  const RegisterParams({
    required this.email,
    required this.password,
    required this.nombreCompleto,
  });

  @override
  List<Object> get props => [email, password, nombreCompleto];

  @override
  String toString() {
    return 'RegisterParams(email: $email, nombreCompleto: $nombreCompleto)';
  }

  /// Crea una copia con campos actualizados
  RegisterParams copyWith({
    String? email,
    String? password,
    String? nombreCompleto,
  }) {
    return RegisterParams(
      email: email ?? this.email,
      password: password ?? this.password,
      nombreCompleto: nombreCompleto ?? this.nombreCompleto,
    );
  }

  /// Factory para crear desde Map (útil para testing)
  factory RegisterParams.fromMap(Map<String, dynamic> map) {
    return RegisterParams(
      email: map['email'] as String,
      password: map['password'] as String,
      nombreCompleto: map['nombreCompleto'] as String,
    );
  }

  /// Convierte a Map (útil para logging/debugging)
  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'nombreCompleto': nombreCompleto,
      // NO incluir password por seguridad
    };
  }
}