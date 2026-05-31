import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/alertas/presentation/alertas_screen.dart';
import '../../features/auth/presentation/cadastro_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/configuracoes/presentation/configuracoes_screen.dart';
import '../../features/pacientes/presentation/pacientes_screen.dart';
import '../widgets/main_scaffold_terapeuta.dart';

final appRouterTerapeutaProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/cadastro',
        builder: (context, state) => const CadastroScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            MainScaffoldTerapeuta(child: child),
        routes: [
          GoRoute(
            path: '/pacientes',
            builder: (context, state) => const PacientesScreen(),
          ),
          GoRoute(
            path: '/alertas',
            builder: (context, state) => const AlertasScreen(),
          ),
          GoRoute(
            path: '/configuracoes',
            builder: (context, state) => const ConfiguracoesScreen(),
          ),
        ],
      ),
    ],
  );
});
