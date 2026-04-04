// lib/features/home/inicio.pantalla.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/books/book_bloc.dart';
import '../../bloc/books/books_event.dart';
import '../../bloc/books/books_state.dart';
import '../../models/booksModels/books.dart';
import '../../directory_navegate/permission.dart';
import '../../directory_navegate/filter_file.dart';
import 'widgets/home_drawer.dart';
import 'widgets/book_card.dart';

class InicioPantalla extends StatefulWidget {
  const InicioPantalla({super.key});
  static const routeName = '/';

  @override
  State<InicioPantalla> createState() => _InicioPantallaState();
}

class _InicioPantallaState extends State<InicioPantalla> {

  @override
  void initState() {
    super.initState();
    // Inicia el flujo de permisos y carga al abrir la pantalla
    _initStorageFlow();
  }

  Future<void> _initStorageFlow() async {
    final granted = await PermissionHandler.requestStoragePermission();
    if (!mounted || !granted) return;
    final path  = await DirectoryHelper.getDocumentsDirectoryPath();
    final files = await FileScanner.listFilesByExtensions(
      directoryPath: path,
      extensions: ['pdf', 'epub'],
    );

    if (!mounted) return;

    // Despacha las rutas al BLoC.
    // El BLoC extrae metadatos de los que no están en cache
    // y emite BooksLoaded cuando termina.
    print('iniciando el bloc desde main');
    context.read<BooksBloc>().add(
      LoadAllBooks(files.map((f) => f.path).toList()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const HomeDrawer(activeRoute: InicioPantalla.routeName),
      appBar: AppBar(
        title: const Text('Inicio'),
        centerTitle: true,
      ),
      body: SafeArea(
        // BlocBuilder escucha el estado y reconstruye solo este subtree.
        // No toca el AppBar ni el Drawer — eficiente.
        child: BlocBuilder<BooksBloc, BooksState>(
          builder: (context, state) {
            print('estamos en las condicionales del estado del bloc');
            if (state is BooksLoading || state is BooksInitial) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is BookLoadError) {
              return _buildErrorView(state.message);
            }

            if (state is BooksLoaded) {
              return _buildContent(state);
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // Vista principal cuando los metadatos están listos
  // ─────────────────────────────────────────────
  Widget _buildContent(BooksLoaded state) {
    final allBooks = state.books.values.toList();

    // Libros leídos recientemente: tienen lastReadAt, ordenados por fecha
    final recent = state.recentlyRead;

    // Libros nunca abiertos: los demás
    final newBooks = allBooks
        .where((b) => b.lastReadAt == null)
        .toList();

    return RefreshIndicator(
      // Jalar hacia abajo re-escanea el directorio
      onRefresh: _initStorageFlow,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 20),

            if (allBooks.isEmpty)
              _buildEmptyView()
            else ...[
              if (recent.isNotEmpty) ...[
                _buildSectionTitle('Continuar leyendo'),
                const SizedBox(height: 10),
                _buildBookList(recent.cast<Book>()),
                const SizedBox(height: 24),
              ],
              if (newBooks.isNotEmpty) ...[
                _buildSectionTitle('En tu biblioteca'),
                const SizedBox(height: 10),
                _buildBookList(newBooks.cast<Book>()),
              ],
            ],
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // Lista de tarjetas de libros
  // ─────────────────────────────────────────────
  Widget _buildBookList(List<Book> books) {
    return Column(
      children: books.map((book) => bookcard(book: book)).toList(),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
              child: ClipRRect(
                child: Image.asset(
                  'assets/logo/logo_biblioteca_defauld.PNG',
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Text('Paperless',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 12),
        const Text('sin límites, sin miedo y con imaginación.',
            style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic)),
        const SizedBox(height: 14),
        const Divider(thickness: 1),
      ],
    );
  }

  Widget _buildEmptyView() {
    return const Padding(
      padding: EdgeInsets.only(top: 40),
      child: Column(
        children: [
          Icon(Icons.inbox, size: 52, color: Colors.grey),
          SizedBox(height: 12),
          Text('No hay archivos PDF o EPUB en Descargas.',
              style: TextStyle(fontSize: 16, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildErrorView(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _initStorageFlow,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

 /* @override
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
*/