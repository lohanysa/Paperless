import 'package:ConejoLector/Domain/Entities/SeccionBiblioteca.dart';
import 'package:ConejoLector/Feature/Ajustes/AjustesPage.dart';
import 'package:ConejoLector/Feature/Biblioteca/SeccionPage.dart';
import 'package:ConejoLector/Feature/Tema/TemaApp.dart';
import 'package:flutter/material.dart';

/// Menú lateral: secciones de la biblioteca y, tras la línea, los ajustes.
class MenuLateral extends StatelessWidget {
  const MenuLateral({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Paleta.fondo),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Text(
                'Conejo Lector',
                style: TextStyle(
                  color: Paleta.acentoClaro,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          for (final seccion in SeccionBiblioteca.values)
            ListTile(
              leading: Icon(iconoDeSeccion(seccion)),
              title: Text(seccion.titulo),
              onTap: () => _abrir(context, SeccionPage(seccion: seccion)),
            ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Ajustes'),
            onTap: () => _abrir(context, const AjustesPage()),
          ),
        ],
      ),
    );
  }

  /// Cierra el menú y abre [pagina] encima de la pantalla principal.
  void _abrir(BuildContext context, Widget pagina) {
    Navigator.of(context)
      ..pop()
      ..push(MaterialPageRoute<void>(builder: (_) => pagina));
  }
}
