import 'package:ConejoLector/Bloc/Books/Books_bloc.dart';
import 'package:ConejoLector/Bloc/Books/Books_event.dart';
import 'package:ConejoLector/Bloc/Books/Books_state.dart';
import 'package:ConejoLector/Feature/Components/BookCard.dart';
import 'package:ConejoLector/Feature/Components/BookDetail.dart';
import 'package:ConejoLector/Bloc/Carpetas/CarpetasCubit.dart';
import 'package:ConejoLector/Domain/Entities/Book.dart';
import 'package:ConejoLector/Domain/Repositories/BookRepository.dart';
import 'package:ConejoLector/Domain/Services/CarpetasService.dart';
import 'package:ConejoLector/Feature/Carpetas/CarpetasPage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Conejo Lector',
          style: TextStyle(
            color: Color.fromARGB(255, 167, 202, 173),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Theme.of(context).primaryColor,
        actions: [
          IconButton(
            tooltip: 'Carpetas de la biblioteca',
            color: const Color.fromARGB(255, 167, 202, 173),
            icon: const Icon(Icons.folder_outlined),
            onPressed: () => _abrirCarpetas(context),
          ),
        ],
      ),
      // Avisos puntuales (p. ej. falló un re-escaneo) sin perder la lista.
      body: BlocConsumer<BooksBloc, BooksState>(
        listenWhen: (_, actual) => actual is BooksLoaded && actual.aviso != null,
        listener: (context, state) {
          final aviso = (state as BooksLoaded).aviso!;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(aviso)));
        },
        builder: (context, state) {
          // Switch exhaustivo: el compilador avisa si se agrega un estado
          // nuevo y aquí no se maneja.
          return switch (state) {
            BooksEmpty() || BooksSinCarpetas() =>
              _buildElegirCarpetas(context),
            BooksNoFilesFound() => _buildNoFilesFoundState(context),
            BooksLoaded(:final books) => _buildLista(context, books),
            BooksScanning() => _buildLista(
                context,
                state.books,
                escaneo: state,
              ),
            BooksLoading() || BooksInitial() =>
              const Center(child: CircularProgressIndicator()),
            BooksError(:final message) => _buildErrorState(context, message),
          };
        },
      ),
    );
  }

  /// Lista de libros con Pull-to-refresh. Durante un escaneo muestra una
  /// barra de progreso y los cards aparecen progresivamente.
  Widget _buildLista(
    BuildContext context,
    List<Book> books, {
    BooksScanning? escaneo,
  }) {
    return Column(
      children: [
        if (escaneo != null) ...[
          LinearProgressIndicator(value: escaneo.progreso),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(
              escaneo.buscando
                  ? 'Buscando libros… ${escaneo.procesados} procesados de ${escaneo.totalPendientes} encontrados'
                  : 'Procesando ${escaneo.procesados} de ${escaneo.totalPendientes}…',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async => context.read<BooksBloc>().add(const ScanBooks()),
            child: books.isEmpty
                ? ListView( // Permite el gesto pull-to-refresh aun sin items.
                    children: const [
                      SizedBox(height: 120),
                      Center(child: Text('Buscando libros compatibles…')),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: books.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final libro = books[index];
                      return BookCard(
                        libro: libro,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BookDetail(libro: libro),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildNoFilesFoundState(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => context.read<BooksBloc>().add(const ScanBooks()),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.2),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 64,
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No se han encontrado archivos',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No encontramos libros PDF o EPUB en tus carpetas.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () =>
                        context.read<BooksBloc>().add(const ScanBooks()),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Volver a escanear'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: const Color.fromARGB(255, 167, 202, 173),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () => _abrirCarpetas(context),
                    icon: const Icon(Icons.folder_outlined),
                    label: const Text('Elegir otras carpetas'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => context.read<BooksBloc>().add(const ScanBooks()),
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  /// Abre la pantalla de carpetas. Al volver, re-escanea si cambiaron (o si
  /// [escanearSiHayCarpetas] y ya hay alguna, p. ej. desde el estado vacío).
  Future<void> _abrirCarpetas(
    BuildContext context, {
    bool escanearSiHayCarpetas = false,
  }) async {
    final bloc = context.read<BooksBloc>();
    final cubit = CarpetasCubit(
      carpetas: context.read<CarpetasService>(),
      repository: context.read<BookRepository>(),
    )..cargar();

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: const CarpetasPage(),
        ),
      ),
    );

    final estado = cubit.state;
    await cubit.close();
    if (estado.cambiaron ||
        (escanearSiHayCarpetas && estado.carpetas.isNotEmpty)) {
      bloc.add(const ScanBooks());
    }
  }

  /// Sin libros o sin carpetas: invitar a elegir dónde están los libros.
  Widget _buildElegirCarpetas(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.folder_special_outlined,
                size: 72, color: theme.primaryColor),
            const SizedBox(height: 16),
            Text(
              '¿Dónde están tus libros?',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Elige las carpetas donde guardas tus PDF y EPUB '
              '(por ejemplo Documentos, Libros o una carpeta dentro de '
              'Descargas). Solo se leerán esas carpetas.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: Colors.grey.shade700),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () =>
                  _abrirCarpetas(context, escanearSiHayCarpetas: true),
              icon: const Icon(Icons.create_new_folder_outlined),
              label: const Text('Elegir carpetas'),
            ),
          ],
        ),
      ),
    );
  }
}
