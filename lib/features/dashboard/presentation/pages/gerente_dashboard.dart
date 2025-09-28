import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../auth/domain/entities/user.dart';
import '../widgets/dashboard_layout.dart';
import '../widgets/stats_card.dart';
import '../widgets/quick_actions.dart';

/// Dashboard principal para usuarios con rol GERENTE
/// Proporciona gestión de tienda específica y operaciones de gerencia
class GerenteDashboard extends StatelessWidget {
  const GerenteDashboard({super.key});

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
          title: 'Panel de Gerencia',
          userRole: UserRole.gerente,
          userName: user.nombreCompleto,
          userEmail: user.email,
          body: _buildGerenteContent(context, user),
          drawerItems: _buildGerenteDrawerItems(context),
        );
      },
    );
  }

  /// Contenido principal del dashboard gerente
  Widget _buildGerenteContent(BuildContext context, dynamic user) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildWelcomeSection(user),
          const SizedBox(height: 24),
          _buildStoreInfoSection(),
          const SizedBox(height: 24),
          _buildStatsSection(),
          const SizedBox(height: 24),
          _buildQuickActionsSection(),
          const SizedBox(height: 24),
          _buildTodaysSalesSection(),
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
            Colors.blue.shade400,
            Colors.blue.shade600,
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
                  '¡Buen día, Gerente!',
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
                Text(
                  user.tiendaId != null ? 'Tienda: ${user.tiendaId}' : 'Sin tienda asignada',
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.manage_accounts,
            size: 64,
            color: Colors.white30,
          ),
        ],
      ),
    );
  }

  /// Información de la tienda asignada
  Widget _buildStoreInfoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.store, color: Colors.blue),
                SizedBox(width: 8),
                Text(
                  'Información de la Tienda',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStoreInfoItem(
                    'Tienda Centro',
                    'Av. Principal 123',
                    Icons.location_on,
                  ),
                ),
                Expanded(
                  child: _buildStoreInfoItem(
                    'Horario',
                    '8:00 AM - 8:00 PM',
                    Icons.access_time,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildStoreInfoItem(
                    'Vendedores',
                    '4 activos',
                    Icons.people,
                  ),
                ),
                Expanded(
                  child: _buildStoreInfoItem(
                    'Estado',
                    'Operativa',
                    Icons.check_circle,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStoreInfoItem(String title, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Sección de estadísticas de la tienda
  Widget _buildStatsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Estadísticas de Hoy',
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
              title: 'Ventas de Hoy',
              value: '\$3,450',
              icon: Icons.today,
              color: Colors.green,
              trend: '+15%',
              trendPositive: true,
            ),
            StatsCard(
              title: 'Transacciones',
              value: '47',
              icon: Icons.receipt,
              color: Colors.blue,
              trend: '+8',
              trendPositive: true,
            ),
            StatsCard(
              title: 'Productos Vendidos',
              value: '156',
              icon: Icons.shopping_bag,
              color: Colors.orange,
              trend: '+23',
              trendPositive: true,
            ),
            StatsCard(
              title: 'Inventario Bajo',
              value: '12',
              icon: Icons.warning,
              color: Colors.red,
              trend: '-3',
              trendPositive: false,
            ),
          ],
        ),
      ],
    );
  }

  /// Sección de acciones rápidas para gerente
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
              title: 'Gestionar Inventario',
              description: 'Ver y actualizar stock de productos',
              icon: Icons.inventory_2,
              color: Colors.blue,
              onTap: () => _navigateToInventory(),
            ),
            QuickAction(
              title: 'Reportes de Ventas',
              description: 'Ver reportes detallados de la tienda',
              icon: Icons.bar_chart,
              color: Colors.green,
              onTap: () => _navigateToSalesReports(),
            ),
            QuickAction(
              title: 'Gestionar Vendedores',
              description: 'Administrar equipo de vendedores',
              icon: Icons.group,
              color: Colors.purple,
              onTap: () => _navigateToStaffManagement(),
            ),
            QuickAction(
              title: 'Configurar Precios',
              description: 'Ajustar precios y promociones',
              icon: Icons.price_change,
              color: Colors.orange,
              onTap: () => _navigateToPricing(),
            ),
          ],
        ),
      ],
    );
  }

  /// Sección de ventas del día
  Widget _buildTodaysSalesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ventas de Hoy',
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
              _buildSaleItem(
                'Venta #1234',
                'Carlos Pérez',
                '\$125.50',
                '10:30 AM',
                Icons.check_circle,
                Colors.green,
              ),
              _buildSaleItem(
                'Venta #1235',
                'Ana Martínez',
                '\$89.00',
                '11:15 AM',
                Icons.check_circle,
                Colors.green,
              ),
              _buildSaleItem(
                'Venta #1236',
                'Luis García',
                '\$234.75',
                '12:00 PM',
                Icons.check_circle,
                Colors.green,
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton(
                  onPressed: () => _navigateToAllSales(),
                  child: const Text('Ver Todas las Ventas'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Item individual de venta
  Widget _buildSaleItem(
    String saleId,
    String vendedor,
    String amount,
    String time,
    IconData icon,
    Color color,
  ) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withOpacity(0.1),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        saleId,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      subtitle: Text('Vendedor: $vendedor'),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            amount,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          Text(
            time,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  /// Items del drawer para gerente
  List<DrawerItem> _buildGerenteDrawerItems(BuildContext context) {
    return [
      DrawerItem(
        icon: Icons.dashboard,
        title: 'Dashboard',
        onTap: () => Navigator.of(context).pushReplacementNamed('/gerente'),
      ),
      DrawerItem(
        icon: Icons.inventory_2,
        title: 'Inventario',
        onTap: () => _navigateToInventory(),
      ),
      DrawerItem(
        icon: Icons.bar_chart,
        title: 'Reportes de Ventas',
        onTap: () => _navigateToSalesReports(),
      ),
      DrawerItem(
        icon: Icons.group,
        title: 'Gestión de Vendedores',
        onTap: () => _navigateToStaffManagement(),
      ),
      DrawerItem(
        icon: Icons.price_change,
        title: 'Configurar Precios',
        onTap: () => _navigateToPricing(),
      ),
      DrawerItem(
        icon: Icons.receipt_long,
        title: 'Todas las Ventas',
        onTap: () => _navigateToAllSales(),
      ),
    ];
  }

  // ========== NAVEGACIÓN ==========

  void _navigateToInventory() {
    // TODO: Implementar navegación a inventario
    print('Navegando a gestión de inventario');
  }

  void _navigateToSalesReports() {
    // TODO: Implementar navegación a reportes de ventas
    print('Navegando a reportes de ventas');
  }

  void _navigateToStaffManagement() {
    // TODO: Implementar navegación a gestión de vendedores
    print('Navegando a gestión de vendedores');
  }

  void _navigateToPricing() {
    // TODO: Implementar navegación a configuración de precios
    print('Navegando a configuración de precios');
  }

  void _navigateToAllSales() {
    // TODO: Implementar navegación a todas las ventas
    print('Navegando a todas las ventas');
  }
}