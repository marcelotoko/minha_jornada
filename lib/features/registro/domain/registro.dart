import 'package:flutter/material.dart';

/// Represents a single emotional diary entry.
class Registro {
  const Registro({
    required this.id,
    required this.humor,
    required this.criadoEm,
    this.texto,
    this.emocoes = const [],
    this.gatilhos = const [],
    this.tags = const [],
    this.compartilhado = false,
  });

  final String id;

  /// Mood score from 1 (very negative) to 5 (very positive).
  final int humor;
  final String? texto;
  final List<String> emocoes;
  final List<String> gatilhos;
  final List<String> tags;
  final bool compartilhado;
  final DateTime criadoEm;

  /// Returns an emoji representing the humor level.
  String get humorEmoji {
    return switch (humor) {
      1 => '😢',
      2 => '😟',
      3 => '😐',
      4 => '🙂',
      5 => '😁',
      _ => '😐',
    };
  }

  /// Returns a label for the humor level.
  String get humorLabel {
    return switch (humor) {
      1 => 'Muito mal',
      2 => 'Mal',
      3 => 'Neutro',
      4 => 'Bem',
      5 => 'Muito bem',
      _ => 'Neutro',
    };
  }

  /// Returns the color associated with this humor level.
  Color get humorColor {
    return switch (humor) {
      1 => const Color(0xFFE53935),
      2 => const Color(0xFFFF7043),
      3 => const Color(0xFFFFB300),
      4 => const Color(0xFF66BB6A),
      5 => const Color(0xFF26A69A),
      _ => const Color(0xFFFFB300),
    };
  }

  Registro copyWith({
    String? id,
    int? humor,
    String? texto,
    List<String>? emocoes,
    List<String>? gatilhos,
    List<String>? tags,
    bool? compartilhado,
    DateTime? criadoEm,
  }) =>
      Registro(
        id: id ?? this.id,
        humor: humor ?? this.humor,
        texto: texto ?? this.texto,
        emocoes: emocoes ?? this.emocoes,
        gatilhos: gatilhos ?? this.gatilhos,
        tags: tags ?? this.tags,
        compartilhado: compartilhado ?? this.compartilhado,
        criadoEm: criadoEm ?? this.criadoEm,
      );
}
