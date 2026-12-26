import 'package:ConejoLector/Data/Models/Metadata.dart';
import 'package:ConejoLector/Domain/Entities/Book.dart';
import 'package:isar_community/isar.dart';

/// Conversión entre el modelo de Isar ([Metadata]) y la entidad de dominio
/// ([Book]). Es el ÚNICO lugar que conoce ambos formatos.
///
/// Los nombres de campo del modelo Isar no cambian, así que la base de
/// datos existente sigue siendo compatible.
extension MetadataAEntidad on Metadata {
  Book aEntidad() {
    return Book(
      id: id,
      ruta: ruta_archivo ?? '',
      nombre: nombre ?? 'Sin título',
      autor: autor ?? 'Autor desconocido',
      tipo: TipoArchivo.desde(tipo_archivo),
      sinopsis: sinopsis,
      totalPaginas: total_paginas ?? 0,
      ultimaPagina: ultima_pagina ?? 0,
      rutaPortada: ruta_portada,
      creado: creado,
      ultimaVisto: ultima_visto,
      modificadoArchivo: modificado_archivo,
      estado: _estadoDesdeInt(Status),
      coleccion: coleccion,
      favorito: favorito ?? false,
    );
  }
}

extension BookAModelo on Book {
  Metadata aModelo() {
    return Metadata()
      ..id = id ?? Isar.autoIncrement
      ..ruta_archivo = ruta
      ..nombre = nombre
      ..autor = autor
      ..tipo_archivo = tipo == TipoArchivo.desconocido ? null : tipo.name
      ..sinopsis = sinopsis
      ..total_paginas = totalPaginas
      ..ultima_pagina = ultimaPagina
      ..ruta_portada = rutaPortada
      // Los bytes en la BD están obsoletos: se vacían al guardar.
      ..portada = null
      ..creado = creado
      ..ultima_visto = ultimaVisto
      ..modificado_archivo = modificadoArchivo
      ..Status = estado.index
      ..coleccion = coleccion
      ..favorito = favorito;
  }
}

/// 0 = no leído, 1 = leyendo, 2 = completado (formato histórico en Isar).
EstadoLectura _estadoDesdeInt(int? valor) => switch (valor) {
  1 => EstadoLectura.leyendo,
  2 => EstadoLectura.completado,
  _ => EstadoLectura.noLeido,
};
