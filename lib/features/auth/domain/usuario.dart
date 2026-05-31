import 'tipo_usuario.dart';

/// Represents an authenticated user.
class Usuario {
  const Usuario({
    required this.id,
    required this.nome,
    required this.email,
    required this.tipo,
    this.codigoVinculo,
  });

  final String id;
  final String nome;
  final String email;
  final TipoUsuario tipo;

  /// Unique link code used by therapists to connect with patients.
  final String? codigoVinculo;

  bool get isPaciente => tipo == TipoUsuario.paciente;
  bool get isTerapeuta => tipo == TipoUsuario.terapeuta;
}
