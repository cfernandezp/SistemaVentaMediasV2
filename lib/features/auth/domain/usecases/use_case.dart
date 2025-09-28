import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';

/// Clase base abstracta para todos los use cases
/// Sigue el patrón Clean Architecture donde cada use case tiene una sola responsabilidad
abstract class UseCase<Type, Params> {
  /// Ejecuta el use case
  /// [params] - Parámetros necesarios para la ejecución
  /// Retorna [Either<Failure, Type>] donde:
  /// - Left(Failure): Error durante la ejecución
  /// - Right(Type): Resultado exitoso
  Future<Either<Failure, Type>> call(Params params);
}

/// Use case sin parámetros
abstract class NoParamsUseCase<Type> {
  /// Ejecuta el use case sin parámetros
  Future<Either<Failure, Type>> call();
}

/// Clase para representar que no se necesitan parámetros
class NoParams {
  const NoParams();
}