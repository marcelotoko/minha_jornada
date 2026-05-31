import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_flavor.dart';
import 'core/router/app_router_terapeuta.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: true);
  AppFlavor.init(Flavor.terapeuta);
  runApp(const ProviderScope(child: MinhaJornadaTerapeutaApp()));
}

class MinhaJornadaTerapeutaApp extends ConsumerWidget {
  const MinhaJornadaTerapeutaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterTerapeutaProvider);

    return MaterialApp.router(
      title: 'Minha Jornada — Terapeuta',
      theme: AppTheme.terapeutaLight,
      darkTheme: AppTheme.terapeutaDark,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
