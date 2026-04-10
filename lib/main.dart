import 'package:flutter/material.dart';
import 'core/theme/app_theme_option.dart';
import 'features/home/inicio.pantalla.dart';
import 'features/settings/configuracion.pantalla.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloc/books/book_bloc.dart';
import 'Data/dataBooks/book_repository.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  AppThemeOption _theme = AppThemeOption.light;

  ThemeData get currentTheme {
    switch (_theme) {
      case AppThemeOption.dark:
        return ThemeData.dark().copyWith(
          //useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.dark),
        );
      case AppThemeOption.blue:
        return ThemeData(
          brightness: Brightness.light,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        );
      case AppThemeOption.light:
        return ThemeData(
          brightness: Brightness.light,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        );
    }
  }

  void _setTheme(AppThemeOption selected) {
    setState(() {
      _theme = selected;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BooksBloc(repository: BookRepository()),
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PAPERLESS',
      theme: currentTheme,
      initialRoute: InicioPantalla.routeName,
      routes: {
        InicioPantalla.routeName: (context) => const InicioPantalla(),
        ConfiguracionPantalla.routeName: (context) => ConfiguracionPantalla(
              selectedTheme: _theme,
              onThemeChange: _setTheme,
            ),
      },
    )
    );
  }
}
