import 'package:flutter/material.dart';

/// Paleta de la aplicación. Los contrastes indicados son WCAG.
abstract final class Paleta {
  static const fondo = Color(0xFF1E241E);

  /// Tarjetas, menú, diálogos y barras flotantes.
  static const superficie = Color(0xFF283028);

  /// Bordes decorativos, pistas de progreso y portadas vacías.
  static const borde = Color(0xFF323B32);

  /// Contorno de campos de texto e interruptores (4.1:1 sobre el fondo).
  static const contorno = Color(0xFF7A8577);

  /// Acento para rellenos; encima va [sobreAcento], nunca blanco ni gris.
  static const acento = Color(0xFF849310);

  /// Acento para texto, iconos y enlaces (6.9:1 sobre el fondo).
  static const acentoClaro = Color(0xFFA3B52A);

  /// Acento para texto e iconos sobre fondos claros.
  static const acentoOscuro = Color(0xFF5C6700);
  static const sobreAcento = Color(0xFF121612);

  static const titulo = Color(0xFFE3E6E0);
  static const texto = Color(0xFFBDBDBD);
  static const textoSecundario = Color(0xFF8F978C);
  static const error = Color(0xFFF2A097);
}

abstract final class TemaApp {
  /// Botones con esquinas rectas en toda la app.
  static const _formaBoton = RoundedRectangleBorder();

  static final ThemeData oscuro = _crearOscuro();

  /// Controles del lector EPUB en sus temas de fondo claro.
  static final ThemeData lectorClaro = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Paleta.acento,
    ).copyWith(primary: Paleta.acentoOscuro, onPrimary: Colors.white),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(shape: _formaBoton),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(shape: _formaBoton),
    ),
  );

  static ThemeData _crearOscuro() {
    const esquema = ColorScheme.dark(
      primary: Paleta.acentoClaro,
      onPrimary: Paleta.sobreAcento,
      primaryContainer: Paleta.acento,
      onPrimaryContainer: Paleta.sobreAcento,
      secondary: Paleta.acentoClaro,
      onSecondary: Paleta.sobreAcento,
      secondaryContainer: Paleta.borde,
      onSecondaryContainer: Paleta.titulo,
      tertiary: Paleta.acentoClaro,
      onTertiary: Paleta.sobreAcento,
      error: Paleta.error,
      onError: Paleta.sobreAcento,
      surface: Paleta.fondo,
      onSurface: Paleta.texto,
      onSurfaceVariant: Paleta.textoSecundario,
      surfaceContainerLowest: Paleta.fondo,
      surfaceContainerLow: Paleta.superficie,
      surfaceContainer: Paleta.superficie,
      surfaceContainerHigh: Paleta.superficie,
      surfaceContainerHighest: Paleta.borde,
      outline: Paleta.contorno,
      outlineVariant: Paleta.borde,
      inverseSurface: Paleta.titulo,
      onInverseSurface: Paleta.fondo,
      inversePrimary: Paleta.acentoOscuro,
      surfaceTint: Colors.transparent,
    );
    const titulo = TextStyle(color: Paleta.titulo);

    return ThemeData(
      colorScheme: esquema,
      scaffoldBackgroundColor: Paleta.fondo,
      textTheme: const TextTheme(
        headlineLarge: titulo,
        headlineMedium: titulo,
        headlineSmall: titulo,
        titleLarge: titulo,
        titleMedium: titulo,
        titleSmall: titulo,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Paleta.fondo,
        foregroundColor: Paleta.titulo,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: Paleta.acento,
          foregroundColor: Paleta.sobreAcento,
          shape: _formaBoton,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(shape: _formaBoton),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(shape: _formaBoton),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(shape: _formaBoton),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        shape: _formaBoton,
      ),
      // Los chips de la app son accesos rápidos que se pulsan como botones.
      chipTheme: const ChipThemeData(shape: _formaBoton),
    );
  }
}
