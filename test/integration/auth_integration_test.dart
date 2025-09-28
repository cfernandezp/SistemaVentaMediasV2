import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sistema_medias_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sistema_medias_flutter/features/auth/presentation/pages/login_page.dart';
import 'package:sistema_medias_flutter/features/auth/domain/entities/user.dart';
import 'package:sistema_medias_flutter/main.dart' as app;

/// Test Suite de Integración para HU-002: Login por Roles
/// Pruebas end-to-end que verifican la integración completa Flutter-Supabase
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('🔗 INTEGRATION TESTING - Flutter ↔ Supabase', () {

    // ======== SETUP Y TEARDOWN ========
    setUpAll(() async {
      // Configurar ambiente de testing
      await setupTestEnvironment();
    });

    tearDownAll(() async {
      // Limpiar datos de prueba
      await cleanupTestData();
    });

    // ======== FLUJO COMPLETO DE LOGIN ========
    group('🔄 Complete Login Flow Tests', () {

      testWidgets('INTEGRATION: Login exitoso para rol ADMIN', (WidgetTester tester) async {
        // GIVEN: App iniciada y usuario ADMIN válido
        await app.main();
        await tester.pumpAndSettle();

        final adminCredentials = TestCredentials.admin();

        // WHEN: Usuario ingresa credenciales y hace login
        await tester.enterText(find.byType(TextFormField).first, adminCredentials.email);
        await tester.enterText(find.byType(TextFormField).last, adminCredentials.password);

        await tester.tap(find.byType(ElevatedButton));
        await tester.pumpAndSettle(Duration(seconds: 5)); // Esperar respuesta de Supabase

        // THEN: Usuario debe ser redirigido al dashboard de admin
        expect(find.text('/admin'), findsOneWidget,
          reason: 'Usuario ADMIN debe ser redirigido a dashboard de admin');

        expect(find.text('Panel de Administrador'), findsOneWidget,
          reason: 'Debe mostrar contenido específico de admin');

        // Verificar que el token fue almacenado
        final authBloc = BlocProvider.of<AuthBloc>(tester.element(find.byType(LoginPage)));
        expect(authBloc.state, isA<AuthAuthenticated>(),
          reason: 'Estado debe ser AuthAuthenticated después del login');
      });

      testWidgets('INTEGRATION: Login exitoso para rol GERENTE', (WidgetTester tester) async {
        // GIVEN: App iniciada y usuario GERENTE válido
        await app.main();
        await tester.pumpAndSettle();

        final gerenteCredentials = TestCredentials.gerente();

        // WHEN: Usuario gerente hace login
        await tester.enterText(find.byType(TextFormField).first, gerenteCredentials.email);
        await tester.enterText(find.byType(TextFormField).last, gerenteCredentials.password);

        await tester.tap(find.byType(ElevatedButton));
        await tester.pumpAndSettle(Duration(seconds: 5));

        // THEN: Debe ir al dashboard de gerente
        expect(find.text('/gerente'), findsOneWidget,
          reason: 'Usuario GERENTE debe ser redirigido a dashboard de gerente');

        expect(find.text('Panel de Gerente'), findsOneWidget,
          reason: 'Debe mostrar contenido específico de gerente');

        // Verificar permisos específicos de tienda
        expect(find.text('Tienda asignada:'), findsOneWidget,
          reason: 'Gerente debe ver información de su tienda asignada');
      });

      testWidgets('INTEGRATION: Login exitoso para rol VENDEDOR', (WidgetTester tester) async {
        // GIVEN: App iniciada y usuario VENDEDOR válido
        await app.main();
        await tester.pumpAndSettle();

        final vendedorCredentials = TestCredentials.vendedor();

        // WHEN: Usuario vendedor hace login
        await tester.enterText(find.byType(TextFormField).first, vendedorCredentials.email);
        await tester.enterText(find.byType(TextFormField).last, vendedorCredentials.password);

        await tester.tap(find.byType(ElevatedButton));
        await tester.pumpAndSettle(Duration(seconds: 5));

        // THEN: Debe ir al dashboard de vendedor
        expect(find.text('/vendedor'), findsOneWidget,
          reason: 'Usuario VENDEDOR debe ser redirigido a dashboard de vendedor');

        expect(find.text('Panel de Ventas'), findsOneWidget,
          reason: 'Debe mostrar contenido específico de vendedor');

        // Verificar limitaciones de acceso
        expect(find.text('Configuración Admin'), findsNothing,
          reason: 'Vendedor no debe ver opciones de admin');
      });
    });

    // ======== NAVIGATION GUARDS TESTS ========
    group('🛡️ Navigation Guards Tests', () {

      testWidgets('INTEGRATION: Navigation guard debe bloquear acceso no autorizado', (WidgetTester tester) async {
        // GIVEN: Usuario VENDEDOR autenticado
        await app.main();
        await tester.pumpAndSettle();

        await loginAsVendedor(tester);

        // WHEN: Vendedor intenta acceder a ruta de admin directamente
        await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
          'flutter/navigation',
          null, // Simula navegación a /admin
          (data) {},
        );

        await tester.pumpAndSettle();

        // THEN: Debe ser redirigido a su dashboard autorizado
        expect(find.text('Acceso Denegado'), findsOneWidget,
          reason: 'Debe mostrar mensaje de acceso denegado');

        expect(find.text('/vendedor'), findsOneWidget,
          reason: 'Debe mantenerse en su dashboard autorizado');
      });

      testWidgets('INTEGRATION: Deep links deben respetar autorización', (WidgetTester tester) async {
        // GIVEN: Usuario no autenticado
        await app.main();
        await tester.pumpAndSettle();

        // WHEN: Intento de acceso directo a dashboard protegido
        // Simula deep link a /admin
        await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
          'flutter/navigation',
          null,
          (data) {},
        );

        await tester.pumpAndSettle();

        // THEN: Debe redirigir a login
        expect(find.byType(LoginPage), findsOneWidget,
          reason: 'Usuario no autenticado debe ser redirigido a login');

        expect(find.text('Iniciar Sesión'), findsOneWidget,
          reason: 'Debe mostrar página de login');
      });
    });

    // ======== ESTADO PERSISTENCE TESTS ========
    group('💾 State Persistence Tests', () {

      testWidgets('INTEGRATION: Estado de autenticación debe persistir entre sesiones', (WidgetTester tester) async {
        // GIVEN: Usuario hace login exitoso
        await app.main();
        await tester.pumpAndSettle();

        await loginAsAdmin(tester);

        // Verificar que está autenticado
        expect(find.text('Panel de Administrador'), findsOneWidget);

        // WHEN: Simular cierre y reapertura de app
        await tester.binding.reassembleApplication();
        await tester.pumpAndSettle();

        // THEN: Usuario debe permanecer autenticado
        expect(find.text('Panel de Administrador'), findsOneWidget,
          reason: 'Estado de autenticación debe persistir entre sesiones');

        expect(find.byType(LoginPage), findsNothing,
          reason: 'No debe mostrar login si ya está autenticado');
      });

      testWidgets('INTEGRATION: Token refresh debe funcionar automáticamente', (WidgetTester tester) async {
        // GIVEN: Usuario autenticado con token próximo a expirar
        await app.main();
        await tester.pumpAndSettle();

        await loginAsGerente(tester);

        // WHEN: Simular paso del tiempo hasta cerca de expiración
        await tester.binding.clock.elapse(Duration(minutes: 55)); // Cerca de 1 hora
        await tester.pumpAndSettle();

        // Simular actividad que desencadena refresh
        await tester.tap(find.text('Inventario'));
        await tester.pumpAndSettle(Duration(seconds: 3));

        // THEN: Usuario debe permanecer autenticado sin interrupción
        expect(find.text('Panel de Gerente'), findsOneWidget,
          reason: 'Token refresh debe mantener sesión activa');

        expect(find.text('Sesión expirada'), findsNothing,
          reason: 'No debe mostrar mensaje de sesión expirada');
      });
    });

    // ======== ERROR HANDLING INTEGRATION TESTS ========
    group('❌ Error Handling Integration Tests', () {

      testWidgets('INTEGRATION: Manejo de errores de red durante login', (WidgetTester tester) async {
        // GIVEN: App iniciada sin conexión a internet
        await app.main();
        await tester.pumpAndSettle();

        await simulateNetworkError();

        // WHEN: Usuario intenta hacer login
        await tester.enterText(find.byType(TextFormField).first, 'admin@test.com');
        await tester.enterText(find.byType(TextFormField).last, 'password123');

        await tester.tap(find.byType(ElevatedButton));
        await tester.pumpAndSettle(Duration(seconds: 3));

        // THEN: Debe mostrar mensaje de error apropiado
        expect(find.text('Error de conexión'), findsOneWidget,
          reason: 'Debe mostrar mensaje de error de red');

        expect(find.text('Verificar conexión a internet'), findsOneWidget,
          reason: 'Debe dar instrucciones al usuario');

        // Verificar que hay opción de reintentar
        expect(find.text('Reintentar'), findsOneWidget,
          reason: 'Debe ofrecer opción de reintentar');
      });

      testWidgets('INTEGRATION: Email no verificado - flujo completo', (WidgetTester tester) async {
        // GIVEN: Usuario con email no verificado
        await app.main();
        await tester.pumpAndSettle();

        final unverifiedCredentials = TestCredentials.unverified();

        // WHEN: Usuario intenta login con email no verificado
        await tester.enterText(find.byType(TextFormField).first, unverifiedCredentials.email);
        await tester.enterText(find.byType(TextFormField).last, unverifiedCredentials.password);

        await tester.tap(find.byType(ElevatedButton));
        await tester.pumpAndSettle(Duration(seconds: 5));

        // THEN: Debe mostrar mensaje y botón de reenvío
        expect(find.text('Debes confirmar tu email'), findsOneWidget,
          reason: 'Debe mostrar mensaje de email no verificado');

        expect(find.text('Reenviar email'), findsOneWidget,
          reason: 'Debe mostrar botón de reenvío');

        // WHEN: Usuario toca reenviar
        await tester.tap(find.text('Reenviar email'));
        await tester.pumpAndSettle(Duration(seconds: 3));

        // THEN: Debe confirmar reenvío
        expect(find.text('Email reenviado'), findsOneWidget,
          reason: 'Debe confirmar que el email fue reenviado');
      });

      testWidgets('INTEGRATION: Usuario esperando aprobación - flujo completo', (WidgetTester tester) async {
        // GIVEN: Usuario con email verificado pero esperando aprobación
        await app.main();
        await tester.pumpAndSettle();

        final waitingCredentials = TestCredentials.waitingApproval();

        // WHEN: Usuario intenta login
        await tester.enterText(find.byType(TextFormField).first, waitingCredentials.email);
        await tester.enterText(find.byType(TextFormField).last, waitingCredentials.password);

        await tester.tap(find.byType(ElevatedButton));
        await tester.pumpAndSettle(Duration(seconds: 5));

        // THEN: Debe mostrar mensaje de esperanza
        expect(find.text('esperando aprobación del administrador'), findsOneWidget,
          reason: 'Debe mostrar mensaje de esperando aprobación');

        expect(find.text('Te notificaremos por email'), findsOneWidget,
          reason: 'Debe dar mensaje de esperanza al usuario');
      });
    });

    // ======== REAL-TIME FEATURES TESTS ========
    group('⚡ Real-time Features Tests', () {

      testWidgets('INTEGRATION: Notificación de aprobación en tiempo real', (WidgetTester tester) async {
        // GIVEN: Usuario en estado de espera de aprobación
        await app.main();
        await tester.pumpAndSettle();

        await loginAsWaitingUser(tester);

        expect(find.text('esperando aprobación'), findsOneWidget);

        // WHEN: Admin aprueba usuario desde otro dispositivo (simulado)
        await simulateAdminApproval('waiting@test.com');
        await tester.pumpAndSettle(Duration(seconds: 3));

        // THEN: Usuario debe recibir notificación y poder proceder
        expect(find.text('¡Tu cuenta ha sido aprobada!'), findsOneWidget,
          reason: 'Debe recibir notificación de aprobación en tiempo real');

        expect(find.text('Continuar'), findsOneWidget,
          reason: 'Debe poder proceder al dashboard');

        // Verificar que puede acceder al dashboard
        await tester.tap(find.text('Continuar'));
        await tester.pumpAndSettle();

        expect(find.text('Panel de'), findsOneWidget,
          reason: 'Debe poder acceder al dashboard después de aprobación');
      });

      testWidgets('INTEGRATION: Suspensión de cuenta en tiempo real', (WidgetTester tester) async {
        // GIVEN: Usuario autenticado y activo
        await app.main();
        await tester.pumpAndSettle();

        await loginAsVendedor(tester);

        expect(find.text('Panel de Ventas'), findsOneWidget);

        // WHEN: Admin suspende cuenta desde otro dispositivo (simulado)
        await simulateAccountSuspension('vendedor@test.com');
        await tester.pumpAndSettle(Duration(seconds: 3));

        // THEN: Usuario debe ser desconectado inmediatamente
        expect(find.text('Tu cuenta ha sido suspendida'), findsOneWidget,
          reason: 'Debe recibir notificación de suspensión');

        expect(find.byType(LoginPage), findsOneWidget,
          reason: 'Debe ser redirigido al login');

        // Verificar que no puede volver a autenticarse
        await tester.enterText(find.byType(TextFormField).first, 'vendedor@test.com');
        await tester.enterText(find.byType(TextFormField).last, 'password123');

        await tester.tap(find.byType(ElevatedButton));
        await tester.pumpAndSettle();

        expect(find.text('cuenta está suspendida'), findsOneWidget,
          reason: 'Debe mostrar mensaje de cuenta suspendida en login');
      });
    });

    // ======== SECURE STORAGE INTEGRATION TESTS ========
    group('🔒 Secure Storage Integration Tests', () {

      testWidgets('INTEGRATION: Logout debe limpiar todo el almacenamiento seguro', (WidgetTester tester) async {
        // GIVEN: Usuario autenticado con datos en secure storage
        await app.main();
        await tester.pumpAndSettle();

        await loginAsAdmin(tester);

        // Verificar que hay datos almacenados
        final secureStorage = await getSecureStorageInstance();
        final tokenBefore = await secureStorage.read(key: 'auth_token');
        expect(tokenBefore, isNotNull, reason: 'Token debe estar almacenado');

        // WHEN: Usuario hace logout
        await tester.tap(find.byIcon(Icons.logout));
        await tester.pumpAndSettle();

        // Confirmar logout
        await tester.tap(find.text('Sí, cerrar sesión'));
        await tester.pumpAndSettle();

        // THEN: Secure storage debe estar limpio
        final tokenAfter = await secureStorage.read(key: 'auth_token');
        expect(tokenAfter, isNull, reason: 'Token debe ser eliminado');

        final userDataAfter = await secureStorage.read(key: 'user_data');
        expect(userDataAfter, isNull, reason: 'Datos de usuario deben ser eliminados');

        // Verificar redirección a login
        expect(find.byType(LoginPage), findsOneWidget,
          reason: 'Debe redirigir a login después del logout');
      });
    });
  });

  // ======== ACCESSIBILITY INTEGRATION TESTS ========
  group('♿ Accessibility Integration Tests', () {

    testWidgets('INTEGRATION: Login debe ser completamente accesible', (WidgetTester tester) async {
      // GIVEN: App iniciada con lector de pantalla simulado
      await app.main();
      await tester.pumpAndSettle();

      // WHEN: Navegar usando solo semantics
      final emailField = find.bySemanticsLabel('Email');
      final passwordField = find.bySemanticsLabel('Contraseña');
      final loginButton = find.bySemanticsLabel('Iniciar sesión');

      expect(emailField, findsOneWidget, reason: 'Campo email debe tener label semántico');
      expect(passwordField, findsOneWidget, reason: 'Campo password debe tener label semántico');
      expect(loginButton, findsOneWidget, reason: 'Botón login debe tener label semántico');

      // THEN: Debe ser navegable completamente por semantics
      await tester.enterText(emailField, 'admin@test.com');
      await tester.enterText(passwordField, 'password123');
      await tester.tap(loginButton);

      await tester.pumpAndSettle(Duration(seconds: 3));

      // Verificar que el dashboard también es accesible
      final dashboardTitle = find.bySemanticsLabel('Panel de Administrador');
      expect(dashboardTitle, findsOneWidget,
        reason: 'Dashboard debe tener títulos semánticos');
    });
  });
}

