import 'package:isar/isar.dart';

part 'Metadata.g.dart';

@collection

class Metadata{

  late Id id;

  @Index(unique: true, replace: true)
  String? ruta_archivo;

  String? nombre;

  String? autor;

  String? tipo_archivo;

  String? sinopsis;

  int? total_paginas;

  int? ultima_pagina; //es decir ultima pagina que se vio del documento
  
  List<int>? portada;

  DateTime? creado;

  DateTime? ultima_visto; // fecha de ultima vez leido

  DateTime? modificado_archivo;

  int? Status; // 0 = no leido, 1 = leyendo, 2 = completo

  String? coleccion; // a que coleccion pertenece el libro, por ejemplo "libros", "revistas", etc., puede pertenecer a varias colecciones
}