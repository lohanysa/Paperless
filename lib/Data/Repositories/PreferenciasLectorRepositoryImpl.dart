import 'package:ConejoLector/Domain/Entities/PreferenciasLector.dart';
import 'package:ConejoLector/Domain/Repositories/PreferenciasLectorRepository.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferenciasLectorRepositoryImpl implements PreferenciasLectorRepository {
  static const _tamano = 'lector.tamano';
  static const _fuente = 'lector.fuente';
  static const _tema = 'lector.tema';
  static const _modo = 'lector.modo';

  const PreferenciasLectorRepositoryImpl();

  @override
  Future<PreferenciasLector> cargar() async {
    const base = PreferenciasLector();
    try {
      final p = await SharedPreferences.getInstance();
      return PreferenciasLector(
        tamano: (p.getDouble(_tamano) ?? base.tamano).clamp(
          PreferenciasLector.tamanoMinimo,
          PreferenciasLector.tamanoMaximo,
        ),
        fuente:
            FuenteLectura.values.asNameMap()[p.getString(_fuente)] ??
            base.fuente,
        tema: TemaLectura.values.asNameMap()[p.getString(_tema)] ?? base.tema,
        modo: ModoLectura.values.asNameMap()[p.getString(_modo)] ?? base.modo,
      );
    } catch (e) {
      // La apariencia es un detalle: no debe impedir abrir la app.
      debugPrint('Error leyendo preferencias del lector: $e');
      return base;
    }
  }

  @override
  Future<void> guardar(PreferenciasLector preferencias) async {
    final p = await SharedPreferences.getInstance();
    await p.setDouble(_tamano, preferencias.tamano);
    await p.setString(_fuente, preferencias.fuente.name);
    await p.setString(_tema, preferencias.tema.name);
    await p.setString(_modo, preferencias.modo.name);
  }
}
