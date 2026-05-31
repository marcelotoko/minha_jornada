import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_flavor.dart';
import 'core/router/app_router_paciente.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: true);
  AppFlavor.init(Flavor.paciente);
  runApp(const ProviderScope(child: MinhaJornadaPacienteApp()));
}

class MinhaJornadaPacienteApp extends ConsumerWidget {
  const MinhaJornadaPacienteApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterPacienteProvider);

    return MaterialApp.router(
      title: 'Minha Jornada',
      theme: AppTheme.pacienteLight,
      darkTheme: AppTheme.pacienteDark,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
