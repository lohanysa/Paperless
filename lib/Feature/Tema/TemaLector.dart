import 'package:ConejoLector/Domain/Entities/PreferenciasLector.dart';
import 'package:ConejoLector/Feature/Tema/TemaApp.dart';
import 'package:flutter/material.dart';

/// Colores del lector EPUB. Son independientes del tema de la app.
class TemaLector {
  final String nombre;
  final Brightness brillo;

  /// Fondo de la página.
  final Color fondo;

  /// Barras, índice y panel de apariencia.
  final Color superficie;
  final Color titulo;
  final Color texto;
  final Color secundario;

  /// Tema de los controles (deslizadores, botones, indicadores).
  final ThemeData controles;

  const TemaLector._({
    required this.nombre,
    required this.brillo,
    required this.fondo,
    required this.superficie,
    required this.titulo,
    required this.texto,
    required this.secundario,
    required this.controles,
  });

  bool get esOscuro => brillo == Brightness.dark;

  static TemaLector de(TemaLectura tema) => switch (tema) {
    TemaLectura.claro => claro,
    TemaLectura.sepia => sepia,
    TemaLectura.noche => noche,
  };

  static final claro = TemaLector._(
    nombre: 'Claro',
    brillo: Brightness.light,
    fondo: const Color(0xFFFAF8F3),
    superficie: Colors.white,
    titulo: const Color(0xFF2B2B2B),
    texto: const Color(0xFF2B2B2B),
    secundario: const Color(0xFF66645F),
    controles: TemaApp.lectorClaro,
  );

  static final sepia = TemaLector._(
    nombre: 'Sepia',
    brillo: Brightness.light,
    fondo: const Color(0xFFF4ECD8),
    superficie: const Color(0xFFFBF5E6),
    titulo: const Color(0xFF4A3B2A),
    texto: const Color(0xFF4A3B2A),
    secundario: const Color(0xFF75624A),
    controles: TemaApp.lectorClaro,
  );

  static final noche = TemaLector._(
    nombre: 'Noche',
    brillo: Brightness.dark,
    fondo: Paleta.fondo,
    superficie: Paleta.superficie,
    titulo: Paleta.titulo,
    texto: Paleta.texto,
    secundario: Paleta.textoSecundario,
    controles: TemaApp.oscuro,
  );
}

extension FuenteLecturaVista on FuenteLectura {
  String get nombre => switch (this) {
    FuenteLectura.literata => 'Literata',
    FuenteLectura.merriweather => 'Merriweather',
    FuenteLectura.atkinson => 'Atkinson',
    FuenteLectura.sistema => 'Sistema',
  };

  /// Familia declarada en pubspec.yaml; `null` = la del teléfono.
  String? get familia => switch (this) {
    FuenteLectura.literata => 'Literata',
    FuenteLectura.merriweather => 'Merriweather',
    FuenteLectura.atkinson => 'AtkinsonHyperlegible',
    FuenteLectura.sistema => null,
  };
}
