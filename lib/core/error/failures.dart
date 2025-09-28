import 'package:equatable/equatable.dart';

import 'exceptions.dart';

abstract class Failure extends Equatable {
  final String message;
  final int? statusCode;

  const Failure(this.message, {this.statusCode});

  @override
  List<Object?> get props => [message, statusCode];
}

class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.statusCode});
}

class ConnectionFailure extends Failure {
  const ConnectionFailure(super.message, {super.statusCode});
}

class CacheFailure extends Failure {
  const CacheFailure(super.message, {super.statusCode});
}

class ValidationFailure extends Failure {
  final Map<String, String>? fieldErrors;

  const ValidationFailure(super.message, {super.statusCode, this.fieldErrors});

  @override
  List<Object?> get props => [message, statusCode, fieldErrors];
}

class AuthFailure extends Failure {
  final String? code;

  const AuthFailure(super.message, {super.statusCode, this.code});

  @override
  List<Object?> get props => [message, statusCode, code];
}

class TokenExpiredFailure extends Failure {
  const TokenExpiredFailure(super.message, {super.statusCode});
}

// Factory para mapear excepciones a failures
class FailureMapper {
  static Failure mapExceptionToFailure(Exception exception) {
    switch (exception.runtimeType) {
      case ServerException:
        final serverEx = exception as ServerException;
        return ServerFailure(serverEx.message, statusCode: serverEx.statusCode);

      case ConnectionException:
        final connectionEx = exception as ConnectionException;
        return ConnectionFailure(connectionEx.message);

      case CacheException:
        final cacheEx = exception as CacheException;
        return CacheFailure(cacheEx.message);

      case ValidationException:
        final validationEx = exception as ValidationException;
        return ValidationFailure(
          validationEx.message,
          fieldErrors: validationEx.fieldErrors,
        );

      case AuthException:
        final authEx = exception as AuthException;
        return AuthFailure(authEx.message, code: authEx.code);

      case TokenExpiredException:
        final tokenEx = exception as TokenExpiredException;
        return TokenExpiredFailure(tokenEx.message);

      default:
        return ServerFailure('Error desconocido: ${exception.toString()}');
    }
  }
}