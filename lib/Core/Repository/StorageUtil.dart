import 'dart:io';
import 'package:path_provider/path_provider.dart';

/// Descubre dinamicamente todas las raíces de almacenamiento disponibles.
class StorageUtil {
  static Future<List<Directory>> obtenerRaicesAlmacenamiento() async {
    final raices = <Directory>[];

    if (!Platform.isAndroid) {
      // En otras plataformas no aplica el concepto de "volúmenes externos"
      return raices;
    }

    try {
      final dirs = await getExternalStorageDirectories();
      if (dirs == null) return raices;

      for (final dir in dirs) {
        // dir.path suele ser algo como:
        // /storage/emulated/0/Android/data/<package>/files
        // o para SD: /storage/XXXX-XXXX/Android/data/<package>/files
        final partes = dir.path.split(Platform.pathSeparator);
        final indiceAndroid = partes.indexOf('Android');
        if (indiceAndroid == -1) continue;

        final raizPath =
            partes.sublist(0, indiceAndroid).join(Platform.pathSeparator);
        if (raizPath.isEmpty) continue;

        final raiz = Directory(raizPath);
        if (await raiz.exists() && !raices.any((r) => r.path == raiz.path)) {
          raices.add(raiz);
        }
      }
    } catch (e) {
      // si falla, devolvemos lo que se haya podido obtener hasta el momento
    }

    return raices;
  }
}