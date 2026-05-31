import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  // Cores — Paciente (tons suaves, acolhedores, lilás/verde-água)
  static const _pacientePrimaryColor = Color(0xFF7C6EAF); // lilás
  static const _pacienteSecondaryColor = Color(0xFF6DBEA8); // verde-água

  // Cores — Terapeuta (tons profissionais, azul-escuro/teal)
  static const _terapeutaPrimaryColor = Color(0xFF2D5F8A); // azul profissional
  static const _terapeutaSecondaryColor = Color(0xFF3AAFA9); // teal

  static ThemeData get pacienteLight => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _pacientePrimaryColor,
          secondary: _pacienteSecondaryColor,
        ),
        fontFamily: 'Roboto',
      );

  static ThemeData get pacienteDark => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _pacientePrimaryColor,
          secondary: _pacienteSecondaryColor,
          brightness: Brightness.dark,
        ),
        fontFamily: 'Roboto',
      );

  static ThemeData get terapeutaLight => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _terapeutaPrimaryColor,
          secondary: _terapeutaSecondaryColor,
        ),
        fontFamily: 'Roboto',
      );

  static ThemeData get terapeutaDark => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _terapeutaPrimaryColor,
          secondary: _terapeutaSecondaryColor,
          brightness: Brightness.dark,
        ),
        fontFamily: 'Roboto',
      );
}
