// lib/core/metadata/epub_metadata_extractor.dart
//
// DEPENDENCIAS necesarias en pubspec.yaml:
//   epubx: ^latest  ← flutter pub add epubx
//   (alternativa: epub_decoder)

import 'dart:io';
import 'dart:typed_data';
import 'package:epubx/epubx.dart';


import '../../models/booksModels/books.dart';
import 'metadata_extractor.dart';
// lib/core/metadata/epub_metadata_extractor.dart
import 'package:image/image.dart' as img; // flutter pub add image

class EpubMetadataExtractor implements MetadataExtractor {
  @override
  bool supports(String extension) => extension.toLowerCase() == 'epub';

  @override
  Future<Book> extract(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw MetadataExtractionException('Archivo no encontrado', filePath);
    }

    try {
      final bytes = await file.readAsBytes();
      final epubBook = await EpubReader.readBook(bytes);

      final title = epubBook.Title ??
          filePath.split('/').last.replaceAll('.epub', '');
      final author = epubBook.Author ?? 'Desconocido';
      final coverBytes = _extractCover(epubBook);

      final chapterCount = epubBook.Chapters?.length ?? 1;
      final estimatedPages = chapterCount * 12;

      return Book(
        path: filePath,
        title: title,
        author: author,
        type: 'epub',
        totalPages: estimatedPages,
        publisher: epubBook.Schema?.Package?.Metadata?.Publishers?.firstOrNull,
        language: epubBook.Schema?.Package?.Metadata?.Languages?.firstOrNull,
        downloadedAt: await file.lastModified(),
        coverImage: coverBytes,
      );
    } catch (e) {
      throw MetadataExtractionException(e.toString(), filePath);
    }
  }

  Uint8List? _extractCover(EpubBook epubBook) {
    try {
      final cover = epubBook.CoverImage;
      if (cover != null) {
        // CoverImage es img.Image — debemos encodear a bytes JPEG/PNG
        // NO hacer "as List<int>" — ese era el cast incorrecto
        return Uint8List.fromList(img.encodeJpg(cover));
      }

      // Fallback: primer recurso de imagen del EPUB
      final images = epubBook.Content?.Images;
      if (images != null && images.isNotEmpty) {
        final firstImage = images.values.first;
        if (firstImage.Content != null) {
          return Uint8List.fromList(firstImage.Content!);
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}

/*class EpubMetadataExtractor implements MetadataExtractor {

  @override
  bool supports(String extension) => extension.toLowerCase() == 'epub';

  @override
  Future<Book> extract(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw MetadataExtractionException('Archivo no encontrado', filePath);
    }

    try {
      final bytes = await file.readAsBytes();
      final epubBook = await EpubReader.readBook(bytes);

      // Los EPUBs tienen metadatos OPF estándar — mucho más ricos que PDF
      final title  = epubBook.Title  ?? filePath.split('/').last.replaceAll('.epub', '');
      final author = epubBook.Author ?? 'Desconocido';

      // Extraer portada desde los recursos del EPUB
      final Uint8List? coverBytes = _extractCover(epubBook);

      // Calcular páginas aproximadas: conteo de capítulos × promedio de páginas
      // No hay un estándar para "páginas" en EPUB — esta es una heurística común.
      final chapterCount = epubBook.Chapters?.length ?? 1;
      final estimatedPages = chapterCount * 12; // Ajustar según necesidad

      return Book(
        path: filePath,
        title: title,
        author: author,
        type: 'epub',
        totalPages: estimatedPages,
        publisher: epubBook.Schema?.Package?.Metadata?.Publishers?.firstOrNull,
        language: epubBook.Schema?.Package?.Metadata?.Languages?.firstOrNull,
        downloadedAt: await file.lastModified(),
        coverImage: coverBytes,
      );
    } catch (e) {
      throw MetadataExtractionException(e.toString(), filePath);
    }
  }

  /// El EPUB almacena la imagen de portada como recurso interno.
  Uint8List? _extractCover(EpubBook epubBook) {
    try {
      // epubx expone CoverImage directamente si el EPUB lo declara en el OPF
      final cover = epubBook.CoverImage;
      if (cover != null) return Uint8List.fromList(cover as List<int>); //le agrega el as List<int> para convertirlo a Uint8List

      // Fallback: buscar el primer recurso de imagen en el libro
      final images = epubBook.Content?.Images;
      if (images != null && images.isNotEmpty) {
        final firstImage = images.values.first;
        if (firstImage.Content != null) {
          return Uint8List.fromList(firstImage.Content!);
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}*/