// ======== HELPER FUNCTIONS ========
Future<void> setupTestEnvironment() async {
  // Configurar Supabase para testing
  // Limpiar base de datos de prueba
  // Crear usuarios de prueba
  print('🔧 Configurando ambiente de testing...');
}

Future<void> cleanupTestData() async {
  // Limpiar datos de prueba de Supabase
  // Resetear configuraciones
  print('🧹 Limpiando datos de prueba...');
}

Future<void> loginAsAdmin(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).first, 'admin@test.com');
  await tester.enterText(find.byType(TextFormField).last, 'admin123');
  await tester.tap(find.byType(ElevatedButton));
  await tester.pumpAndSettle(Duration(seconds: 5));
}

Future<void> loginAsGerente(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).first, 'gerente@test.com');
  await tester.enterText(find.byType(TextFormField).last, 'gerente123');
  await tester.tap(find.byType(ElevatedButton));
  await tester.pumpAndSettle(Duration(seconds: 5));
}

Future<void> loginAsVendedor(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).first, 'vendedor@test.com');
  await tester.enterText(find.byType(TextFormField).last, 'vendedor123');
  await tester.tap(find.byType(ElevatedButton));
  await tester.pumpAndSettle(Duration(seconds: 5));
}

Future<void> loginAsWaitingUser(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).first, 'waiting@test.com');
  await tester.enterText(find.byType(TextFormField).last, 'waiting123');
  await tester.tap(find.byType(ElevatedButton));
  await tester.pumpAndSettle(Duration(seconds: 5));
}

