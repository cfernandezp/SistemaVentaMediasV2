import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../repositories/auth_repository.dart';
import 'use_case.dart';

/// Use case para reenviar el email de confirmación
/// Implementa CA-007 de HU-001
class ResendConfirmationEmail implements UseCase<void, ResendConfirmationEmailParams> {
  final AuthRepository repository;

  const ResendConfirmationEmail(this.repository);

  @override
  Future<Either<Failure, void>> call(ResendConfirmationEmailParams params) async {
    return await repository.resendConfirmationEmail(email: params.email);
  }
}

/// Parámetros para el use case ResendConfirmationEmail
class ResendConfirmationEmailParams extends Equatable {
  final String email;

  const ResendConfirmationEmailParams({required this.email});

  @override
  List<Object> get props => [email];

  @override
  String toString() {
    return 'ResendConfirmationEmailParams(email: $email)';
  }

  /// Crea una copia con campos actualizados
  ResendConfirmationEmailParams copyWith({String? email}) {
    return ResendConfirmationEmailParams(email: email ?? this.email);
  }

  /// Factory para crear desde Map (útil para testing)
  factory ResendConfirmationEmailParams.fromMap(Map<String, dynamic> map) {
    return ResendConfirmationEmailParams(email: map['email'] as String);
  }

  /// Convierte a Map (útil para logging/debugging)
  Map<String, dynamic> toMap() {
    return {'email': email};
  }

  /// Valida que el email tenga el formato correcto
  bool get isValidEmail {
    if (email.isEmpty) return false;

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    return emailRegex.hasMatch(email);
  }

  /// Obtiene el dominio del email
  String? get domain {
    if (!isValidEmail) return null;

    final parts = email.split('@');
    return parts.length == 2 ? parts[1] : null;
  }

  /// Obtiene el nombre de usuario del email
  String? get username {
    if (!isValidEmail) return null;

    final parts = email.split('@');
    return parts.length == 2 ? parts[0] : null;
  }
}