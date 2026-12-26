import 'dart:io';

import 'package:ConejoLector/Bloc/Books/Books_bloc.dart';
import 'package:ConejoLector/Bloc/Books/Books_event.dart';
import 'package:ConejoLector/Bloc/Lector/ProgresoLecturaCubit.dart';
import 'package:ConejoLector/Domain/Entities/Book.dart';
import 'package:ConejoLector/Domain/Repositories/BookRepository.dart';
import 'package:ConejoLector/Feature/Reader/EpubReader.dart';
import 'package:ConejoLector/Feature/Reader/PdfReader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class BookDetail extends StatefulWidget {
  final Book libro;

  const BookDetail({
    super.key,
    required this.libro,
  });

  @override
  State<BookDetail> createState() => _BookDetailState();
}

class _BookDetailState extends State<BookDetail> {
  /// Copia local del libro: se refresca al volver del lector para mostrar
  /// el progreso actualizado.
  late Book libro = widget.libro;

  Future<void> _abrirLector(BuildContext context) async {
    final Widget? lector = libro.id == null
        ? null
        : switch (libro.tipo) {
            TipoArchivo.pdf => PdfReader(libro: libro),
            TipoArchivo.epub => EpubReader(libro: libro),
            TipoArchivo.desconocido => null,
          };
    if (lector == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Este libro no se puede abrir.')),
      );
      return;
    }

    final repository = context.read<BookRepository>();
    final bloc = context.read<BooksBloc>();
    await Navigator.push(
      context,
      MaterialPageRoute(
        // El cubit vive lo que dura la pantalla del lector.
        builder: (_) => BlocProvider(
          create: (_) =>
              ProgresoLecturaCubit(repository: repository, libro: libro),
          child: lector,
        ),
      ),
    );

