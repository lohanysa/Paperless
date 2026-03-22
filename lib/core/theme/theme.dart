import 'package:flutter/material.dart';

/// AppTheme
/// Contiene la definición de los diferentes temas de la aplicación (Predeterminado, Oscuro y Claro).
/// Cada tema aplica una paleta de colores particular a los componentes principales de Material Design.
class AppTheme {
  // ===========================================================================
  // 1. TEMA PREDETERMINADO
  // Colores: Morado, gris, azul y blanco.
  // ===========================================================================
  static ThemeData get defaultTheme {
    return ThemeData(
      useMaterial3: true,
      // El color principal (Primary) se usa para AppBars, botones principales (ElevatedButton) y elementos activos.
      primaryColor: Colors.purple,
      // El esquema de colores mapea nuestra paleta a los componentes de la interfaz.
      colorScheme: const ColorScheme.light(
        primary: Colors.purple,          // Componentes primarios, FAB, tabs activos.
        secondary: Colors.blue,          // Componentes secundarios, acentos, botones de acción flotante alternativos.
        surface: Colors.white,           // Color de fondo para tarjetas (Card), menús y hojas inferiores (BottomSheets).
        //background: Colors.white,        // Fondo general de los Scaffold (pantallas).
        onPrimary: Colors.white,         // Color del texto/ícono usado sobre el color primary (e.g., texto en botón morado).
        onSecondary: Colors.white,       // Color del texto/ícono sobre el color secondary.
        onSurface: Colors.black87,       // Color del texto principal sobre superficies blancas (tarjetas).
        //onBackground: Colors.black87,    // Color del texto general en la aplicación.
      ),
      scaffoldBackgroundColor: Colors.white, // Fondo principal de las pantallas
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white, // Texto e íconos en el AppBar
      ),
      // Configuramos elementos grises para divisores o textos secundarios.
      dividerColor: Colors.grey.shade300,
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: Colors.black87), // Texto común
        bodySmall: TextStyle(color: Colors.grey),     // Texto secundario o descriptivo
      ),
    );
  }

  // ===========================================================================
  // 2. TEMA OSCURO
  // Colores: Tonos de grises (claro a oscuro), azul oscuro y chocolate oscuro.
  // Restricción: El fondo debe ser gris muy oscuro (#121212), nunca negro puro (#000000).
  // ===========================================================================
  static ThemeData get darkTheme {
    // Definimos los colores para mantener consistencia
    const Color veryDarkGrey = Color(0xFF121212); // Gris muy oscuro para el fondo (no es #000000)
    const Color darkSurfaceGrey = Color(0xFF1E1E1E); // Gris oscuro para tarjetas y superficies
    const Color darkBlue = Color(0xFF0D47A1); // Azul oscuro
    const Color darkChocolate = Color(0xFF3E2723); // Chocolate oscuro
    const Color lightTextGrey = Color(0xFFE0E0E0); // Gris claro para texto legible

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: darkBlue,
      scaffoldBackgroundColor: veryDarkGrey, // Fondo base que no cansa la vista de noche
      colorScheme: const ColorScheme.dark(
        primary: darkBlue,               // Aplicado en botones primarios y resaltes
        secondary: darkChocolate,        // Aplicado a acentos, como FloatingActionButtons secundarios
        surface: darkSurfaceGrey,        // Aplicado a ListTiles, Cards, BottomNavigationBar
        //background: veryDarkGrey,        // Aplicado a la estructura principal
        onPrimary: lightTextGrey,        // Texto sobre el azul oscuro
        onSecondary: lightTextGrey,      // Texto sobre el chocolate oscuro
        onSurface: lightTextGrey,        // Texto sobre las tarjetas grises
        //onBackground: lightTextGrey,     // Texto general de la app
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: darkSurfaceGrey, // AppBar contrastante con el fondo muy oscuro
        foregroundColor: lightTextGrey,
      ),
      cardTheme: const CardThemeData(
        color: darkSurfaceGrey, // Tarjetas un poco más claras que el fondo para crear jerarquía
      ),
      dividerColor: Colors.grey.shade800, // Divisores sutiles de gris oscuro
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: lightTextGrey), // Texto claro para alto contraste con fondo gris oscuro
        bodySmall: TextStyle(color: Colors.grey),
      ),
    );
  }

  // ===========================================================================
  // 3. TEMA CLARO (Pastel)
  // Colores: Blanco (no puro), chocolate pastel, morado pastel, gris, celeste pastel.
  // Restricción: El fondo debe tener un tono pastel (ligeramente tintado) para no cansar la vista.
  // ===========================================================================
  static ThemeData get lightTheme {
    // Definimos la paleta pastel
    const Color pastelBackground = Color(0xFFFBF9F6); // Tono pastel cálido/neutro para no cansar la vista
    const Color notPureWhite = Color(0xFFFDFDFD); // Blanco relajado para tarjetas y elevaciones
    const Color pastelPurple = Color(0xFFD1C4E9); // Morado pastel
    const Color pastelLightBlue = Color(0xFFB3E5FC); // Celeste pastel
    const Color pastelChocolate = Color(0xFFD7CCC8); // Chocolate pastel
    const Color textGrey = Color(0xFF424242); // Gris oscuro para lectura sin contraste extremo

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: pastelPurple,
      scaffoldBackgroundColor: pastelBackground, // Fondo tintado pastel para evitar la fatiga visual
      colorScheme: const ColorScheme.light(
        primary: pastelPurple,           // Botones principales, AppBar, selecciones activas
        secondary: pastelLightBlue,      // FAB, acentos interactivos visualmente agradables
        tertiary: pastelChocolate,       // Detalles adicionales como badges o acentos terciarios
        surface: notPureWhite,           // Superficies como Cards, Diálogos y Menús desplegables
        //background: pastelBackground,    // Fondos debajo de las superficies
        onPrimary: textGrey,             // Texto gris oscuro sobre los botones morado pastel para mejor contraste
        onSecondary: textGrey,           // Texto sobre celeste pastel
        onSurface: textGrey,             // Texto en tarjetas
        //onBackground: textGrey,          // Texto general de la app
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: pastelPurple,   // AppBar suave
        foregroundColor: textGrey,       // Íconos y títulos en gris oscuro para contraste suave
        elevation: 0,
      ),
      cardTheme: const CardThemeData(
        color: notPureWhite, // Las tarjetas resaltan ligeramente sobre el pastel de fondo
        elevation: 1, // Elevación suave para un diseño limpio
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: pastelPurple,
          foregroundColor: textGrey,
        ),
      ),
      dividerColor: Colors.grey.shade300,
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: textGrey), // Texto gris en lugar de negro para una lectura más cómoda
        bodySmall: TextStyle(color: Colors.grey),
      ),
    );
  }
}
