import 'dart:io';

import 'package:ConejoLector/Data/Services/SafCanal.dart';
import 'package:ConejoLector/Domain/Entities/CarpetaBiblioteca.dart';
import 'package:ConejoLector/Domain/Services/CarpetasService.dart';
import 'package:flutter/services.dart';

/// [CarpetasService] sobre el Storage Access Framework de Android.
///
/// Los permisos de cada carpeta SAF los guarda el propio sistema
/// (`takePersistableUriPermission`). Las carpetas del sistema (Descargas,
/// WhatsApp...) se guardan como rutas en el lado nativo y requieren
/// "Acceso a todos los archivos".
class CarpetasServiceImpl implements CarpetasService {
  final SafCanal canal;

  const CarpetasServiceImpl([this.canal = const SafCanal()]);

  @override
  bool get disponible => Platform.isAndroid;

  @override
  Future<List<CarpetaBiblioteca>> obtenerCarpetas() async {
    if (!disponible) return const [];
    final sueltos = await canal.cantidadSueltos();
    return [
      for (final c in await canal.carpetas()) _aEntidad(c),
      if (sueltos > 0) _carpetaSueltos(sueltos),
    ];
  }

  @override
  Future<ResultadoAgregarCarpeta> agregarArchivos() async {
    if (!disponible) return const CarpetaCancelada();
    final agregados = await canal.elegirArchivos();
    if (agregados == 0) return const CarpetaCancelada();
    return CarpetaAgregada(_carpetaSueltos(await canal.cantidadSueltos()));
  }

  static CarpetaBiblioteca _carpetaSueltos(int cantidad) => CarpetaBiblioteca(
    id: SafCanal.raizSueltos,
    nombre: 'Libros agregados uno a uno',
    descripcion: cantidad == 1 ? '1 archivo' : '$cantidad archivos',
  );

  @override
  Future<ResultadoAgregarCarpeta> agregarCarpeta({String? sugerencia}) async {
    if (!disponible) return const CarpetaCancelada();

    final nueva = await canal.elegirCarpeta(sugerencia: sugerencia);
    if (nueva == null) return const CarpetaCancelada();
    return _registrar(nueva);
  }

  @override
  Future<List<CarpetaSistema>> carpetasDelSistema() async {
    if (!disponible) return const [];
    return [
      for (final (nombre, ruta) in await canal.carpetasDelSistema())
        CarpetaSistema(nombre: nombre, ruta: ruta),
    ];
  }

  @override
  Future<ResultadoAgregarCarpeta> agregarCarpetaDelSistema(
    CarpetaSistema carpeta,
  ) async {
    if (!disponible) return const CarpetaCancelada();
    if (!await canal.pedirAccesoTotal()) return const CarpetaSinAcceso();

    // Con el acceso recién concedido ya se puede saber qué ruta existe
    // (p. ej. WhatsApp nuevo en Android/media o el antiguo en la raíz).
    final actualizada = (await carpetasDelSistema())
        .where((c) => c.nombre == carpeta.nombre)
        .firstOrNull;
    if (actualizada == null) return const CarpetaInexistente();

    final CarpetaSaf nueva;
    try {
      nueva = await canal.agregarCarpetaLocal(actualizada.ruta);
    } on PlatformException catch (e) {
      if (e.code == 'NO_EXISTE') return const CarpetaInexistente();
      rethrow;
    }
    return _registrar(nueva);
  }

  /// Evita carpetas duplicadas o solapadas tras agregar [nueva].
  Future<ResultadoAgregarCarpeta> _registrar(CarpetaSaf nueva) async {
    final actuales = await canal.carpetas();
    final otras = actuales.where((c) => c.id != nueva.id).toList();

    // ¿Ya está cubierta por otra carpeta? Entonces no duplicar el permiso
    // (los mismos libros aparecerían dos veces con distinto id).
    for (final c in otras) {
      if (nueva.estaDentroDe(c)) {
        await canal.quitarCarpeta(nueva.id);
        return CarpetaYaIncluida(_aEntidad(c));
      }
    }

    // Las carpetas que quedan DENTRO de la nueva sobran: la nueva las cubre.
    final reemplazadas = otras.where((c) => c.estaDentroDe(nueva)).toList();
    for (final c in reemplazadas) {
      await canal.quitarCarpeta(c.id);
    }

    return CarpetaAgregada(
      _aEntidad(nueva),
      reemplazadas: [for (final c in reemplazadas) _aEntidad(c)],
    );
  }

  @override
  Future<void> quitarCarpeta(String id) => id == SafCanal.raizSueltos
      ? canal.quitarSueltos()
      : canal.quitarCarpeta(id);

  static CarpetaBiblioteca _aEntidad(CarpetaSaf c) =>
      CarpetaBiblioteca(id: c.id, nombre: c.nombre, descripcion: c.descripcion);
}
