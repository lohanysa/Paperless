import 'package:ConejoLector/Feature/Carpetas/AbrirCarpetas.dart';
import 'package:flutter/material.dart';

/// Ajustes de la app.
class AjustesPage extends StatelessWidget {
  const AjustesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.folder_outlined),
            title: const Text('Carpetas de la biblioteca'),
            subtitle: const Text('Elige dónde se buscan tus libros'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => abrirCarpetas(context),
          ),
        ],
      ),
    );
  }
}
