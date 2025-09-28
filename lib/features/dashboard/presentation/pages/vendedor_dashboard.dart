import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../auth/domain/entities/user.dart';
import '../widgets/dashboard_layout.dart';
import '../widgets/stats_card.dart';
import '../widgets/quick_actions.dart';

/// Dashboard principal para usuarios con rol VENDEDOR
/// Proporciona herramientas para registro de ventas y consultas de productos
class VendedorDashboard extends StatelessWidget {
  const VendedorDashboard({super.key});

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
          title: 'Panel de Ventas',
          userRole: UserRole.vendedor,
          userName: user.nombreCompleto,
          userEmail: user.email,
          body: _buildVendedorContent(context, user),
          drawerItems: _buildVendedorDrawerItems(context),
        );
      },
    );
  }

  /// Contenido principal del dashboard vendedor
  Widget _buildVendedorContent(BuildContext context, dynamic user) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildWelcomeSection(user),
          const SizedBox(height: 24),
          _buildMyStatsSection(),
          const SizedBox(height: 24),
          _buildQuickActionsSection(),
          const SizedBox(height: 24),
          _buildMyRecentSalesSection(),
          const SizedBox(height: 24),
          _buildHelpSection(),
        ],
      ),
    );
  }

  /// Sección de bienvenida personalizada
  Widget _buildWelcomeSection(dynamic user) {
    final currentHour = DateTime.now().hour;
    String greeting;
    if (currentHour < 12) {
      greeting = '¡Buenos días!';
    } else if (currentHour < 18) {
      greeting = '¡Buenas tardes!';
    } else {
      greeting = '¡Buenas noches!';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.green.shade400,
            Colors.green.shade600,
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
                Text(
                  greeting,
                  style: const TextStyle(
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
                  'Listo para hacer ventas increíbles',
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.point_of_sale,
            size: 64,
            color: Colors.white30,
          ),
        ],
      ),
    );
  }

  /// Sección de estadísticas personales del vendedor
  Widget _buildMyStatsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mis Estadísticas de Hoy',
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
              title: 'Mis Ventas',
              value: '\$1,245',
              icon: Icons.attach_money,
              color: Colors.green,
              trend: '+18%',
              trendPositive: true,
            ),
            StatsCard(
              title: 'Transacciones',
              value: '12',
              icon: Icons.receipt,
              color: Colors.blue,
              trend: '+3',
              trendPositive: true,
            ),
            StatsCard(
              title: 'Productos Vendidos',
              value: '34',
              icon: Icons.shopping_cart,
              color: Colors.orange,
              trend: '+7',
              trendPositive: true,
            ),
            StatsCard(
              title: 'Meta del Día',
              value: '78%',
              icon: Icons.trending_up,
              color: Colors.purple,
              trend: 'En progreso',
              trendPositive: true,
            ),
          ],
        ),
      ],
    );
  }

  /// Sección de acciones rápidas para vendedor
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
              title: 'Nueva Venta',
              description: 'Registrar una nueva venta',
              icon: Icons.add_shopping_cart,
              color: Colors.green,
              onTap: () => _navigateToNewSale(),
            ),
            QuickAction(
              title: 'Consultar Productos',
              description: 'Buscar productos y precios',
              icon: Icons.search,
              color: Colors.blue,
              onTap: () => _navigateToProductSearch(),
            ),
            QuickAction(
              title: 'Mis Ventas',
              description: 'Ver historial de mis ventas',
              icon: Icons.history,
              color: Colors.purple,
              onTap: () => _navigateToMySales(),
            ),
            QuickAction(
              title: 'Ayuda',
              description: 'Soporte y guías de uso',
              icon: Icons.help_outline,
              color: Colors.orange,
              onTap: () => _navigateToHelp(),
            ),
          ],
        ),
      ],
    );
  }

  /// Sección de ventas recientes del vendedor
  Widget _buildMyRecentSalesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Mis Ventas Recientes',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Icon(Icons.auto_awesome, color: Colors.amber),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: ListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _buildSaleItem(
                'Venta #1237',
                '3x Medias deportivas + 2x Medias ejecutivas',
                '\$67.50',
                '2:30 PM',
                Icons.check_circle,
                Colors.green,
              ),
              _buildSaleItem(
                'Venta #1231',
                '5x Medias casuales + 1x Medias térmicas',
                '\$125.00',
                '1:15 PM',
                Icons.check_circle,
                Colors.green,
              ),
              _buildSaleItem(
                'Venta #1228',
                '2x Medias deportivas',
                '\$34.00',
                '11:45 AM',
                Icons.check_circle,
                Colors.green,
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: OutlinedButton.icon(
                  onPressed: () => _navigateToMySales(),
                  icon: const Icon(Icons.history),
                  label: const Text('Ver Todas Mis Ventas'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Sección de ayuda y consejos
  Widget _buildHelpSection() {
    return Card(
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.lightbulb, color: Colors.blue),
                SizedBox(width: 8),
                Text(
                  'Consejo del Día',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Recuerda sugerir productos complementarios para aumentar el valor de cada venta. '
              'Las medias deportivas van bien con medias casuales.',
              style: TextStyle(color: Colors.blue),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () => _navigateToTips(),
                  icon: const Icon(Icons.tips_and_updates),
                  label: const Text('Más Consejos'),
                ),
                const SizedBox(width: 16),
                TextButton.icon(
                  onPressed: () => _navigateToHelp(),
                  icon: const Icon(Icons.help_outline),
                  label: const Text('Ayuda'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Item individual de venta
  Widget _buildSaleItem(
    String saleId,
    String products,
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
      subtitle: Text(
        products,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            amount,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.green,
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

  /// Items del drawer para vendedor
  List<DrawerItem> _buildVendedorDrawerItems(BuildContext context) {
    return [
      DrawerItem(
        icon: Icons.dashboard,
        title: 'Dashboard',
        onTap: () => Navigator.of(context).pushReplacementNamed('/vendedor'),
      ),
      DrawerItem(
        icon: Icons.add_shopping_cart,
        title: 'Nueva Venta',
        onTap: () => _navigateToNewSale(),
      ),
      DrawerItem(
        icon: Icons.search,
        title: 'Consultar Productos',
        onTap: () => _navigateToProductSearch(),
      ),
      DrawerItem(
        icon: Icons.history,
        title: 'Mis Ventas',
        onTap: () => _navigateToMySales(),
      ),
      DrawerItem(
        icon: Icons.bar_chart,
        title: 'Mis Estadísticas',
        onTap: () => _navigateToMyStats(),
      ),
      DrawerItem(
        icon: Icons.help_outline,
        title: 'Ayuda',
        onTap: () => _navigateToHelp(),
      ),
    ];
  }

  // ========== NAVEGACIÓN ==========

  void _navigateToNewSale() {
    // TODO: Implementar navegación a nueva venta
    print('Navegando a nueva venta');
  }

  void _navigateToProductSearch() {
    // TODO: Implementar navegación a búsqueda de productos
    print('Navegando a consulta de productos');
  }

  void _navigateToMySales() {
    // TODO: Implementar navegación a mis ventas
    print('Navegando a mis ventas');
  }

  void _navigateToMyStats() {
    // TODO: Implementar navegación a mis estadísticas
    print('Navegando a mis estadísticas');
  }

  void _navigateToHelp() {
    // TODO: Implementar navegación a ayuda
    print('Navegando a ayuda');
  }

  void _navigateToTips() {
    // TODO: Implementar navegación a consejos
    print('Navegando a consejos de venta');
  }
}