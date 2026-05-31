import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../registro/domain/registro.dart';
import '../../registro/domain/registro_providers.dart';

/// Screen showing all diary entries in reverse chronological order.
class DiarioScreen extends ConsumerWidget {
  const DiarioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final registros = ref.watch(registrosProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meu Diário'),
        centerTitle: true,
      ),
      body: registros.when(
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erro: $e')),
        data: (list) {
          if (list.isEmpty) return const _EmptyState();
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) =>
                _RegistroCard(registro: list[index]),
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('📖', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text(
            'Nenhum registro ainda',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Toque em "Registrar" para começar sua jornada.',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _RegistroCard extends StatelessWidget {
  const _RegistroCard({required this.registro});

  final Registro registro;

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM • HH:mm');

    return Card(
      child: InkWell(
        onTap: () => _showDetail(context),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: registro.humorColor.withAlpha(30),
                ),
                child: Center(
                  child: Text(
                    registro.humorEmoji,
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          registro.humorLabel,
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(
                                color: registro.humorColor,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const Spacer(),
                        Text(
                          dateFormat.format(registro.criadoEm),
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                    if (registro.texto != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        registro.texto!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style:
                            Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                    if (registro.emocoes.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 4,
                        children: registro.emocoes
                            .take(3)
                            .map(
                              (e) => Chip(
                                label: Text(e),
                                labelStyle: const TextStyle(
                                  fontSize: 11,
                                ),
                                padding: EdgeInsets.zero,
                                materialTapTargetSize:
                                    MaterialTapTargetSize
                                        .shrinkWrap,
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (_) => _RegistroDetail(registro: registro),
    );
  }
}

class _RegistroDetail extends StatelessWidget {
  const _RegistroDetail({required this.registro});

  final Registro registro;

  @override
  Widget build(BuildContext context) {
    final dateFormat =
        DateFormat("dd 'de' MMMM 'às' HH:mm", 'pt_BR');

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.95,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: Text(
              registro.humorEmoji,
              style: const TextStyle(fontSize: 56),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            registro.humorLabel,
            style:
                Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: registro.humorColor,
                      fontWeight: FontWeight.bold,
                    ),
            textAlign: TextAlign.center,
          ),
          Text(
            dateFormat.format(registro.criadoEm),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurfaceVariant,
                ),
            textAlign: TextAlign.center,
          ),
          if (registro.texto != null) ...[
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 12),
            Text(
              registro.texto!,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
          if (registro.emocoes.isNotEmpty) ...[
            const SizedBox(height: 20),
            _DetailSection(
              title: 'Emoções',
              icon: Icons.favorite_outline,
              items: registro.emocoes,
            ),
          ],
          if (registro.gatilhos.isNotEmpty) ...[
            const SizedBox(height: 12),
            _DetailSection(
              title: 'Gatilhos',
              icon: Icons.bolt_outlined,
              items: registro.gatilhos,
            ),
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({
    required this.title,
    required this.icon,
    required this.items,
  });

  final String title;
  final IconData icon;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16),
            const SizedBox(width: 6),
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: items
              .map(
                (item) => Chip(
                  label: Text(item),
                  labelStyle: const TextStyle(fontSize: 12),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
