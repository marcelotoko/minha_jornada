import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainScaffoldTerapeuta extends StatelessWidget {
  const MainScaffoldTerapeuta({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indexFromPath(location),
        onDestinationSelected: (index) => context.go(_pathFromIndex(index)),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Pacientes',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_outlined),
            selectedIcon: Icon(Icons.notifications),
            label: 'Alertas',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Config',
          ),
        ],
      ),
    );
  }

  int _indexFromPath(String path) {
    if (path.startsWith('/alertas')) return 1;
    if (path.startsWith('/configuracoes')) return 2;
    return 0;
  }

  String _pathFromIndex(int index) {
    switch (index) {
      case 1:
        return '/alertas';
      case 2:
        return '/configuracoes';
      default:
        return '/pacientes';
    }
  }
}
