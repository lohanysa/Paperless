import 'package:ConejoLector/Domain/Entities/PreferenciasLector.dart';

/// Guarda la apariencia elegida para el lector.
abstract class PreferenciasLectorRepository {
  /// Lo guardado, o los valores por defecto si no hay nada (o no es válido).
  Future<PreferenciasLector> cargar();

  Future<void> guardar(PreferenciasLector preferencias);
}
