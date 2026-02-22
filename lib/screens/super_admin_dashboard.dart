import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:airo_argus/providers/auth_provider.dart';
import 'package:airo_argus/screens/dashboard/empresas_screen.dart';
import 'package:airo_argus/screens/dashboard/usuarios_screen.dart';
import 'package:airo_argus/screens/dashboard/planes_screen.dart';

class SuperAdminDashboard extends StatefulWidget {
  const SuperAdminDashboard({super.key});

  @override
  State<SuperAdminDashboard> createState() => _SuperAdminDashboardState();
}

class _SuperAdminDashboardState extends State<SuperAdminDashboard> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    // Placeholder for Dashboard
    const Center(
      child: Text('Dashboard Overview', style: TextStyle(fontSize: 24)),
    ),
    // Planes Screen
    const PlanesScreen(),
    // Empresas Screen
    const EmpresasScreen(),
    // Usuarios Screen
    const UsuariosScreen(),
    // Placeholder for Settings
    const Center(child: Text('Configuración', style: TextStyle(fontSize: 24))),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent, // Allow global gradient
      body: Row(
        children: [
          NavigationRail(
            backgroundColor: Colors.black.withValues(
              alpha: 0.2,
            ), // Semi-transparent rail
            selectedIndex: _selectedIndex,
            onDestinationSelected: (int index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            labelType: NavigationRailLabelType.all,
            leading: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24.0),
              child: Image.asset(
                'assets/icon/argus.png',
                height: 40,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.shield_moon,
                  size: 40,
                  color: Colors.white,
                ),
              ),
            ),
            trailing: Padding(
              padding: const EdgeInsets.only(top: 24.0),
              child: IconButton(
                icon: const Icon(Icons.logout, color: Colors.redAccent),
                onPressed: () {
                  Provider.of<AuthProvider>(context, listen: false).logout();
                },
                tooltip: 'Logout',
              ),
            ),
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard),
                label: Text('Dashboard'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.assignment_outlined),
                selectedIcon: Icon(Icons.assignment),
                label: Text('Planes'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.business_outlined),
                selectedIcon: Icon(Icons.business),
                label: Text('Empresas'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.group_outlined),
                selectedIcon: Icon(Icons.group),
                label: Text('Usuarios'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings),
                label: Text('Config'),
              ),
            ],
          ),
          const VerticalDivider(thickness: 1, width: 1, color: Colors.white10),
          Expanded(child: _pages[_selectedIndex]),
        ],
      ),
    );
  }
}
