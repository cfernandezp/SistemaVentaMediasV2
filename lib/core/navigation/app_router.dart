import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/dashboard/presentation/pages/admin_dashboard.dart';
import '../../features/dashboard/presentation/pages/gerente_dashboard.dart';
import '../../features/dashboard/presentation/pages/vendedor_dashboard.dart';
import '../../features/auth/domain/entities/user.dart';
import 'auth_guard.dart';
import 'role_guard.dart';

/// Router principal de la aplicación con navegación protegida
/// Implementa navegación por roles según CA-003 de HU-002
class AppRouter {
  static GoRouter createRouter(AuthBloc authBloc) {
    return GoRouter(
      initialLocation: '/login',
      redirect: (context, state) => _handleRedirect(context, state, authBloc),
      routes: [
        // ========== RUTAS PÚBLICAS ==========

        /// Ruta de login
        GoRoute(
          path: '/login',
          name: 'login',
          builder: (context, state) => const LoginPage(),
        ),

        /// Ruta de registro
        GoRoute(
          path: '/register',
          name: 'register',
          builder: (context, state) => const Scaffold(
            body: Center(
              child: Text('Página de Registro - Por implementar'),
            ),
          ),
        ),

        /// Ruta de recuperar contraseña
        GoRoute(
          path: '/forgot-password',
          name: 'forgot-password',
          builder: (context, state) => const Scaffold(
            body: Center(
              child: Text('Recuperar Contraseña - Por implementar'),
            ),
          ),
        ),

        // ========== RUTAS PROTEGIDAS POR ROL ==========

        /// Dashboard Administrador - Solo para ADMIN
        GoRoute(
          path: '/admin',
          name: 'admin-dashboard',
          builder: (context, state) => const AdminDashboard(),
          redirect: (context, state) => _checkAuthAndRole(
            context,
            authBloc,
            UserRole.admin,
          ),
        ),

        /// Rutas anidadas para administrador
        GoRoute(
          path: '/admin/users',
          name: 'admin-users',
          builder: (context, state) => const Scaffold(
            body: Center(
              child: Text('Gestión de Usuarios - Por implementar'),
            ),
          ),
          redirect: (context, state) => _checkAuthAndRole(
            context,
            authBloc,
            UserRole.admin,
          ),
        ),

        GoRoute(
          path: '/admin/reports',
          name: 'admin-reports',
          builder: (context, state) => const Scaffold(
            body: Center(
              child: Text('Reportes Administrativos - Por implementar'),
            ),
          ),
          redirect: (context, state) => _checkAuthAndRole(
            context,
            authBloc,
            UserRole.admin,
          ),
        ),

        /// Dashboard Gerente - Solo para GERENTE
        GoRoute(
          path: '/gerente',
          name: 'gerente-dashboard',
          builder: (context, state) => const GerenteDashboard(),
          redirect: (context, state) => _checkAuthAndRole(
            context,
            authBloc,
            UserRole.gerente,
          ),
        ),

        /// Rutas anidadas para gerente
        GoRoute(
          path: '/gerente/inventory',
          name: 'gerente-inventory',
          builder: (context, state) => const Scaffold(
            body: Center(
              child: Text('Gestión de Inventario - Por implementar'),
            ),
          ),
          redirect: (context, state) => _checkAuthAndRole(
            context,
            authBloc,
            UserRole.gerente,
          ),
        ),

        GoRoute(
          path: '/gerente/sales',
          name: 'gerente-sales',
          builder: (context, state) => const Scaffold(
            body: Center(
              child: Text('Reportes de Ventas - Por implementar'),
            ),
          ),
          redirect: (context, state) => _checkAuthAndRole(
            context,
            authBloc,
            UserRole.gerente,
          ),
        ),

        /// Dashboard Vendedor - Solo para VENDEDOR
        GoRoute(
          path: '/vendedor',
          name: 'vendedor-dashboard',
          builder: (context, state) => const VendedorDashboard(),
          redirect: (context, state) => _checkAuthAndRole(
            context,
            authBloc,
            UserRole.vendedor,
          ),
        ),

        /// Rutas anidadas para vendedor
        GoRoute(
          path: '/vendedor/pos',
          name: 'vendedor-pos',
          builder: (context, state) => const Scaffold(
            body: Center(
              child: Text('Punto de Venta - Por implementar'),
            ),
          ),
          redirect: (context, state) => _checkAuthAndRole(
            context,
            authBloc,
            UserRole.vendedor,
          ),
        ),

        GoRoute(
          path: '/vendedor/products',
          name: 'vendedor-products',
          builder: (context, state) => const Scaffold(
            body: Center(
              child: Text('Consulta de Productos - Por implementar'),
            ),
          ),
          redirect: (context, state) => _checkAuthAndRole(
            context,
            authBloc,
            UserRole.vendedor,
          ),
        ),

        // ========== RUTAS DE ERROR ==========

        /// Ruta de acceso denegado
        GoRoute(
          path: '/access-denied',
          name: 'access-denied',
          builder: (context, state) => Scaffold(
            appBar: AppBar(
              title: const Text('Acceso Denegado'),
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            body: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.block,
                    size: 64,
                    color: Colors.red,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No tienes permisos para acceder a esta página',
                    style: TextStyle(fontSize: 18),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Contacta al administrador si crees que esto es un error',
                    style: TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => _returnToDashboard(authBloc),
              icon: const Icon(Icons.home),
              label: const Text('Volver al Dashboard'),
            ),
          ),
        ),

        /// Ruta de página no encontrada
        GoRoute(
          path: '/404',
          name: 'not-found',
          builder: (context, state) => Scaffold(
            appBar: AppBar(
              title: const Text('Página no encontrada'),
            ),
            body: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.orange,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'La página que buscas no existe',
                    style: TextStyle(fontSize: 18),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: ${state.error}'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go('/login'),
                child: const Text('Volver al Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Maneja redirecciones globales según estado de autenticación
  static String? _handleRedirect(
    BuildContext context,
    GoRouterState state,
    AuthBloc authBloc,
  ) {
    final authState = authBloc.state;
    final isLoginRoute = state.uri.toString() == '/login';
    final isPublicRoute = _isPublicRoute(state.uri.toString());

    // Si está autenticado y trata de acceder a login, redirigir a dashboard
    if (authState is AuthAuthenticated && isLoginRoute) {
      return _getDashboardForRole(authState.user.rol);
    }

    // Si no está autenticado y trata de acceder a ruta protegida
    if (authState is! AuthAuthenticated && !isPublicRoute) {
      return '/login';
    }

    return null; // No redireccionar
  }

  /// Verifica autenticación y rol para rutas protegidas
  static String? _checkAuthAndRole(
    BuildContext context,
    AuthBloc authBloc,
    UserRole requiredRole,
  ) {
    final authState = authBloc.state;

    // No autenticado -> login
    if (authState is! AuthAuthenticated) {
      return '/login';
    }

    final user = authState.user;

    // Usuario sin rol asignado
    if (user.rol == null) {
      return '/access-denied';
    }

    // Verificar rol específico
    if (!_hasRequiredRole(user.rol!, requiredRole)) {
      return '/access-denied';
    }

    // Usuario no activo
    if (!user.canLogin) {
      return '/login';
    }

    return null; // Autorizado
  }

  /// Verifica si el usuario tiene el rol requerido
  static bool _hasRequiredRole(UserRole userRole, UserRole requiredRole) {
    // Admin puede acceder a todo
    if (userRole == UserRole.admin) {
      return true;
    }

    // Gerente puede acceder a rutas de vendedor también
    if (userRole == UserRole.gerente && requiredRole == UserRole.vendedor) {
      return true;
    }

    // Rol exacto
    return userRole == requiredRole;
  }

  /// Verifica si una ruta es pública
  static bool _isPublicRoute(String path) {
    const publicRoutes = [
      '/login',
      '/register',
      '/forgot-password',
      '/access-denied',
      '/404',
    ];
    return publicRoutes.contains(path);
  }

  /// Obtiene la ruta del dashboard según el rol
  static String _getDashboardForRole(UserRole? role) {
    switch (role) {
      case UserRole.admin:
        return '/admin';
      case UserRole.gerente:
        return '/gerente';
      case UserRole.vendedor:
        return '/vendedor';
      case null:
        return '/login';
    }
  }

  /// Retorna al dashboard apropiado según el usuario actual
  static void _returnToDashboard(AuthBloc authBloc) {
    final authState = authBloc.state;
    if (authState is AuthAuthenticated) {
      final dashboardRoute = _getDashboardForRole(authState.user.rol);
      // Se necesitaría el context aquí, por simplicidad se maneja en el widget
    }
  }
}