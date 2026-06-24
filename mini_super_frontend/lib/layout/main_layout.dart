import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../services/auth_service.dart';
import '../screens/login_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/productos_screen.dart';
import '../screens/ventas_screen.dart';
import '../screens/compras_screen.dart';
import '../screens/inventario_screen.dart';
import '../screens/reportes_screen.dart';

class MainLayout extends StatelessWidget {
  final String title;
  final Widget child;

  const MainLayout({super.key, required this.title, required this.child});

  Future<void> _logout(BuildContext context) async {
    await AuthService.logout();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 900;

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: isMobile ? _Sidebar(onLogout: () => _logout(context)) : null,
      appBar: isMobile
          ? AppBar(
              title: Text(title),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            )
          : null,
      body: Row(
        children: [
          if (!isMobile) _Sidebar(onLogout: () => _logout(context)),
          Expanded(
            child: Column(
              children: [
                if (!isMobile) _TopBar(title: title),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(isMobile ? 16 : 24),
                    child: child,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  final VoidCallback onLogout;

  const _Sidebar({required this.onLogout});

  void _goTo(BuildContext context, Widget screen) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 270,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF063B8E), Color(0xFF0B5ED7)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 18),
            const _Logo(),
            const SizedBox(height: 18),
            _MenuItem(
              icon: Icons.dashboard_rounded,
              text: 'Dashboard',
              active: true,
              onTap: () => _goTo(context, const DashboardScreen()),
            ),
            _MenuItem(
              icon: Icons.inventory_2_rounded,
              text: 'Productos',
              onTap: () => _goTo(context, const ProductosScreen()),
            ),
            _MenuItem(
              icon: Icons.point_of_sale_rounded,
              text: 'Ventas',
              onTap: () => _goTo(context, const VentasScreen()),
            ),
            _MenuItem(
              icon: Icons.shopping_bag_rounded,
              text: 'Compras',
              onTap: () => _goTo(context, const ComprasScreen()),
            ),
            _MenuItem(
              icon: Icons.warehouse_rounded,
              text: 'Inventario',
              onTap: () => _goTo(context, const InventarioScreen()),
            ),
            _MenuItem(
              icon: Icons.receipt_long_rounded,
              text: 'Reportes',
              onTap: () => _goTo(context, const ReportesScreen()),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                tileColor: Colors.white.withOpacity(0.12),
                leading: const Icon(Icons.logout_rounded, color: Colors.white),
                title: const Text(
                  'Cerrar sesión',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onTap: onLogout,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return const ListTile(
      leading: CircleAvatar(
        radius: 24,
        backgroundColor: Colors.white,
        child: Icon(
          Icons.storefront_rounded,
          color: AppColors.primary,
          size: 28,
        ),
      ),
      title: Text(
        'Mini Súper',
        style: TextStyle(
          color: Colors.white,
          fontSize: 19,
          fontWeight: FontWeight.w900,
        ),
      ),
      subtitle: Text(
        'Sistema de Facturación',
        style: TextStyle(color: Colors.white70, fontSize: 12),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool active;
  final VoidCallback? onTap;

  const _MenuItem({
    required this.icon,
    required this.text,
    this.active = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        tileColor: active ? Colors.white.withOpacity(0.18) : Colors.transparent,
        leading: Icon(icon, color: Colors.white),
        title: Text(
          text,
          style: TextStyle(
            color: Colors.white,
            fontWeight: active ? FontWeight.w900 : FontWeight.w600,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final String title;

  const _TopBar({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
            ),
          ),
          const Spacer(),
          const CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primaryLight,
            child: Icon(Icons.person_rounded, color: AppColors.primary),
          ),
          const SizedBox(width: 10),
          const Text(
            'Administrador',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
