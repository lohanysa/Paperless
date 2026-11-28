import 'dart:typed_data';

/// Un fragmento del contenido de un capítulo, en orden de lectura.
sealed class BloqueCapitulo {
  const BloqueCapitulo();
}

/// Un párrafo de texto plano (o un encabezado si [esTitulo]).
class BloqueTexto extends BloqueCapitulo {
  final String texto;
  final bool esTitulo;

  const BloqueTexto(this.texto, {this.esTitulo = false});
}

/// Una imagen incrustada en el capítulo.
class BloqueImagen extends BloqueCapitulo {
  /// Bytes de la imagen (JPEG, PNG, GIF...). Vacío si se extrajo solo para
  /// contar capítulos.
  final Uint8List bytes;

  const BloqueImagen(this.bytes);
}

/// Un capítulo de un EPUB: un archivo del orden de lectura (spine) ya
/// convertido a bloques de texto e imágenes.
class Capitulo {
  final String titulo;
  final List<BloqueCapitulo> bloques;

  const Capitulo({required this.titulo, required this.bloques});

  /// Texto plano del capítulo (sin imágenes).
  String get contenido => [
    for (final b in bloques)
      if (b is BloqueTexto) b.texto,
  ].join('\n\n');
}
