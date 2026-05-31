import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/cadastro_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/vinculo_screen.dart';
import '../../features/configuracoes/presentation/configuracoes_screen.dart';
import '../../features/diario/presentation/diario_screen.dart';
import '../../features/insights/presentation/insights_screen.dart';
import '../../features/registro/presentation/novo_registro_screen.dart';
import '../../features/relatorio/presentation/relatorio_screen.dart';
import '../../features/tarefas/presentation/tarefas_screen.dart';
import '../widgets/main_scaffold_paciente.dart';

final appRouterPacienteProvider = Provider<GoRouter>((ref) {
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
      GoRoute(
        path: '/vinculo',
        builder: (context, state) => const VinculoScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            MainScaffoldPaciente(child: child),
        routes: [
          GoRoute(
            path: '/diario',
            builder: (context, state) => const DiarioScreen(),
          ),
          GoRoute(
            path: '/registro',
            builder: (context, state) => const NovoRegistroScreen(),
          ),
          GoRoute(
            path: '/tarefas',
            builder: (context, state) => const TarefasScreen(),
          ),
          GoRoute(
            path: '/insights',
            builder: (context, state) => const InsightsScreen(),
          ),
          GoRoute(
            path: '/relatorio',
            builder: (context, state) => const RelatorioScreen(),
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
