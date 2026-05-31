import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/paciente_providers.dart';
import '../domain/paciente_resumo.dart';

/// Bottom sheet for creating and sending a task to a patient.
class NovaTarefaSheet extends ConsumerStatefulWidget {
  const NovaTarefaSheet({super.key, required this.paciente});

  final PacienteResumo paciente;

  @override
  ConsumerState<NovaTarefaSheet> createState() =>
      _NovaTarefaSheetState();
}

class _NovaTarefaSheetState
    extends ConsumerState<NovaTarefaSheet> {
  final _formKey = GlobalKey<FormState>();
  final _tituloController = TextEditingController();
  final _descricaoController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _tituloController.dispose();
    _descricaoController.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    await ref.read(pacienteRepositoryProvider).enviarTarefa(
          pacienteId: widget.paciente.id,
          titulo: _tituloController.text.trim(),
          descricao: _descricaoController.text.trim(),
        );
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Tarefa enviada para ${widget.paciente.nome}! ✅',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  'Nova tarefa',
                  style:
                      Theme.of(context).textTheme.titleLarge,
                ),
                const Spacer(),
                Text(
                  widget.paciente.nome,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _tituloController,
              decoration: const InputDecoration(
                labelText: 'Título',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Informe o título da tarefa.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descricaoController,
              decoration: const InputDecoration(
                labelText: 'Descrição',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              maxLines: 4,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Informe a descrição.';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _isLoading ? null : _enviar,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2),
                    )
                  : const Text('Enviar tarefa'),
            ),
          ],
        ),
      ),
    );
  }
}
