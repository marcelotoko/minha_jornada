import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainScaffoldPaciente extends StatelessWidget {
  const MainScaffoldPaciente({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;

    return Scaffold(
      body: child,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/registro'),
        icon: const Icon(Icons.edit_note),
        label: const Text('Registrar'),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavItem(
              icon: Icons.book_outlined,
              label: 'Diário',
              path: '/diario',
              currentPath: location,
            ),
            _NavItem(
              icon: Icons.task_outlined,
              label: 'Tarefas',
              path: '/tarefas',
              currentPath: location,
            ),
            const SizedBox(width: 64),
            _NavItem(
              icon: Icons.insights_outlined,
              label: 'Insights',
              path: '/insights',
              currentPath: location,
            ),
            _NavItem(
              icon: Icons.settings_outlined,
              label: 'Config',
              path: '/configuracoes',
              currentPath: location,
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.path,
    required this.currentPath,
  });

  final IconData icon;
  final String label;
  final String path;
  final String currentPath;

  @override
  Widget build(BuildContext context) {
    final isActive = currentPath.startsWith(path);
    final color = isActive
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.onSurfaceVariant;

    return InkWell(
      onTap: () => context.go(path),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color),
            Text(label, style: TextStyle(fontSize: 11, color: color)),
          ],
        ),
      ),
    );
  }
}
