import 'package:flutter/material.dart';
import 'package:ConejoLector/Models/Metadata.dart';
import 'dart:typed_data';

class BookCard extends StatelessWidget {
  final Metadata libro;
  final VoidCallback? onTap;

  const BookCard({
    super.key,
    required this.libro,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            // Portada
            Container(
              width: 80,
              height: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey.shade300,
                image: libro.portada != null
                    ? DecorationImage(
                        image: MemoryImage(Uint8List.fromList(libro.portada!)), ////
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: libro.portada == null
                  ? const Icon(Icons.book, size: 40)
                  : null,
            ),

            const SizedBox(width: 12),

            // Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      libro.nombre ?? 'Sin título',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      libro.autor ?? 'Autor desconocido',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      libro.sinopsis ?? '',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}