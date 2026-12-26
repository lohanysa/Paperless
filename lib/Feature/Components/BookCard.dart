import 'dart:io';

import 'package:flutter/material.dart';
import 'package:ConejoLector/Domain/Entities/Book.dart';

class BookCard extends StatelessWidget {
  final Book libro;
  final VoidCallback? onTap;
  

  const BookCard({
    super.key,
    required this.libro,
    this.onTap, 
  });

  @override
  Widget build(BuildContext context) {
    final double progreso = libro.progreso;

    return SizedBox(
      height: 120,
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 3,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
        child: InkWell(
          onTap: onTap,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Portada
              Container(
                width: 80,
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: libro.tienePortada
                    ? Image.file(
                        File(libro.rutaPortada!),
                        // Decodificar al tamaño mostrado (x2 retina) ahorra RAM.
                        cacheWidth: 160,
                        fit: BoxFit.cover,
                        width: 80,
                        height: 120,
                        gaplessPlayback: true,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.book, size: 40),
                      )
                    : const Icon(Icons.book, size: 40),
              ),

              const SizedBox(width: 12),

              // Info
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 8, right: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        libro.nombre,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        libro.autor,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),

                      const Spacer(),

                      // Barra de avance de lectura
                      Row(
                        children: [
                          Expanded(
                            child: LinearProgressIndicator(
                              value: progreso,
                              minHeight: 6,
                              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                              color: Theme.of(context).colorScheme.primary,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '${(progreso * 100).toInt()}%',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}