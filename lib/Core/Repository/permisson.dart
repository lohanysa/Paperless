import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart';
import 'dart:io' show  Platform;
import 'package:external_path/external_path.dart';

// esto deberia encargarse solo del permiso 
// el filter dbeera obtener la ruta 

class PermissionUtil {

  final bool granted;
  final String DownloadUrl;

  PermissionUtil({
    required this.granted,
    required this.DownloadUrl,  
  });


  /// Verifica y solicita los permisos necesarios para gestionar archivos
  static Future<PermissionUtil> checkAndRequestFilePermissions() async {
    // 1. verifica si es no es android

    if(!Platform.isAndroid){
      // puede ser windows, asi que se debe decir que si tiene permisos
      return PermissionUtil(granted: true, DownloadUrl: '');
    }

      final downloadUrl = await ExternalPath.getExternalStoragePublicDirectory(ExternalPath.DIRECTORY_DOWNLOAD);

      final manageStatus = await Permission.manageExternalStorage.request();
      debugPrint('\x1B[35m  Status del permiso: $manageStatus \x1B[0m');

    if (manageStatus.isGranted) {
      return PermissionUtil(granted: true, DownloadUrl: downloadUrl);
    }else{
      //android 10 o inferior
      //en caso de que no se otorgueue por que es inferior
      final storageStatus = await Permission.storage.request();
      return PermissionUtil(granted: storageStatus.isGranted, DownloadUrl: downloadUrl);

    }

   
  }
    

    /* if(isGranted){
      //solo carpeta de descargas 
      try {

        DownloadUrl = await ExternalPath.getExternalStoragePublicDirectory(ExternalPath.DIRECTORY_DOWNLOAD);

      } catch (e) {
        debugPrint('\x1B[35m  Error obteniendo la ruta de descargas: $e  \x1B[35m ');
        DownloadUrl = '';
      }
    
    }*/


  // metodo para forzar al usuario a abrir la configuracion de la app para que otorgue los permisos necesarios
  static Future<void> openSettings() async {
    await openAppSettings();
  }

}


