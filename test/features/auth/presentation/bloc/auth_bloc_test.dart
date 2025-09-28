import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mockito/mockito.dart';
import 'package:dartz/dartz.dart';
import 'package:sistema_medias_flutter/features/auth/domain/entities/user.dart';
import 'package:sistema_medias_flutter/features/auth/domain/entities/login_request.dart';
import 'package:sistema_medias_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sistema_medias_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:sistema_medias_flutter/features/auth/presentation/bloc/auth_state.dart';

/// Test Suite Completo de Functional Testing para AuthBloc
/// Verifica todos los flujos de usuario según CA-001 a CA-012
void main() {
  group('🔧 FUNCTIONAL TESTING - AuthBloc', () {
    late AuthBloc authBloc;
    late MockAuthRepository mockAuthRepository;
    late MockLoginUseCase mockLoginUseCase;

    setUp(() {
      mockAuthRepository = MockAuthRepository();
      mockLoginUseCase = MockLoginUseCase();
      authBloc = AuthBloc(
        authRepository: mockAuthRepository,
        loginUseCase: mockLoginUseCase,
      );
    });

    tearDown(() {
      authBloc.close();
    });

    // ======== LOGIN EXITOSO POR ROLES ========
    group('✅ Login Exitoso por Roles', () {

      blocTest<AuthBloc, AuthState>(
        'CA-001: ADMIN login exitoso debe redirigir a /admin',
        build: () {
          final adminUser = createUser(
            rol: UserRole.admin,
            estado: UserStatus.aprobado,
            emailVerificado: true,
          );

          when(mockLoginUseCase(any))
            .thenAnswer((_) async => Right(adminUser));

          return authBloc;
        },
        act: (bloc) => bloc.add(AuthLoginRequested(
          email: 'admin@test.com',
          password: 'admin123',
          rememberMe: false,
        )),
        expect: () => [
          const AuthLoginLoading(),
          isA<AuthLoginSuccess>()
            .having((state) => state.user.rol, 'rol', UserRole.admin)
            .having((state) => state.redirectRoute, 'redirectRoute', '/admin'),
        ],
        verify: (_) {
          verify(mockLoginUseCase(any)).called(1);
        },
      );

      blocTest<AuthBloc, AuthState>(
        'CA-002: GERENTE login exitoso debe redirigir a /gerente',
        build: () {
          final gerenteUser = createUser(
            rol: UserRole.gerente,
            estado: UserStatus.aprobado,
            emailVerificado: true,
            tiendaId: 'tienda1',
          );

          when(mockLoginUseCase(any))
            .thenAnswer((_) async => Right(gerenteUser));

          return authBloc;
        },
        act: (bloc) => bloc.add(AuthLoginRequested(
          email: 'gerente@test.com',
          password: 'gerente123',
          rememberMe: false,
        )),
        expect: () => [
          const AuthLoginLoading(),
          isA<AuthLoginSuccess>()
            .having((state) => state.user.rol, 'rol', UserRole.gerente)
            .having((state) => state.redirectRoute, 'redirectRoute', '/gerente')
            .having((state) => state.user.tiendaId, 'tiendaId', 'tienda1'),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'CA-003: VENDEDOR login exitoso debe redirigir a /vendedor',
        build: () {
          final vendedorUser = createUser(
            rol: UserRole.vendedor,
            estado: UserStatus.aprobado,
            emailVerificado: true,
            tiendaId: 'tienda1',
          );

          when(mockLoginUseCase(any))
            .thenAnswer((_) async => Right(vendedorUser));

          return authBloc;
        },
        act: (bloc) => bloc.add(AuthLoginRequested(
          email: 'vendedor@test.com',
          password: 'vendedor123',
          rememberMe: false,
        )),
        expect: () => [
          const AuthLoginLoading(),
          isA<AuthLoginSuccess>()
            .having((state) => state.user.rol, 'rol', UserRole.vendedor)
            .having((state) => state.redirectRoute, 'redirectRoute', '/vendedor')
            .having((state) => state.user.tiendaId, 'tiendaId', 'tienda1'),
        ],
      );
    });

    // ======== FUNCIÓN RECORDARME ========
    group('💾 Función "Recordarme"', () {

      blocTest<AuthBloc, AuthState>(
        'CA-004: Recordarme=true debe configurar persistencia por 30 días',
        build: () {
          final user = createUser();
          when(mockLoginUseCase(any))
            .thenAnswer((_) async => Right(user));
          when(mockAuthRepository.setRememberDuration(30))
            .thenAnswer((_) async => {});

          return authBloc;
        },
        act: (bloc) => bloc.add(AuthLoginRequested(
          email: 'test@test.com',
          password: 'password123',
          rememberMe: true,
        )),
        expect: () => [
          const AuthLoginLoading(),
          isA<AuthLoginSuccess>()
            .having((state) => state.rememberMeEnabled, 'rememberMe', true),
        ],
        verify: (_) {
          verify(mockAuthRepository.setRememberDuration(30)).called(1);
        },
      );

      blocTest<AuthBloc, AuthState>(
        'CA-005: Recordarme=false debe usar sesión temporal',
        build: () {
          final user = createUser();
          when(mockLoginUseCase(any))
            .thenAnswer((_) async => Right(user));
          when(mockAuthRepository.setTemporarySession())
            .thenAnswer((_) async => {});

          return authBloc;
        },
        act: (bloc) => bloc.add(AuthLoginRequested(
          email: 'test@test.com',
          password: 'password123',
          rememberMe: false,
        )),
        expect: () => [
          const AuthLoginLoading(),
          isA<AuthLoginSuccess>()
            .having((state) => state.rememberMeEnabled, 'rememberMe', false),
        ],
        verify: (_) {
          verify(mockAuthRepository.setTemporarySession()).called(1);
        },
      );
    });

    // ======== LOGOUT SEGURO ========
    group('🚪 Logout Seguro', () {

      blocTest<AuthBloc, AuthState>(
        'CA-006: Logout debe invalidar token y limpiar storage',
        build: () {
          when(mockAuthRepository.logout())
            .thenAnswer((_) async => const Right(unit));
          when(mockAuthRepository.clearSecureStorage())
            .thenAnswer((_) async => {});
          when(mockAuthRepository.invalidateCurrentToken())
            .thenAnswer((_) async => {});

          return authBloc;
        },
        seed: () => AuthAuthenticated(
          user: createUser(),
          token: 'valid_token',
        ),
        act: (bloc) => bloc.add(AuthLogoutRequested()),
        expect: () => [
          const AuthLogoutLoading(),
          const AuthLogoutSuccess(),
          const AuthInitial(),
        ],
        verify: (_) {
          verify(mockAuthRepository.logout()).called(1);
          verify(mockAuthRepository.clearSecureStorage()).called(1);
          verify(mockAuthRepository.invalidateCurrentToken()).called(1);
        },
      );
    });

    // ======== TOKEN REFRESH AUTOMÁTICO ========
    group('🔄 Token Refresh Automático', () {

      blocTest<AuthBloc, AuthState>(
        'CA-007: Token refresh automático debe mantener sesión',
        build: () {
          final refreshedUser = createUser();
          when(mockAuthRepository.refreshToken())
            .thenAnswer((_) async => Right(refreshedUser));

          return authBloc;
        },
        seed: () => AuthAuthenticated(
          user: createUser(),
          token: 'expiring_token',
        ),
        act: (bloc) => bloc.add(AuthTokenRefreshRequested()),
        expect: () => [
          const AuthTokenRefreshing(),
          isA<AuthAuthenticated>()
            .having((state) => state.user, 'user', refreshedUser),
        ],
        verify: (_) {
          verify(mockAuthRepository.refreshToken()).called(1);
        },
      );

      blocTest<AuthBloc, AuthState>(
        'CA-008: Token refresh fallido debe desconectar usuario',
        build: () {
          when(mockAuthRepository.refreshToken())
            .thenAnswer((_) async => Left(AuthFailure('Token refresh failed')));

          return authBloc;
        },
        seed: () => AuthAuthenticated(
          user: createUser(),
          token: 'invalid_token',
        ),
        act: (bloc) => bloc.add(AuthTokenRefreshRequested()),
        expect: () => [
          const AuthTokenRefreshing(),
          isA<AuthError>()
            .having((state) => state.message, 'message', contains('Token refresh failed')),
          const AuthInitial(),
        ],
      );
    });

    // ======== ESCENARIOS DE ERROR ========
    group('❌ Escenarios de Error', () {

      blocTest<AuthBloc, AuthState>(
        'CA-009: Email no verificado debe mostrar mensaje apropiado',
        build: () {
          final unverifiedUser = createUser(
            emailVerificado: false,
            estado: UserStatus.registrado,
          );

          when(mockLoginUseCase(any))
            .thenAnswer((_) async => Left(AuthFailure('Email not verified')));

          return authBloc;
        },
        act: (bloc) => bloc.add(AuthLoginRequested(
          email: 'unverified@test.com',
          password: 'password123',
          rememberMe: false,
        )),
        expect: () => [
          const AuthLoginLoading(),
          isA<AuthEmailNotVerified>()
            .having((state) => state.email, 'email', 'unverified@test.com')
            .having((state) => state.message, 'message',
              'Debes confirmar tu email antes de iniciar sesión'),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'CA-010: Usuario no aprobado debe mostrar mensaje de esperanza',
        build: () {
          when(mockLoginUseCase(any))
            .thenAnswer((_) async => Left(AuthFailure('User not approved')));

          return authBloc;
        },
        act: (bloc) => bloc.add(AuthLoginRequested(
          email: 'waiting@test.com',
          password: 'password123',
          rememberMe: false,
        )),
        expect: () => [
          const AuthLoginLoading(),
          isA<AuthWaitingApproval>()
            .having((state) => state.message, 'message',
              'Tu cuenta está esperando aprobación del administrador'),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'CA-011: Usuario rechazado debe mostrar mensaje contacto admin',
        build: () {
          when(mockLoginUseCase(any))
            .thenAnswer((_) async => Left(AuthFailure('User rejected')));

          return authBloc;
        },
        act: (bloc) => bloc.add(AuthLoginRequested(
          email: 'rejected@test.com',
          password: 'password123',
          rememberMe: false,
        )),
        expect: () => [
          const AuthLoginLoading(),
          isA<AuthUserRejected>()
            .having((state) => state.message, 'message',
              'Tu cuenta ha sido rechazada. Contacta al administrador'),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'CA-012: Usuario suspendido debe mostrar mensaje temporal',
        build: () {
          when(mockLoginUseCase(any))
            .thenAnswer((_) async => Left(AuthFailure('User suspended')));

          return authBloc;
        },
        act: (bloc) => bloc.add(AuthLoginRequested(
          email: 'suspended@test.com',
          password: 'password123',
          rememberMe: false,
        )),
        expect: () => [
          const AuthLoginLoading(),
          isA<AuthUserSuspended>()
            .having((state) => state.message, 'message',
              'Tu cuenta está suspendida temporalmente'),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'Credenciales incorrectas debe mostrar mensaje genérico',
        build: () {
          when(mockLoginUseCase(any))
            .thenAnswer((_) async => Left(AuthFailure('Invalid credentials')));

          return authBloc;
        },
        act: (bloc) => bloc.add(AuthLoginRequested(
          email: 'valid@test.com',
          password: 'wrong_password',
          rememberMe: false,
        )),
        expect: () => [
          const AuthLoginLoading(),
          isA<AuthLoginError>()
            .having((state) => state.message, 'message', 'Email o contraseña incorrectos'),
        ],
      );
    });

    // ======== VALIDACIONES EN TIEMPO REAL ========
    group('⚡ Validaciones en Tiempo Real', () {

      blocTest<AuthBloc, AuthState>(
        'Validación de email debe actualizar estado',
        build: () => authBloc,
        act: (bloc) => bloc.add(AuthEmailValidationRequested(
          email: 'invalid-email',
        )),
        expect: () => [
          isA<AuthFieldValidation>()
            .having((state) => state.fieldErrors['email'], 'emailError',
              'Formato de email inválido'),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'Validación de contraseña debe verificar longitud mínima',
        build: () => authBloc,
        act: (bloc) => bloc.add(AuthPasswordValidationRequested(
          password: '123',
        )),
        expect: () => [
          isA<AuthFieldValidation>()
            .having((state) => state.fieldErrors['password'], 'passwordError',
              'Contraseña debe tener al menos 8 caracteres'),
        ],
      );
    });

    // ======== TESTING DE ESTADOS EDGE CASE ========
    group('🔍 Edge Cases Testing', () {

      blocTest<AuthBloc, AuthState>(
        'Usuario sin rol asignado debe fallar',
        build: () {
          final userWithoutRole = createUser(rol: null);
          when(mockLoginUseCase(any))
            .thenAnswer((_) async => Right(userWithoutRole));

          return authBloc;
        },
        act: (bloc) => bloc.add(AuthLoginRequested(
          email: 'no-role@test.com',
          password: 'password123',
          rememberMe: false,
        )),
        expect: () => [
          const AuthLoginLoading(),
          isA<AuthLoginError>()
            .having((state) => state.message, 'message',
              contains('Usuario sin rol asignado')),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'Múltiples requests de login deben ser manejados correctamente',
        build: () {
          final user = createUser();
          when(mockLoginUseCase(any))
            .thenAnswer((_) async {
              await Future.delayed(Duration(milliseconds: 100));
              return Right(user);
            });

          return authBloc;
        },
        act: (bloc) async {
          // Enviar múltiples requests de login rápidamente
          bloc.add(AuthLoginRequested(
            email: 'test1@test.com',
            password: 'password123',
            rememberMe: false,
          ));
          bloc.add(AuthLoginRequested(
            email: 'test2@test.com',
            password: 'password123',
            rememberMe: false,
          ));
          bloc.add(AuthLoginRequested(
            email: 'test3@test.com',
            password: 'password123',
            rememberMe: false,
          ));
        },
        expect: () => [
          const AuthLoginLoading(),
          // Solo debe procesar una request y ignorar las demás
          isA<AuthLoginSuccess>(),
        ],
        verify: (_) {
          // Verificar que solo se ejecutó una llamada
          verify(mockLoginUseCase(any)).called(1);
        },
      );

      blocTest<AuthBloc, AuthState>(
        'Conexión perdida durante login debe manejar timeout',
        build: () {
          when(mockLoginUseCase(any))
            .thenAnswer((_) async => Left(ConnectionFailure('Network timeout')));

          return authBloc;
        },
        act: (bloc) => bloc.add(AuthLoginRequested(
          email: 'test@test.com',
          password: 'password123',
          rememberMe: false,
        )),
        expect: () => [
          const AuthLoginLoading(),
          isA<AuthConnectionError>()
            .having((state) => state.message, 'message',
              contains('Verificar conexión a internet')),
        ],
      );
    });

    // ======== TESTING DE NAVEGACIÓN ========
    group('🧭 Navigation Testing', () {

      blocTest<AuthBloc, AuthState>(
        'Usuario autenticado debe poder navegar entre secciones autorizadas',
        build: () {
          return authBloc;
        },
        seed: () => AuthAuthenticated(
          user: createUser(rol: UserRole.admin),
          token: 'valid_token',
        ),
        act: (bloc) => bloc.add(AuthNavigationRequested(route: '/admin/users')),
        expect: () => [
          isA<AuthNavigationSuccess>()
            .having((state) => state.allowedRoute, 'route', '/admin/users'),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'Usuario debe ser bloqueado en rutas no autorizadas',
        build: () {
          return authBloc;
        },
        seed: () => AuthAuthenticated(
          user: createUser(rol: UserRole.vendedor),
          token: 'valid_token',
        ),
        act: (bloc) => bloc.add(AuthNavigationRequested(route: '/admin/settings')),
        expect: () => [
          isA<AuthNavigationDenied>()
            .having((state) => state.deniedRoute, 'route', '/admin/settings')
            .having((state) => state.message, 'message', 'Acceso denegado'),
        ],
      );
    });
  });
}

// ======== HELPER FUNCTIONS ========
User createUser({
  String? id,
  String? email,
  String? nombreCompleto,
  UserRole? rol = UserRole.vendedor,
  UserStatus estado = UserStatus.aprobado,
  bool emailVerificado = true,
  String? tiendaId,
}) {
  return User(
    id: id ?? 'user123',
    email: email ?? 'test@test.com',
    nombreCompleto: nombreCompleto ?? 'Test User',
    rol: rol,
    estado: estado,
    emailVerificado: emailVerificado,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
    tiendaId: tiendaId,
  );
}

// ======== MOCK CLASSES ========
class MockAuthRepository extends Mock {
  Future<Either<Failure, User>> login(LoginRequest request) => throw UnimplementedError();
  Future<Either<Failure, Unit>> logout() => throw UnimplementedError();
  Future<Either<Failure, User>> refreshToken() => throw UnimplementedError();
  Future<void> setRememberDuration(int days) => throw UnimplementedError();
  Future<void> setTemporarySession() => throw UnimplementedError();
  Future<void> clearSecureStorage() => throw UnimplementedError();
  Future<void> invalidateCurrentToken() => throw UnimplementedError();
}

class MockLoginUseCase extends Mock {
  Future<Either<Failure, User>> call(LoginParams params) => throw UnimplementedError();
}

// ======== FAILURE CLASSES ========
abstract class Failure {
  final String message;
  const Failure(this.message);
}

class AuthFailure extends Failure {
  const AuthFailure(String message) : super(message);
}

class ConnectionFailure extends Failure {
  const ConnectionFailure(String message) : super(message);
}

class ValidationFailure extends Failure {
  final Map<String, String> fieldErrors;
  const ValidationFailure(String message, this.fieldErrors) : super(message);
}

// ======== EXTENDED AUTH STATES ========
class AuthLoginSuccess extends AuthState {
  final User user;
  final String redirectRoute;
  final bool rememberMeEnabled;

  const AuthLoginSuccess({
    required this.user,
    required this.redirectRoute,
    this.rememberMeEnabled = false,
  });

  @override
  List<Object?> get props => [user, redirectRoute, rememberMeEnabled];
}

class AuthEmailNotVerified extends AuthState {
  final String email;
  final String message;

  const AuthEmailNotVerified({required this.email, required this.message});

  @override
  List<Object?> get props => [email, message];
}

class AuthWaitingApproval extends AuthState {
  final String message;

  const AuthWaitingApproval({required this.message});

  @override
  List<Object?> get props => [message];
}

class AuthUserRejected extends AuthState {
  final String message;

  const AuthUserRejected({required this.message});

  @override
  List<Object?> get props => [message];
}

class AuthUserSuspended extends AuthState {
  final String message;

  const AuthUserSuspended({required this.message});

  @override
  List<Object?> get props => [message];
}

class AuthLoginError extends AuthState {
  final String message;

  const AuthLoginError({required this.message});

  @override
  List<Object?> get props => [message];
}

class AuthNavigationSuccess extends AuthState {
  final String allowedRoute;

  const AuthNavigationSuccess({required this.allowedRoute});

  @override
  List<Object?> get props => [allowedRoute];
}

class AuthNavigationDenied extends AuthState {
  final String deniedRoute;
  final String message;

  const AuthNavigationDenied({required this.deniedRoute, required this.message});

  @override
  List<Object?> get props => [deniedRoute, message];
}

// ======== EXTENDED AUTH EVENTS ========
class AuthNavigationRequested extends AuthEvent {
  final String route;

  const AuthNavigationRequested({required this.route});

  @override
  List<Object?> get props => [route];
}

class LoginParams {
  final String email;
  final String password;
  final bool rememberMe;

  const LoginParams({
    required this.email,
    required this.password,
    required this.rememberMe,
  });
}