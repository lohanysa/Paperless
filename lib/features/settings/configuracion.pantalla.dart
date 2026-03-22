import 'package:flutter/material.dart';
import '../../core/theme/app_theme_option.dart';
import '../home/widgets/home_drawer.dart';

/// Pantalla de configuración que permite cambiar tema y seleccionar carpeta.
class ConfiguracionPantalla extends StatefulWidget {
  static const routeName = '/settings';

  final AppThemeOption selectedTheme;
  final ValueChanged<AppThemeOption> onThemeChange;

  const ConfiguracionPantalla({
    super.key,
    required this.selectedTheme,
    required this.onThemeChange,
  });

  @override
  State<ConfiguracionPantalla> createState() => _ConfiguracionPantallaState();
}

class _ConfiguracionPantallaState extends State<ConfiguracionPantalla> {
  String selectedFolder = 'No seleccionada';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: HomeDrawer(activeRoute: ConfiguracionPantalla.routeName),
      appBar: AppBar(
        title: const Text('Configuración'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Temas', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.palette, size: 20),
                  const SizedBox(width: 8),
                  const Text('Seleccionar tema:'),
                ],
              ),
              const SizedBox(height: 8),
              DropdownButton<AppThemeOption>(
                value: widget.selectedTheme,
                onChanged: (value) {
                  if (value != null) {
                    widget.onThemeChange(value);
                    setState(() {});
                  }
                },
                items: const [
                  DropdownMenuItem(value: AppThemeOption.light, child: Text('Tema claro')),
                  DropdownMenuItem(value: AppThemeOption.dark, child: Text('Tema oscuro')),
                  DropdownMenuItem(value: AppThemeOption.blue, child: Text('Tema azul')),
                ],
              ),
              const SizedBox(height: 20),
              const Text('Carpeta de Lectura', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Ruta actual: $selectedFolder', style: const TextStyle(fontSize: 14)),
              const SizedBox(height: 10),
              const SizedBox(height: 16),
              const Text(
                'Nota: en una arquitectura BLoC, esta pantalla dispararía un evento ThemeChanged y FolderPathUpdated para actualizar el estado global.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
