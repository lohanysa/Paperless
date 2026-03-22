import 'package:flutter/material.dart';
import '../../settings/configuracion.pantalla.dart';
import '../inicio.pantalla.dart';

/// Drawer (menú lateral) con las opciones solicitadas.
class HomeDrawer extends StatelessWidget {
  final String activeRoute;
  const HomeDrawer({super.key, required this.activeRoute});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Theme.of(context).primaryColor, Theme.of(context).primaryColorDark],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Opacity(
                    opacity:1.0,
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Image.asset(
                          'assets/logo/logo_biblioteca_defauld.PNG',
                          fit: BoxFit.contain,
                          width: 40,
                          height: 40,
                        ),
                      ),
                    ),
                ),
                  const SizedBox(height: 8),
                  const Text('PAPERLESS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
                  const SizedBox(height: 4),
                  const Text('Tu biblioteca sin límites', style: TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _DrawerItem(
                    icon: Icons.book,
                    label: 'Continuar leyendo',
                    selected: activeRoute == InicioPantalla.routeName,
                    onTap: () {
                      if (activeRoute != InicioPantalla.routeName) {
                        Navigator.of(context).pushReplacementNamed(InicioPantalla.routeName);
                      } else {
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                  _DrawerItem(icon: Icons.check_circle, label: 'Finalizados', selected: false, onTap: () => Navigator.of(context).pop()),
                  _DrawerItem(icon: Icons.person, label: 'Autor', selected: false, onTap: () => Navigator.of(context).pop()),
                  _DrawerItem(icon: Icons.download, label: 'Descargar', selected: false, onTap: () => Navigator.of(context).pop()),
                  _DrawerItem(icon: Icons.collections_bookmark, label: 'Colecciones', selected: false, onTap: () => Navigator.of(context).pop()),
                  _DrawerItem(icon: Icons.delete, label: 'Papelera', selected: false, onTap: () => Navigator.of(context).pop()),
                  _DrawerItem(
                    icon: Icons.settings,
                    label: 'Configuraciones',
                    selected: activeRoute == ConfiguracionPantalla.routeName,
                    onTap: () {
                      if (activeRoute != ConfiguracionPantalla.routeName) {
                        Navigator.of(context).pushReplacementNamed(ConfiguracionPantalla.routeName);
                      } else {
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                  _DrawerItem(icon: Icons.account_circle, label: 'Usuario', selected: false, onTap: () => Navigator.of(context).pop()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DrawerItem({required this.icon, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: selected ? Theme.of(context).colorScheme.primary.withAlpha((0.12 * 255).round()) : null,
      child: ListTile(
        leading: Icon(icon, color: selected ? Theme.of(context).colorScheme.primary : Theme.of(context).primaryColor),
        title: Text(
          label,
          style: TextStyle(color: selected ? Theme.of(context).colorScheme.primary : null, fontWeight: selected ? FontWeight.bold : null),
        ),
        onTap: onTap,
      ),
    );
  }
}
