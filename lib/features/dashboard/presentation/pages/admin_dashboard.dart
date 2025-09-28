import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../auth/domain/entities/user.dart';
import '../widgets/dashboard_layout.dart';
import '../widgets/stats_card.dart';
import '../widgets/quick_actions.dart';
import '../../../../core/navigation/role_guard.dart';

/// Dashboard principal para usuarios con rol ADMIN
/// Proporciona acceso completo al sistema de gestión de medias
class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is! AuthAuthenticated) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final user = state.user;

        return DashboardLayout(
          title: 'Panel de Administración',
          userRole: UserRole.admin,
          userName: user.nombreCompleto,
          userEmail: user.email,
          body: _buildAdminContent(context, user),
          drawerItems: _buildAdminDrawerItems(context),
        );
      },
    );
  }

  /// Contenido principal del dashboard admin
  Widget _buildAdminContent(BuildContext context, dynamic user) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildWelcomeSection(user),
          const SizedBox(height: 24),
          _buildStatsSection(),
          const SizedBox(height: 24),
          _buildQuickActionsSection(),
          const SizedBox(height: 24),
          _buildRecentActivitySection(),
        ],
      ),
    );
  }

  /// Sección de bienvenida personalizada
  Widget _buildWelcomeSection(dynamic user) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.purple.shade400,
            Colors.purple.shade600,
          ],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '¡Bienvenido de vuelta!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  user.nombreCompleto,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Administrador del Sistema',
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.admin_panel_settings,
            size: 64,
            color: Colors.white30,
          ),
        ],
      ),
    );
  }

  /// Sección de estadísticas generales
  Widget _buildStatsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Estadísticas del Sistema',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1.5,
          children: [
            StatsCard(
              title: 'Usuarios Totales',
              value: '145',
              icon: Icons.people,
              color: Colors.blue,
              trend: '+12%',
              trendPositive: true,
            ),
            StatsCard(
              title: 'Ventas del Mes',
              value: '\$24,567',
              icon: Icons.trending_up,
              color: Colors.green,
              trend: '+8.5%',
              trendPositive: true,
            ),
            StatsCard(
              title: 'Productos',
              value: '1,234',
              icon: Icons.inventory,
              color: Colors.orange,
              trend: '+3.2%',
              trendPositive: true,
            ),
            StatsCard(
              title: 'Tiendas Activas',
              value: '8',
              icon: Icons.store,
              color: Colors.purple,
              trend: '0%',
              trendPositive: true,
            ),
          ],
        ),
      ],
    );
  }

  /// Sección de acciones rápidas para admin
  Widget _buildQuickActionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Acciones Rápidas',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        QuickActions(
          actions: [
            QuickAction(
              title: 'Gestionar Usuarios',
              description: 'Aprobar, rechazar y administrar usuarios',
              icon: Icons.people_alt,
              color: Colors.blue,
              onTap: () => _navigateToUserManagement(),
            ),
            QuickAction(
              title: 'Reportes del Sistema',
              description: 'Ver reportes detallados y analytics',
              icon: Icons.analytics,
              color: Colors.green,
              onTap: () => _navigateToReports(),
            ),
            QuickAction(
              title: 'Configuración',
              description: 'Configurar parámetros del sistema',
              icon: Icons.settings,
              color: Colors.orange,
              onTap: () => _navigateToSettings(),
            ),
            QuickAction(
              title: 'Auditoría',
              description: 'Revisar logs y actividad del sistema',
              icon: Icons.security,
              color: Colors.red,
              onTap: () => _navigateToAudit(),
            ),
          ],
        ),
      ],
    );
  }

  /// Sección de actividad reciente
  Widget _buildRecentActivitySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Actividad Reciente',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: ListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _buildActivityItem(
                'Nuevo usuario registrado',
                'Maria García solicitó acceso al sistema',
                Icons.person_add,
                Colors.blue,
                '2 min',
              ),
              _buildActivityItem(
                'Venta realizada',
                'Venta por \$1,250 en Tienda Centro',
                Icons.shopping_bag,
                Colors.green,
                '15 min',
              ),
              _buildActivityItem(
                'Sistema actualizado',
                'Actualización de seguridad aplicada',
                Icons.system_update,
                Colors.orange,
                '1 hora',
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Item individual de actividad
  Widget _buildActivityItem(
    String title,
    String description,
    IconData icon,
    Color color,
    String time,
  ) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withOpacity(0.1),
        child: Icon(icon, color: color),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      subtitle: Text(description),
      trailing: Text(
        time,
        style: const TextStyle(
          color: Colors.grey,
          fontSize: 12,
        ),
      ),
    );
  }

  /// Items del drawer para admin
  List<DrawerItem> _buildAdminDrawerItems(BuildContext context) {
    return [
      DrawerItem(
        icon: Icons.dashboard,
        title: 'Dashboard',
        onTap: () => Navigator.of(context).pushReplacementNamed('/admin'),
      ),
      DrawerItem(
        icon: Icons.people,
        title: 'Gestión de Usuarios',
        onTap: () => _navigateToUserManagement(),
      ),
      DrawerItem(
        icon: Icons.analytics,
        title: 'Reportes',
        onTap: () => _navigateToReports(),
      ),
      DrawerItem(
        icon: Icons.inventory,
        title: 'Inventario Global',
        onTap: () => _navigateToInventory(),
      ),
      DrawerItem(
        icon: Icons.store,
        title: 'Gestión de Tiendas',
        onTap: () => _navigateToStores(),
      ),
      DrawerItem(
        icon: Icons.settings,
        title: 'Configuración',
        onTap: () => _navigateToSettings(),
      ),
      DrawerItem(
        icon: Icons.security,
        title: 'Auditoría',
        onTap: () => _navigateToAudit(),
      ),
    ];
  }

  // ========== NAVEGACIÓN ==========

  void _navigateToUserManagement() {
    // TODO: Implementar navegación a gestión de usuarios
    print('Navegando a gestión de usuarios');
  }

  void _navigateToReports() {
    // TODO: Implementar navegación a reportes
    print('Navegando a reportes');
  }

  void _navigateToSettings() {
    // TODO: Implementar navegación a configuración
    print('Navegando a configuración');
  }

  void _navigateToAudit() {
    // TODO: Implementar navegación a auditoría
    print('Navegando a auditoría');
  }

  void _navigateToInventory() {
    // TODO: Implementar navegación a inventario
    print('Navegando a inventario global');
  }

  void _navigateToStores() {
    // TODO: Implementar navegación a gestión de tiendas
    print('Navegando a gestión de tiendas');
  }
}