import 'package:ConejoLector/Domain/Entities/CarpetaBiblioteca.dart';

/// Gestiona las carpetas de la biblioteca elegidas por el usuario.
///
/// En Android se usa el selector de carpetas del sistema (Storage Access
/// Framework): no requiere el permiso "Acceso a todos los archivos", que
/// Google Play restringe.
abstract class CarpetasService {
  /// `false` en plataformas donde no se pueden elegir carpetas.
  bool get disponible;

  /// Carpetas concedidas actualmente.
  Future<List<CarpetaBiblioteca>> obtenerCarpetas();

  /// Abre el selector del sistema para que el usuario elija una carpeta.
  /// [sugerencia]: carpeta de la memoria interna donde abrir el selector
  /// (ej. "Documents", "Books", "Download").
  Future<ResultadoAgregarCarpeta> agregarCarpeta({String? sugerencia});

  /// Carpetas del sistema que el selector no deja elegir (Descargas,
  /// WhatsApp, Telegram...).
  Future<List<CarpetaSistema>> carpetasDelSistema();

  /// Agrega una [CarpetaSistema]. Si hace falta, pide antes "Acceso a todos
  /// los archivos" (abre los ajustes del sistema).
  Future<ResultadoAgregarCarpeta> agregarCarpetaDelSistema(
    CarpetaSistema carpeta,
  );

  /// Abre el selector de ARCHIVOS para agregar libros uno a uno (sirve para
  /// Descargas o WhatsApp sin permisos especiales). Los archivos sueltos
  /// aparecen como una carpeta más en [obtenerCarpetas].
  Future<ResultadoAgregarCarpeta> agregarArchivos();

  /// Deja de usar la carpeta y libera su permiso.
  Future<void> quitarCarpeta(String id);
}
