import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';
import 'use_case.dart';

/// Use case para confirmar el email del usuario
/// Implementa CA-005, CA-006 de HU-001
class ConfirmEmail implements UseCase<User, ConfirmEmailParams> {
  final AuthRepository repository;

  const ConfirmEmail(this.repository);

  @override
  Future<Either<Failure, User>> call(ConfirmEmailParams params) async {
    return await repository.confirmEmail(token: params.token);
  }
}

/// Parámetros para el use case ConfirmEmail
class ConfirmEmailParams extends Equatable {
  final String token;

  const ConfirmEmailParams({required this.token});

  @override
  List<Object> get props => [token];

  @override
  String toString() {
    // Por seguridad, no mostrar el token completo en logs
    final maskedToken = token.length > 8
        ? '${token.substring(0, 4)}...${token.substring(token.length - 4)}'
        : '***';
    return 'ConfirmEmailParams(token: $maskedToken)';
  }

  /// Crea una copia con campos actualizados
  ConfirmEmailParams copyWith({String? token}) {
    return ConfirmEmailParams(token: token ?? this.token);
  }

  /// Factory para crear desde Map (útil para testing)
  factory ConfirmEmailParams.fromMap(Map<String, dynamic> map) {
    return ConfirmEmailParams(token: map['token'] as String);
  }

  /// Convierte a Map (útil para debugging - sin exponer token completo)
  Map<String, dynamic> toMap() {
    return {
      'hasToken': token.isNotEmpty,
      'tokenLength': token.length,
    };
  }

  /// Valida que el token tenga el formato esperado
  bool get isValidFormat {
    if (token.isEmpty) return false;

    // Validar formato UUID (ejemplo: xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx)
    final uuidRegex = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    );

    return uuidRegex.hasMatch(token);
  }
}