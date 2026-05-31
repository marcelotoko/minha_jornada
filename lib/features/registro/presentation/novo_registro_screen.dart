import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'novo_registro_notifier.dart';

const _emocoes = [
  'Alegria', 'Tristeza', 'Ansiedade', 'Raiva',
  'Medo', 'Gratidão', 'Amor', 'Frustração',
  'Exaustão', 'Esperança',
];

const _gatilhos = [
  'Trabalho', 'Família', 'Relacionamento', 'Saúde',
  'Finanças', 'Sono ruim', 'Solidão', 'Mudança',
];

/// Ultra-fast emotional entry screen.
class NovoRegistroScreen extends ConsumerStatefulWidget {
  const NovoRegistroScreen({super.key});

  @override
  ConsumerState<NovoRegistroScreen> createState() =>
      _NovoRegistroScreenState();
}

class _NovoRegistroScreenState
    extends ConsumerState<NovoRegistroScreen> {
  final _textoController = TextEditingController();

  @override
  void dispose() {
    _textoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notifier =
        ref.read(novoRegistroNotifierProvider.notifier);
    final state = ref.watch(novoRegistroNotifierProvider);

    ref.listen<NovoRegistroState>(
      novoRegistroNotifierProvider,
      (_, next) {
        if (next.saved) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Registro salvo! 💜')),
          );
          Navigator.of(context).pop();
        }
      },
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Como você está?'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _HumorSelector(
              humor: state.humor,
              onChanged: notifier.setHumor,
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _textoController,
              decoration: const InputDecoration(
                hintText: 'O que está acontecendo? (opcional)',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              maxLines: 4,
              onChanged: notifier.setTexto,
            ),
            const SizedBox(height: 20),
            _ChipSection(
              title: 'Emoções',
              icon: Icons.favorite_outline,
              options: _emocoes,
              selected: state.emocoesSelecionadas,
              onToggle: notifier.toggleEmocao,
            ),
            const SizedBox(height: 12),
            _ChipSection(
              title: 'Gatilhos',
              icon: Icons.bolt_outlined,
              options: _gatilhos,
              selected: state.gatilhosSelecionados,
              onToggle: notifier.toggleGatilho,
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: state.isLoading ? null : notifier.salvar,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: state.isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Salvar registro'),
            ),
          ],
        ),
      ),
    );
  }
}

class _HumorSelector extends StatelessWidget {
  const _HumorSelector({
    required this.humor,
    required this.onChanged,
  });

  final int humor;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          _labelFor(humor),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(5, (i) {
            final level = i + 1;
            final isSelected = humor == level;
            return GestureDetector(
              onTap: () => onChanged(level),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: isSelected ? 64 : 52,
                height: isSelected ? 64 : 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? _colorFor(level).withAlpha(40)
                      : Colors.transparent,
                  border: Border.all(
                    color: isSelected
                        ? _colorFor(level)
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(
                    _emojiFor(level),
                    style: TextStyle(
                      fontSize: isSelected ? 36 : 28,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  String _emojiFor(int level) => switch (level) {
        1 => '😢',
        2 => '😟',
        3 => '😐',
        4 => '🙂',
        5 => '😁',
        _ => '😐',
      };

  String _labelFor(int level) => switch (level) {
        1 => 'Muito mal',
        2 => 'Mal',
        3 => 'Neutro',
        4 => 'Bem',
        5 => 'Muito bem',
        _ => 'Neutro',
      };

  Color _colorFor(int level) => switch (level) {
        1 => const Color(0xFFE53935),
        2 => const Color(0xFFFF7043),
        3 => const Color(0xFFFFB300),
        4 => const Color(0xFF66BB6A),
        5 => const Color(0xFF26A69A),
        _ => const Color(0xFFFFB300),
      };
}

class _ChipSection extends StatefulWidget {
  const _ChipSection({
    required this.title,
    required this.icon,
    required this.options,
    required this.selected,
    required this.onToggle,
  });

  final String title;
  final IconData icon;
  final List<String> options;
  final List<String> selected;
  final ValueChanged<String> onToggle;

  @override
  State<_ChipSection> createState() => _ChipSectionState();
}

class _ChipSectionState extends State<_ChipSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Icon(widget.icon, size: 18),
                const SizedBox(width: 8),
                Text(
                  widget.title,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                if (widget.selected.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${widget.selected.length}',
                      style: TextStyle(
                        fontSize: 12,
                        color:
                            Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                const Spacer(),
                Icon(
                  _expanded
                      ? Icons.expand_less
                      : Icons.expand_more,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
        if (_expanded)
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: widget.options.map((option) {
              final isSelected = widget.selected.contains(option);
              return FilterChip(
                label: Text(option),
                selected: isSelected,
                onSelected: (_) => widget.onToggle(option),
              );
            }).toList(),
          ),
      ],
    );
  }
}