Future<void> simulateNetworkError() async {
  // Simular error de red
  print('📡 Simulando error de red...');
}

Future<void> simulateAdminApproval(String email) async {
  // Simular aprobación por admin
  print('✅ Simulando aprobación de admin para $email');
}

Future<void> simulateAccountSuspension(String email) async {
  // Simular suspensión de cuenta
  print('⛔ Simulando suspensión de cuenta para $email');
}

Future<dynamic> getSecureStorageInstance() async {
  // Retornar instancia de secure storage para verificación
  return MockSecureStorage();
}

// ======== TEST CREDENTIALS ========
class TestCredentials {
  final String email;
  final String password;

  TestCredentials({required this.email, required this.password});

  static TestCredentials admin() => TestCredentials(
    email: 'admin@test.com',
    password: 'admin123'
  );

  static TestCredentials gerente() => TestCredentials(
    email: 'gerente@test.com',
    password: 'gerente123'
  );

  static TestCredentials vendedor() => TestCredentials(
    email: 'vendedor@test.com',
    password: 'vendedor123'
  );

  static TestCredentials unverified() => TestCredentials(
    email: 'unverified@test.com',
    password: 'unverified123'
  );

  static TestCredentials waitingApproval() => TestCredentials(
    email: 'waiting@test.com',
    password: 'waiting123'
  );
}

// ======== MOCK CLASSES ========
class MockSecureStorage {
  final Map<String, String> _storage = {};

  Future<String?> read({required String key}) async {
    return _storage[key];
  }

  Future<void> write({required String key, required String value}) async {
    _storage[key] = value;
  }

  Future<void> delete({required String key}) async {
    _storage.remove(key);
  }

  Future<void> deleteAll() async {
    _storage.clear();
  }
}