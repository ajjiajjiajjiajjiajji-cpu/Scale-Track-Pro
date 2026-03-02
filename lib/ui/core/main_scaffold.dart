import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:weighing_machine_manager/core/providers/auth_provider.dart';
import 'package:weighing_machine_manager/models/user_model.dart';

class MainScaffold extends ConsumerWidget {
  final Widget child;
  const MainScaffold({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserDataProvider).value;
    final isDesktop = MediaQuery.of(context).size.width >= 800;
    
    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final navigationDestinations = _getNavigationDestinations(user);
    final selectedIndex = _calculateSelectedIndex(context, navigationDestinations);

    if (isDesktop) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              extended: true,
              selectedIndex: selectedIndex,
              onDestinationSelected: (index) => _onNavigationSelected(context, index, navigationDestinations),
              destinations: navigationDestinations.map((d) => NavigationRailDestination(
                icon: Icon(d.icon),
                selectedIcon: Icon(d.selectedIcon),
                label: Text(d.label),
              )).toList(),
              trailing: Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: IconButton(
                      icon: const Icon(Icons.logout),
                      onPressed: () => ref.read(authNotifierProvider).signOut(),
                      tooltip: 'Logout',
                    ),
                  ),
                ),
              ),
            ),
            const VerticalDivider(thickness: 1, width: 1),
            Expanded(child: child),
          ],
        ),
      );
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) => _onNavigationSelected(context, index, navigationDestinations),
        destinations: navigationDestinations.map((d) => NavigationDestination(
          icon: Icon(d.icon),
          selectedIcon: Icon(d.selectedIcon),
          label: d.label,
        )).toList(),
      ),
    );
  }

  List<_NavDestination> _getNavigationDestinations(UserModel user) {
    final dests = <_NavDestination>[
      _NavDestination(label: 'Dashboard', route: '/', icon: Icons.dashboard_outlined, selectedIcon: Icons.dashboard),
      _NavDestination(label: 'Customers', route: '/customers', icon: Icons.people_outline, selectedIcon: Icons.people),
      _NavDestination(label: 'Sales', route: '/sales', icon: Icons.shopping_cart_outlined, selectedIcon: Icons.shopping_cart),
      _NavDestination(label: 'Stampings', route: '/stampings', icon: Icons.verified_outlined, selectedIcon: Icons.verified),
    ];

    if (user.role == AppRole.superAdmin) {
      dests.add(_NavDestination(label: 'Admin', route: '/admin', icon: Icons.admin_panel_settings_outlined, selectedIcon: Icons.admin_panel_settings));
    } else if (user.role == AppRole.branchAdmin) {
      dests.add(_NavDestination(label: 'Users', route: '/users', icon: Icons.manage_accounts_outlined, selectedIcon: Icons.manage_accounts));
    }

    return dests;
  }

  int _calculateSelectedIndex(BuildContext context, List<_NavDestination> destinations) {
    final location = GoRouterState.of(context).uri.path;
    
    // Exact match first
    for (int i = 0; i < destinations.length; i++) {
        if (destinations[i].route == location) return i;
    }
    
    // Prefix match
    if (location.startsWith('/customers')) return destinations.indexWhere((d) => d.route == '/customers');
    if (location.startsWith('/sales')) return destinations.indexWhere((d) => d.route == '/sales');
    if (location.startsWith('/stampings')) return destinations.indexWhere((d) => d.route == '/stampings');
    if (location.startsWith('/admin') || location.startsWith('/users')) {
      final idx = destinations.indexWhere((d) => d.route == '/admin' || d.route == '/users');
      if (idx != -1) return idx;
    }
    return 0; // fallback to Dashboard
  }

  void _onNavigationSelected(BuildContext context, int index, List<_NavDestination> destinations) {
    context.go(destinations[index].route);
  }
}

class _NavDestination {
  final String label;
  final String route;
  final IconData icon;
  final IconData selectedIcon;

  _NavDestination({
    required this.label,
    required this.route,
    required this.icon,
    required this.selectedIcon,
  });
}
