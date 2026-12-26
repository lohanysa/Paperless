import 'package:isar_community/isar.dart';

part 'Metadata.g.dart';

@collection
class Metadata {
  late Id id;

  @Index(unique: true, replace: true)
  String? ruta_archivo;

  String? nombre;

  String? autor;

  String? tipo_archivo;

  String? sinopsis;

  int? total_paginas;

  int? ultima_pagina; //es decir ultima pagina que se vio del documento

  /// OBSOLETO: antes la miniatura se guardaba aquí como bytes. Se conserva
  /// solo para migrar registros antiguos a [ruta_portada]; no escribir.
  List<int>? portada;

  /// Ruta del archivo JPEG de la miniatura en el almacenamiento de la app.
  String? ruta_portada;

  DateTime? creado;

  DateTime? ultima_visto; // fecha de ultima vez leido

  DateTime? modificado_archivo;

  int? Status; // 0 = no leido, 1 = leyendo, 2 = completo

  bool? favorito; // null (registros antiguos) = no es favorito

  String?
  coleccion; // a que coleccion pertenece el libro, por ejemplo "libros", "revistas", etc., puede pertenecer a varias colecciones
}
