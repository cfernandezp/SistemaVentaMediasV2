import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_event.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';

/// Guard de autenticación que verifica si el usuario está logueado
/// Implementa middleware de autenticación para rutas protegidas
class AuthGuard {
  /// Verifica si el usuario está autenticado
  static bool isAuthenticated(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    return authState is AuthAuthenticated;
  }

  /// Verifica si el usuario tiene una sesión válida
  static bool hasValidSession(BuildContext context) {
    final authBloc = context.read<AuthBloc>();
    final authState = authBloc.state;

    if (authState is! AuthAuthenticated) {
      return false;
    }

    // Verificar que el usuario puede hacer login (no suspendido, aprobado, etc.)
    final user = authState.user;
    return user.canLogin;
  }

  /// Obtiene el usuario actual si está autenticado
  static dynamic getCurrentUser(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      return authState.user;
    }
    return null;
  }

  /// Verifica si el token está expirado
  static bool isTokenExpired(BuildContext context) {
    final authBloc = context.read<AuthBloc>();
    final session = authBloc.currentSession;

    if (session == null) return true;

    return session.token.isExpired;
  }

  /// Fuerza logout si la sesión no es válida
  static void enforceAuth(BuildContext context) {
    if (!hasValidSession(context) || isTokenExpired(context)) {
      context.read<AuthBloc>().add(const AuthLogoutRequested());
    }
  }

  /// Widget helper que requiere autenticación
  static Widget requireAuth({
    required BuildContext context,
    required Widget child,
    Widget? fallback,
  }) {
    if (hasValidSession(context)) {
      return child;
    }

    return fallback ?? const _NotAuthenticatedWidget();
  }
}

/// Widget mostrado cuando no está autenticado
class _NotAuthenticatedWidget extends StatelessWidget {
  const _NotAuthenticatedWidget();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lock,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'Debes iniciar sesión para acceder',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}