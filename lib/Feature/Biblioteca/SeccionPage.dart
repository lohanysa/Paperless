import 'package:ConejoLector/Bloc/Books/Books_bloc.dart';
import 'package:ConejoLector/Bloc/Books/Books_state.dart';
import 'package:ConejoLector/Domain/Entities/Book.dart';
import 'package:ConejoLector/Domain/Entities/SeccionBiblioteca.dart';
import 'package:ConejoLector/Feature/Components/BookCard.dart';
import 'package:ConejoLector/Feature/Components/BookDetail.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

IconData iconoDeSeccion(SeccionBiblioteca seccion) => switch (seccion) {
  SeccionBiblioteca.continuarLeyendo => Icons.auto_stories_outlined,
  SeccionBiblioteca.finalizados => Icons.task_alt,
  SeccionBiblioteca.autores => Icons.person_outline,
  SeccionBiblioteca.colecciones => Icons.collections_bookmark_outlined,
  SeccionBiblioteca.favoritos => Icons.favorite_border,
  SeccionBiblioteca.formato => Icons.description_outlined,
};

/// Muestra una sección del menú: sus libros, o sus grupos si es agrupada.
///
/// Con [grupo] muestra solo los libros de ese grupo (p. ej. de un autor).
/// Siempre lee de [BooksBloc], así que se actualiza sola al leer un libro,
/// cambiar un favorito o durante un escaneo.
class SeccionPage extends StatelessWidget {
  final SeccionBiblioteca seccion;
  final String? grupo;

  const SeccionPage({super.key, required this.seccion, this.grupo});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(grupo ?? seccion.titulo)),
      body: BlocBuilder<BooksBloc, BooksState>(
        builder: (context, state) => switch (state) {
          BooksInitial() ||
          BooksLoading() => const Center(child: CircularProgressIndicator()),
          BooksLoaded(:final books) ||
          BooksScanning(:final books) => _contenido(context, books),
          BooksError(:final message) => _mensaje(context, message),
          BooksEmpty() ||
          BooksNoFilesFound() ||
          BooksSinCarpetas() => _contenido(context, const []),
        },
      ),
    );
  }

  Widget _contenido(BuildContext context, List<Book> todos) {
    if (!seccion.agrupada) return _libros(context, seccion.filtrar(todos));
    final grupos = seccion.agrupar(todos);
    return grupo == null
        ? _grupos(context, grupos)
        : _libros(context, grupos[grupo] ?? const []);
  }

  Widget _grupos(BuildContext context, Map<String, List<Book>> grupos) {
    if (grupos.isEmpty) return _mensaje(context, _textoVacio);
    final entradas = grupos.entries.toList();
    return ListView.builder(
      itemCount: entradas.length,
      itemBuilder: (context, i) {
        final MapEntry(key: nombre, value: libros) = entradas[i];
        return ListTile(
          leading: Icon(iconoDeSeccion(seccion)),
          title: Text(nombre, maxLines: 2, overflow: TextOverflow.ellipsis),
          subtitle: Text(
            libros.length == 1 ? '1 libro' : '${libros.length} libros',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => SeccionPage(seccion: seccion, grupo: nombre),
            ),
          ),
        );
      },
    );
  }

  Widget _libros(BuildContext context, List<Book> libros) {
    if (libros.isEmpty) return _mensaje(context, _textoVacio);
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: libros.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, i) => BookCard(
        libro: libros[i],
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => BookDetail(libro: libros[i])),
        ),
      ),
    );
  }

  String get _textoVacio => switch (seccion) {
    SeccionBiblioteca.continuarLeyendo =>
      'Aquí aparecerán los libros que hayas empezado.',
    SeccionBiblioteca.finalizados =>
      'Aquí aparecerán los libros que termines de leer.',
    SeccionBiblioteca.favoritos =>
      'Toca el corazón en los detalles de un libro para agregarlo aquí.',
    SeccionBiblioteca.autores ||
    SeccionBiblioteca.colecciones ||
    SeccionBiblioteca.formato => 'Aún no hay libros en tu biblioteca.',
  };

  Widget _mensaje(BuildContext context, String texto) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            iconoDeSeccion(seccion),
            size: 64,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(texto, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}
