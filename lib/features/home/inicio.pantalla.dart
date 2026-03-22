import 'dart:io';

import 'package:flutter/material.dart';
import '../../directory_navegate/permission.dart';
import 'widgets/home_drawer.dart';
import '../../directory_navegate/filterFile.dart';
// deberi añadir una verificacion en caso que sea web, tntonces que seleccione el archivo y de alli lo envia a la pantalla de descripcion

/// Pantalla principal de inicio con estado, permisos y listado de archivos.
class InicioPantalla extends StatefulWidget {
  const InicioPantalla({super.key});

  static const routeName = '/';

  @override
  State<InicioPantalla> createState() => _InicioPantallaState();
}

class _InicioPantallaState extends State<InicioPantalla> {
  bool _isLoading = true;
  bool _permissionGranted = false;
  String? _directoryPath;
  List<FileSystemEntity> _files = [];

  @override
  void initState() {
    super.initState();
    _initStorageFlow();
  }

  Future<void> _initStorageFlow() async {
    setState(() {
      _isLoading = true;
    });

    final granted = await PermissionHandler.requestStoragePermission();
    if (!mounted) return;

    if (!granted) {
      setState(() {
        _isLoading = false;
        _permissionGranted = false;
        _directoryPath = null;
        _files = [];
      });
      return;
    }

    final path = await DirectoryHelper.getDocumentsDirectoryPath();
    final files = await FileScanner.listFilesByExtensions(directoryPath: path, extensions: ['pdf', 'epub']);

    setState(() {
      _isLoading = false;
      _permissionGranted = true;
      _directoryPath = path;
      _files = files;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const HomeDrawer(activeRoute: InicioPantalla.routeName),
      appBar: AppBar(
        title: const Text('Inicio'),
        centerTitle: true,
        // color: Theme.of(context).primaryColor,
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context),
                    const SizedBox(height: 16),
                   
                    const SizedBox(height: 20),
                    if (!_permissionGranted) ...[
                      Row(
                        children: [
                          const Icon(Icons.lock_outline, color: Colors.redAccent),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'No se concedió permiso de almacenamiento. Para listar archivos, concede permiso y vuelve a intentar.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _initStorageFlow,
                        child: const Text('Reintentar permisos'),
                      ),
                    ] else ...[
                      Text('Directorio: ${_directoryPath ?? "Desconocido"}', style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      if (_files.isEmpty)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Icon(Icons.inbox, size: 42, color: Colors.grey),
                            SizedBox(height: 8),
                            Text('No hay archivos en el directorio de descargas.', style: TextStyle(fontSize: 16)),
                          ],
                        )
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Archivos en el directorio:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            ..._files.map((file) {
                              final name = file.uri.pathSegments.isNotEmpty ? file.uri.pathSegments.last : file.path;
                              return Card(
                                child: ListTile(
                                  leading: Icon(file is Directory ? Icons.folder : Icons.insert_drive_file),
                                  title: Text(name),
                                  subtitle: Text(file.path),
                                ),
                              );
                            }),
                          ],
                        )
                    ],
                    const SizedBox(height: 20),
                    const Text('Archivos en Descargas', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    if (_files.isEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Icon(Icons.inbox, size: 42, color: Colors.grey),
                          SizedBox(height: 8),
                          Text('No hay archivos en el directorio de descargas.', style: TextStyle(fontSize: 16)),
                        ],
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: _files.map((file) {
                          final name = file.uri.pathSegments.isNotEmpty ? file.uri.pathSegments.last : file.path;
                          return Card(
                            child: ListTile(
                              leading: Icon(file is Directory ? Icons.folder : Icons.insert_drive_file),
                              title: Text(name),
                              subtitle: Text(file.path),
                            ),
                          );
                        }).toList(),
                      ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Opacity(
              opacity: 1.0,
              child: Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: ClipRRect(
                  child: Image.asset(
                    'assets/logo/logo_biblioteca_defauld.PNG',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Text('Paperless', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 12),
        const Text('sin límites, sin miedo y con imaginación.', style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic)),
        const SizedBox(height: 14),
        const Divider(thickness: 1),
      ],
    );
  }
}
