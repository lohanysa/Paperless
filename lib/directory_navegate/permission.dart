import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

/// Clase de utilidad para manejar permisos de almacenamiento en Android.
/// En iOS no es necesario pedir permisos explícitos para acceder a archivos en la sandbox de la app.
class PermissionHandler {
  /// Solicita permiso de almacenamiento. Devuelve true si el permiso fue concedido.
  static Future<bool> requestStoragePermission() async {
    // Primero leemos el estado actual para poder detectar permisos permanentes.
    if (Platform.isAndroid) {
      // 1. Verificar si ya tiene el permiso de "Acceso a todos los archivos"
      if (await Permission.manageExternalStorage.isGranted) {
        return true;
      }

      // 2. Si no lo tiene, solicitarlo
      // Esto abrirá automáticamente la pantalla de Ajustes del Sistema para tu App
      final status = await Permission.manageExternalStorage.request();

      if (status.isGranted) {
        return true;
      } else {
        // Si el usuario lo deniega, puedes intentar el permiso estándar (Android 10 o menos)
        final storageStatus = await Permission.storage.request();
        return storageStatus.isGranted;
      }
    }
    return true; // iOS
  }
}

//esto principalmente busca en la carpeta de descarga 
//luego debere implementar otro que busque en otras carpetas
class DirectoryHelper {
  /// Devuelve la ruta del directorio de documentos de la app.
  static Future<String> getDocumentsDirectoryPath() async {
    if (Platform.isAndroid) {
      // Esta es la ruta estándar en casi todos los Android
      final directory = Directory('/storage/emulated/0/Download');
      if (await directory.exists()) {
        return directory.path;
      }
    }

    final downloadsDir = await getDownloadsDirectory();
    return downloadsDir?.path ?? (await getApplicationDocumentsDirectory()).path;
  }
}
