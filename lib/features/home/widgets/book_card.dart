// lib/features/home/widgets/book_card.dart
import 'package:flutter/material.dart';
import '../../../models/booksModels/books.dart';

class book_card extends StatelessWidget {
  final Book book;
  const book_card({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        // ── Portada (Uint8List desde el modelo) ──
        leading: _buildCover(),
        // ── Título desde metadatos ──
        title: Text(
          book.title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        // ── Autor + progreso ──
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text(
              book.author,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 4),
            // Barra de progreso de lectura
            if (book.totalPages > 0) _buildProgressBar(),
            const SizedBox(height: 2),
            // Última lectura o "Nuevo"
            Text(
              _lastReadLabel(),
              style: TextStyle(
                fontSize: 11,
                color: book.lastReadAt != null
                    ? Colors.grey
                    : Theme.of(context).colorScheme.primary,
                fontWeight: book.lastReadAt == null
                    ? FontWeight.w600
                    : FontWeight.normal,
              ),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Ícono según formato
            Icon(
              book.type == 'pdf' ? Icons.picture_as_pdf : Icons.menu_book,
              size: 18,
              color: book.type == 'pdf' ? Colors.redAccent : Colors.blueAccent,
            ),
            const SizedBox(height: 4),
            Text(
              book.type.toUpperCase(),
              style: const TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ],
        ),
        onTap: () {
          // Navegar a descripción pasando el book
          // Navigator.pushNamed(context, DescripcionPantalla.routeName, arguments: book);
        },
      ),
    );
  }

  Widget _buildCover() {
    if (book.coverImage != null) {
      // Portada real extraída del archivo
      return ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.memory(
          book.coverImage!,
          width: 48,
          height: 64,
          fit: BoxFit.cover,
        ),
      );
    }
    // Fallback si no tiene portada
    return Container(
      width: 48,
      height: 64,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Icon(
        book.type == 'pdf' ? Icons.picture_as_pdf : Icons.menu_book,
        color: Colors.grey.shade400,
      ),
    );
  }

  Widget _buildProgressBar() {
    final progress = book.lastPageRead / book.totalPages;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            minHeight: 4,
            backgroundColor: Colors.grey.shade200,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'pág. ${book.lastPageRead} de ${book.totalPages}',
          style: const TextStyle(fontSize: 10, color: Colors.grey),
        ),
      ],
    );
  }

  String _lastReadLabel() {
    if (book.lastReadAt == null) return 'Nuevo';
    final diff = DateTime.now().difference(book.lastReadAt!);
    if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes} min';
    if (diff.inHours < 24)   return 'Hace ${diff.inHours} h';
    if (diff.inDays == 1)    return 'Ayer';
    if (diff.inDays < 7)     return 'Hace ${diff.inDays} días';
    return 'Hace ${(diff.inDays / 7).floor()} semanas';
  }
}
