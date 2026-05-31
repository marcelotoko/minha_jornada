import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/relatorio_repository_firestore.dart';
import 'relatorio_repository.dart';

final relatorioRepositoryProvider = Provider<RelatorioRepository>(
  (_) => RelatorioRepositoryFirestore(),
);