    // Los lectores esperan a que el progreso quede escrito antes de cerrarse,
    // así que aquí ya se lee el valor actualizado.
    final actualizado = await repository.obtenerPorId(libro.id!);
    if (mounted && actualizado != null) {
      setState(() => libro = actualizado);
    }
    // Refrescar también los BookCards de la lista.
    bloc.add(const CheckInitialStatus());
  }

  Future<void> _alternarFavorito() async {
    final id = libro.id;
    if (id == null) return;
    final favorito = !libro.favorito;
    final bloc = context.read<BooksBloc>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<BookRepository>().cambiarFavorito(
        id,
        favorito: favorito,
      );
    } catch (e) {
      debugPrint('BookDetail.alternarFavorito: $e');
      messenger.showSnackBar(
        const SnackBar(content: Text('No se pudo guardar el favorito.')),
      );
      return;
    }
    if (mounted) setState(() => libro = libro.copyWith(favorito: favorito));
    bloc.add(const CheckInitialStatus());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalles del libro'),
        actions: [
          if (libro.id != null)
            IconButton(
              tooltip: libro.favorito
                  ? 'Quitar de favoritos'
                  : 'Agregar a favoritos',
              icon: Icon(
                libro.favorito ? Icons.favorite : Icons.favorite_border,
                color: libro.favorito ? theme.colorScheme.error : null,
              ),
              onPressed: _alternarFavorito,
            ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              // PORTADA
              _buildCover(),

              const SizedBox(height: 20),

              // TÍTULO
              Text(
                libro.nombre,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              // AUTOR
              Text(
                libro.autor,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 12),

              // ETIQUETAS: tipo de archivo y estado de lectura
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (libro.tipo != TipoArchivo.desconocido)
                    _Chip(
                      label: libro.tipo.name.toUpperCase(),
                      color: theme.colorScheme.secondaryContainer,
                      textColor: theme.colorScheme.onSecondaryContainer,
                    ),
                  const SizedBox(width: 8),
                  _Chip(
                    label: _statusLabel(libro.estado),
                    color: _statusColor(libro.estado, theme),
                    textColor: _statusTextColor(libro.estado, theme),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // PROGRESO DE LECTURA
              if (libro.totalPaginas > 0) ...[
                _buildProgreso(theme),
                const SizedBox(height: 20),
              ],

              // DESCRIPCIÓN
              _InfoSection(
                icon: Icons.description_outlined,
                title: 'Descripción',
                child: Text(
                  libro.sinopsis ?? 'No hay descripción disponible.',
                  style: theme.textTheme.bodyMedium,
                ),
              ),

              const SizedBox(height: 20),

              // DETALLES
              if (libro.totalPaginas > 0)
                _InfoItem(
                  icon: Icons.menu_book_outlined,
                  title: 'Total de páginas',
                  value: '${libro.totalPaginas}',
                ),

              if (libro.coleccion != null)
                _InfoItem(
                  icon: Icons.collections_bookmark_outlined,
                  title: 'Colección',
                  value: libro.coleccion!,
                ),

              _InfoItem(
                icon: Icons.calendar_today_outlined,
                title: 'Fecha de creación',
                value: _formatDate(libro.creado),
              ),

              _InfoItem(
                icon: Icons.history,
                title: 'Última vez leído',
                value: _formatDate(libro.ultimaVisto),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),

      // BOTÓN LEER
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          child: SizedBox(
            height: 55,
            child: ElevatedButton(
              onPressed: () => _abrirLector(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primaryContainer,
                foregroundColor: theme.colorScheme.onPrimaryContainer,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.menu_book_rounded),
                  const SizedBox(width: 10),
                  Text(
                    libro.ultimaPagina > 0 ? 'Continuar leyendo' : 'Leer',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ─── Barra de progreso ────────────────────────────────────────────────────────

  Widget _buildProgreso(ThemeData theme) {
    final ultima = libro.ultimaPagina;
    final total = libro.totalPaginas;
    final porcentaje = libro.progreso;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Progreso de lectura',
                style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant)),
            Text('${(porcentaje * 100).toStringAsFixed(0)}%',
                style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: porcentaje,
            minHeight: 8,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            valueColor:
                AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$ultima / $total páginas',
          style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }

  // ─── Portada ──────────────────────────────────────────────────────────────────

  Widget _buildCover() {
    if (libro.tienePortada) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          File(libro.rutaPortada!),
          width: 190,
          height: 280,
          fit: BoxFit.cover,
          cacheWidth: 380,
          errorBuilder: (_, _, _) => const Icon(Icons.menu_book, size: 70),
        ),
      );
    }

    return Container(
      width: 190,
      height: 280,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      child: const Icon(
        Icons.menu_book,
        size: 70,
      ),
    );
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────────

  String _formatDate(DateTime? date) {
    if (date == null) return 'No disponible';
    return DateFormat('dd/MM/yyyy').format(date);
  }

  String _statusLabel(EstadoLectura estado) {
    return switch (estado) {
      EstadoLectura.leyendo => 'Leyendo',
      EstadoLectura.completado => 'Completado',
      EstadoLectura.noLeido => 'Sin leer',
    };
  }

  Color _statusColor(EstadoLectura estado, ThemeData theme) {
    return switch (estado) {
      EstadoLectura.leyendo => theme.colorScheme.primary,
      EstadoLectura.completado => theme.colorScheme.primaryContainer,
      EstadoLectura.noLeido => theme.colorScheme.secondaryContainer,
    };
  }

  Color _statusTextColor(EstadoLectura estado, ThemeData theme) {
    return switch (estado) {
      EstadoLectura.leyendo => theme.colorScheme.onPrimary,
      EstadoLectura.completado => theme.colorScheme.onPrimaryContainer,
      EstadoLectura.noLeido => theme.colorScheme.onSecondaryContainer,
    };
  }
}

// ─── Widgets auxiliares ───────────────────────────────────────────────────────

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;

  const _Chip({
    required this.label,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;

  const _InfoSection({
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Encabezado con ícono y título
        Row(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Contenido (en tu caso, la sinopsis)
        child,
      ],
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoItem({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
          const Spacer(), // Empuja el valor hacia la derecha
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}