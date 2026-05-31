import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'auth_notifier.dart';

/// Screen where a patient enters the therapist's link code.
class VinculoScreen extends ConsumerStatefulWidget {
  const VinculoScreen({super.key});

  @override
  ConsumerState<VinculoScreen> createState() => _VinculoScreenState();
}

class _VinculoScreenState extends ConsumerState<VinculoScreen> {
  final _codigoController = TextEditingController();
  bool _isLoading = false;
  String? _erro;

  @override
  void dispose() {
    _codigoController.dispose();
    super.dispose();
  }

  Future<void> _vincular() async {
    setState(() {
      _isLoading = true;
      _erro = null;
    });
    final failure = await ref
        .read(authNotifierProvider.notifier)
        .vincularTerapeuta(codigo: _codigoController.text.trim());
    if (!mounted) return;
    if (failure != null) {
      setState(() {
        _isLoading = false;
        _erro = failure.message;
      });
    } else {
      context.go('/diario');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vincular terapeuta'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              Icon(
                Icons.link_rounded,
                size: 64,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                'Conecte-se ao seu terapeuta',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Peça o código de vínculo ao seu terapeuta '
                'e insira abaixo para se conectar.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color:
                          Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              TextFormField(
                controller: _codigoController,
                decoration: InputDecoration(
                  labelText: 'Código de vínculo',
                  prefixIcon: const Icon(Icons.vpn_key_outlined),
                  border: const OutlineInputBorder(),
                  errorText: _erro,
                ),
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _vincular(),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _isLoading ? null : _vincular,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Vincular'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _isLoading ? null : () => context.go('/diario'),
                child: const Text('Pular por agora'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
