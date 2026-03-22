import 'dart:typed_data';

class book {
  final String path;
  final String title;
  final String author;
  final String description;
  final Uint8List? coverImage; // Los bytes de la imagen para Image.memory()
  final String type; // 'pdf' o 'epub'

  book({
    required this.path,
    required this.title,
    required this.author,
    this.description = '',
    this.coverImage,
    required this.type,
  });
}