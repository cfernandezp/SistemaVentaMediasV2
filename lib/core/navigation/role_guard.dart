import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../../features/auth/domain/entities/user.dart';
import 'auth_guard.dart';

/// Guard de roles que verifica permisos específicos por rol
/// Implementa autorización granular según roles de usuario
class RoleGuard {
  /// Verifica si el usuario tiene el rol requerido
  static bool hasRole(BuildContext context, UserRole requiredRole) {
    if (!AuthGuard.hasValidSession(context)) {
      return false;
    }

    final user = AuthGuard.getCurrentUser(context);
    if (user?.rol == null) {
      return false;
    }

    return _checkRolePermission(user.rol, requiredRole);
  }

  /// Verifica si el usuario tiene alguno de los roles especificados
  static bool hasAnyRole(BuildContext context, List<UserRole> roles) {
    if (!AuthGuard.hasValidSession(context)) {
      return false;
    }

    final user = AuthGuard.getCurrentUser(context);
    if (user?.rol == null) {
      return false;
    }

    return roles.any((role) => _checkRolePermission(user.rol, role));
  }

  /// Verifica si el usuario es administrador
  static bool isAdmin(BuildContext context) {
    return hasRole(context, UserRole.admin);
  }

  /// Verifica si el usuario es gerente o superior
  static bool isManagerOrAbove(BuildContext context) {
    return hasAnyRole(context, [UserRole.admin, UserRole.gerente]);
  }

  /// Verifica si el usuario puede acceder a gestión de usuarios
  static bool canManageUsers(BuildContext context) {
    return isAdmin(context);
  }

  /// Verifica si el usuario puede ver reportes
  static bool canViewReports(BuildContext context) {
    return isManagerOrAbove(context);
  }

  /// Verifica si el usuario puede gestionar inventario
  static bool canManageInventory(BuildContext context) {
    return isManagerOrAbove(context);
  }

  /// Verifica si el usuario puede realizar ventas
  static bool canMakeSales(BuildContext context) {
    return hasAnyRole(context, [
      UserRole.admin,
      UserRole.gerente,
      UserRole.vendedor,
    ]);
  }

  /// Widget helper que requiere rol específico
  static Widget requireRole({
    required BuildContext context,
    required UserRole role,
    required Widget child,
    Widget? fallback,
  }) {
    if (hasRole(context, role)) {
      return child;
    }

    return fallback ?? _AccessDeniedWidget(requiredRole: role);
  }

  /// Widget helper que requiere alguno de varios roles
  static Widget requireAnyRole({
    required BuildContext context,
    required List<UserRole> roles,
    required Widget child,
    Widget? fallback,
  }) {
    if (hasAnyRole(context, roles)) {
      return child;
    }

    return fallback ?? _AccessDeniedWidget(requiredRoles: roles);
  }

  /// Obtiene el nombre del dashboard según el rol
  static String getDashboardName(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'Panel de Administración';
      case UserRole.gerente:
        return 'Panel de Gerencia';
      case UserRole.vendedor:
        return 'Panel de Ventas';
    }
  }

  /// Obtiene el color del tema según el rol
  static Color getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return Colors.purple;
      case UserRole.gerente:
        return Colors.blue;
      case UserRole.vendedor:
        return Colors.green;
    }
  }

  /// Obtiene el icono según el rol
  static IconData getRoleIcon(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return Icons.admin_panel_settings;
      case UserRole.gerente:
        return Icons.manage_accounts;
      case UserRole.vendedor:
        return Icons.point_of_sale;
    }
  }

  /// Lógica de verificación de permisos por rol
  static bool _checkRolePermission(UserRole userRole, UserRole requiredRole) {
    // Admin tiene acceso a todo
    if (userRole == UserRole.admin) {
      return true;
    }

    // Gerente puede acceder a funciones de vendedor
    if (userRole == UserRole.gerente && requiredRole == UserRole.vendedor) {
      return true;
    }

    // Rol exacto
    return userRole == requiredRole;
  }
}

/// Widget mostrado cuando no tiene permisos de rol
class _AccessDeniedWidget extends StatelessWidget {
  final UserRole? requiredRole;
  final List<UserRole>? requiredRoles;

  const _AccessDeniedWidget({
    this.requiredRole,
    this.requiredRoles,
  });

  @override
  Widget build(BuildContext context) {
    String message;
    if (requiredRole != null) {
      message = 'Necesitas el rol ${_getRoleName(requiredRole!)} para acceder';
    } else if (requiredRoles != null && requiredRoles!.isNotEmpty) {
      final roleNames = requiredRoles!.map(_getRoleName).join(', ');
      message = 'Necesitas uno de estos roles: $roleNames';
    } else {
      message = 'No tienes permisos para acceder a esta sección';
    }

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.block,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Acceso Denegado',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                message,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _goBackToDashboard(context),
              icon: const Icon(Icons.home),
              label: const Text('Volver al Dashboard'),
            ),
          ],
        ),
      ),
    );
  }

  String _getRoleName(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'Administrador';
      case UserRole.gerente:
        return 'Gerente';
      case UserRole.vendedor:
        return 'Vendedor';
    }
  }

  void _goBackToDashboard(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      final user = authState.user;
      String route;
      switch (user.rol) {
        case UserRole.admin:
          route = '/admin';
          break;
        case UserRole.gerente:
          route = '/gerente';
          break;
        case UserRole.vendedor:
          route = '/vendedor';
          break;
        case null:
          route = '/login';
          break;
      }
      Navigator.of(context).pushReplacementNamed(route);
    }
  }
}