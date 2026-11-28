package com.example.paperless3

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Color
import android.graphics.pdf.PdfRenderer
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.DocumentsContract
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.FileOutputStream
import java.util.concurrent.Executors

/**
 * Acceso a carpetas elegidas por el usuario mediante el Storage Access
 * Framework (SAF). Para las carpetas que SAF no deja elegir en Android 11+
 * (Descargas, WhatsApp...) se usa, solo si el usuario lo acepta, el permiso
 * "Acceso a todos los archivos" y rutas normales.
 *
 * El usuario elige cada carpeta en el selector del sistema; la app guarda un
 * permiso PERSISTENTE de solo lectura sobre ella y la puede volver a escanear
 * en cada arranque sin preguntar de nuevo.
 */
class MainActivity : FlutterActivity() {

    private companion object {
        const val CANAL = "conejolector/saf"
        const val CODIGO_ELEGIR_CARPETA = 4201
        const val CODIGO_ACCESO_TOTAL = 4202
        const val CODIGO_ELEGIR_ARCHIVOS = 4203
        const val AUTORIDAD_ALMACENAMIENTO = "com.android.externalstorage.documents"
        const val PREFS = "conejolector_carpetas"
        const val CLAVE_LOCALES = "carpetas_locales"
    }

    /** Trabajo de disco fuera del hilo principal. */
    private val ejecutor = Executors.newFixedThreadPool(2)
    private val hiloPrincipal = Handler(Looper.getMainLooper())

    /** Respuesta pendiente del selector de carpetas. */
    private var resultadoElegir: MethodChannel.Result? = null

    /** Respuesta pendiente de la solicitud de "acceso a todos los archivos". */
    private var resultadoAcceso: MethodChannel.Result? = null

    /** Respuesta pendiente del selector de archivos sueltos. */
    private var resultadoArchivos: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CANAL)
            .setMethodCallHandler(::atender)
    }

    override fun onDestroy() {
        ejecutor.shutdown()
        super.onDestroy()
    }

    private fun atender(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "elegirCarpeta" -> elegirCarpeta(call.argument<String>("sugerencia"), result)
            "carpetas" -> result.success(carpetasConcedidas())
            "quitarCarpeta" -> {
                val id = call.argument<String>("id")!!
                if (id.startsWith("content://")) quitarCarpeta(Uri.parse(id)) else quitarLocal(id)
                result.success(null)
            }
            "accesoTotal" -> result.success(tieneAccesoTotal())
            "pedirAccesoTotal" -> pedirAccesoTotal(result)
            "carpetasDelSistema" -> result.success(carpetasDelSistema())
            "elegirArchivos" -> elegirArchivos(result)
            "cantidadSueltos" -> result.success(cantidadSueltos())
            "quitarSueltos" -> {
                quitarSueltos()
                result.success(null)
            }
            "archivosSueltos" -> enSegundoPlano(result) {
                archivosSueltos(
                    call.argument<List<String>>("extensiones")!!.map { it.lowercase() }.toSet(),
                )
            }
            "agregarCarpetaLocal" -> {
                val ruta = call.argument<String>("ruta")!!
                if (!File(ruta).isDirectory) {
                    result.error("NO_EXISTE", "La carpeta no existe", null)
                } else {
                    guardarLocales(leerLocales() + ruta)
                    result.success(describirLocal(ruta))
                }
            }
            "listar" -> enSegundoPlano(result) {
                listar(
                    Uri.parse(call.argument<String>("id")!!),
                    call.argument<List<String>>("extensiones")!!.map { it.lowercase() }.toSet(),
                )
            }
            "copiar" -> enSegundoPlano(result) {
                copiar(Uri.parse(call.argument<String>("id")!!), call.argument<String>("destino")!!)
                true
            }
            "existe" -> enSegundoPlano(result) {
                existe(Uri.parse(call.argument<String>("id")!!))
            }
            "portadaPdf" -> enSegundoPlano(result) {
                portadaPdf(
                    Uri.parse(call.argument<String>("id")!!),
                    call.argument<Int>("ancho") ?: 160,
                )
            }
            else -> result.notImplemented()
        }
    }

    /** Ejecuta [trabajo] en el pool y responde en el hilo principal. */
    private fun enSegundoPlano(result: MethodChannel.Result, trabajo: () -> Any?) {
        ejecutor.execute {
            try {
                val valor = trabajo()
                hiloPrincipal.post { result.success(valor) }
            } catch (e: SecurityException) {
                hiloPrincipal.post { result.error("SIN_ACCESO", e.message, null) }
            } catch (e: Exception) {
                hiloPrincipal.post { result.error("ERROR", e.message ?: e.toString(), null) }
            }
        }
    }

    // ─── Elegir / listar / quitar carpetas ───────────────────────────────────

    private fun elegirCarpeta(sugerencia: String?, result: MethodChannel.Result) {
        if (resultadoElegir != null) {
            result.error("OCUPADO", "Ya hay un selector abierto", null)
            return
        }
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
            addFlags(
                Intent.FLAG_GRANT_READ_URI_PERMISSION or
                    Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION,
            )
            // Abrir el selector directamente en una carpeta sugerida
            // (p. ej. "Documents" o "Books"), si el sistema lo permite.
            if (sugerencia != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                putExtra(
                    DocumentsContract.EXTRA_INITIAL_URI,
                    DocumentsContract.buildDocumentUri(AUTORIDAD_ALMACENAMIENTO, "primary:$sugerencia"),
                )
            }
        }
        resultadoElegir = result
        try {
            startActivityForResult(intent, CODIGO_ELEGIR_CARPETA)
        } catch (e: Exception) {
            resultadoElegir = null
            result.error("SIN_SELECTOR", "No hay un selector de carpetas disponible", null)
        }
    }

    @Deprecated("API de FlutterActivity (no es ComponentActivity)")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == CODIGO_ELEGIR_ARCHIVOS) {
            recibirArchivos(resultCode, data)
            return
        }
        if (requestCode == CODIGO_ACCESO_TOTAL) {
            // La pantalla de Ajustes no devuelve un resultado útil: se
            // comprueba el permiso al volver.
            resultadoAcceso?.success(tieneAccesoTotal())
            resultadoAcceso = null
            return
        }
        if (requestCode != CODIGO_ELEGIR_CARPETA) return

        val result = resultadoElegir ?: return
        resultadoElegir = null

        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(null) // El usuario canceló.
            return
        }
        try {
            // Conservar el acceso entre reinicios de la app.
            contentResolver.takePersistableUriPermission(uri, Intent.FLAG_GRANT_READ_URI_PERMISSION)
            result.success(describirCarpeta(uri))
        } catch (e: Exception) {
            result.error("SIN_ACCESO", e.message, null)
        }
    }

    private fun carpetasConcedidas(): List<Map<String, Any?>> =
        contentResolver.persistedUriPermissions
            .filter { it.isReadPermission && DocumentsContract.isTreeUri(it.uri) }
            .map { describirCarpeta(it.uri) } +
            (if (BuildConfig.ACCESO_TOTAL) leerLocales().sorted().map { describirLocal(it) } else emptyList())

    // ─── Libros sueltos (selector de ARCHIVOS) ───────────────────────────────
    //
    // El selector de archivos sí deja entrar a Descargas y WhatsApp, también
    // en Android 11+ y sin permisos especiales. Cada archivo elegido queda con
    // un permiso persistente de solo lectura.

    private fun elegirArchivos(result: MethodChannel.Result) {
        if (resultadoArchivos != null) {
            result.error("OCUPADO", "Ya hay un selector abierto", null)
            return
        }
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            // Muchos proveedores reportan EPUB/MOBI como octet-stream: se
            // acepta todo y se filtra por extensión al listar.
            type = "*/*"
            putExtra(
                Intent.EXTRA_MIME_TYPES,
                arrayOf(
                    "application/pdf",
                    "application/epub+zip",
                    "application/x-mobipocket-ebook",
                    "application/octet-stream",
                ),
            )
            putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true)
            addFlags(
                Intent.FLAG_GRANT_READ_URI_PERMISSION or
                    Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION,
            )
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                putExtra(
                    DocumentsContract.EXTRA_INITIAL_URI,
                    DocumentsContract.buildDocumentUri(AUTORIDAD_ALMACENAMIENTO, "primary:Download"),
                )
            }
        }
        resultadoArchivos = result
        try {
            startActivityForResult(intent, CODIGO_ELEGIR_ARCHIVOS)
        } catch (e: Exception) {
            resultadoArchivos = null
            result.error("SIN_SELECTOR", "No hay un selector de archivos disponible", null)
        }
    }

    private fun recibirArchivos(resultCode: Int, data: Intent?) {
        val result = resultadoArchivos ?: return
        resultadoArchivos = null
        if (resultCode != Activity.RESULT_OK || data == null) {
            result.success(0) // Canceló.
            return
        }
        val uris = ArrayList<Uri>()
        data.clipData?.let { clip -> for (i in 0 until clip.itemCount) uris.add(clip.getItemAt(i).uri) }
        data.data?.let { if (it !in uris) uris.add(it) }

        var agregados = 0
        for (uri in uris) {
            try {
                contentResolver.takePersistableUriPermission(uri, Intent.FLAG_GRANT_READ_URI_PERMISSION)
                agregados++
            } catch (_: Exception) {
                // Proveedor sin permisos persistentes: no se puede conservar.
            }
        }
        result.success(agregados)
    }

    /** Archivos sueltos concedidos que siguen existiendo, con [extensiones]. */
    private fun archivosSueltos(extensiones: Set<String>): List<Map<String, Any?>> {
        val columnas = arrayOf(
            DocumentsContract.Document.COLUMN_DISPLAY_NAME,
            DocumentsContract.Document.COLUMN_SIZE,
            DocumentsContract.Document.COLUMN_LAST_MODIFIED,
        )
        return contentResolver.persistedUriPermissions
            .filter { it.isReadPermission && !DocumentsContract.isTreeUri(it.uri) }
            .mapNotNull { permiso ->
                try {
                    contentResolver.query(permiso.uri, columnas, null, null, null)?.use { c ->
                        if (!c.moveToFirst()) return@use null
                        val nombre = c.getString(0) ?: return@use null
                        if (nombre.substringAfterLast('.', "").lowercase() !in extensiones) return@use null
                        mapOf(
                            "id" to permiso.uri.toString(),
                            "nombre" to nombre,
                            "tamano" to (if (c.isNull(1)) 0L else c.getLong(1)),
                            "modificado" to (if (c.isNull(2)) 0L else c.getLong(2)),
                        )
                    }
                } catch (_: Exception) {
                    null // Borrado o sin acceso.
                }
            }
    }

    private fun cantidadSueltos(): Int =
        contentResolver.persistedUriPermissions
            .count { it.isReadPermission && !DocumentsContract.isTreeUri(it.uri) }

    private fun quitarSueltos() {
        contentResolver.persistedUriPermissions
            .filter { !DocumentsContract.isTreeUri(it.uri) }
            .forEach { quitarCarpeta(it.uri) }
    }

    // ─── Carpetas del sistema (Descargas, WhatsApp...) ───────────────────────
    //
    // El selector del sistema NO deja elegir "Download" ni la raíz del
    // almacenamiento en Android 11+. Para esas carpetas se usa el permiso
    // "Acceso a todos los archivos" y se leen con rutas normales.

    /** En la versión Play el permiso no existe en el manifest: siempre false. */
    private fun tieneAccesoTotal(): Boolean =
        if (!BuildConfig.ACCESO_TOTAL) {
            false
        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            Environment.isExternalStorageManager()
        } else {
            checkSelfPermission(Manifest.permission.READ_EXTERNAL_STORAGE) ==
                PackageManager.PERMISSION_GRANTED
        }

    private fun pedirAccesoTotal(result: MethodChannel.Result) {
        if (!BuildConfig.ACCESO_TOTAL || tieneAccesoTotal()) {
            result.success(tieneAccesoTotal())
            return
        }
        if (resultadoAcceso != null) {
            result.error("OCUPADO", "Ya hay una solicitud de permiso abierta", null)
            return
        }
        resultadoAcceso = result
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val paraEstaApp = Intent(
                Settings.ACTION_MANAGE_APP_ALL_FILES_ACCESS_PERMISSION,
                Uri.parse("package:$packageName"),
            )
            try {
                startActivityForResult(paraEstaApp, CODIGO_ACCESO_TOTAL)
            } catch (_: Exception) {
                try {
                    startActivityForResult(
                        Intent(Settings.ACTION_MANAGE_ALL_FILES_ACCESS_PERMISSION),
                        CODIGO_ACCESO_TOTAL,
                    )
                } catch (e: Exception) {
                    resultadoAcceso = null
                    result.error("SIN_AJUSTES", "No se pudieron abrir los ajustes de permisos", null)
                }
            }
        } else {
            requestPermissions(arrayOf(Manifest.permission.READ_EXTERNAL_STORAGE), CODIGO_ACCESO_TOTAL)
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != CODIGO_ACCESO_TOTAL) return
        resultadoAcceso?.success(tieneAccesoTotal())
        resultadoAcceso = null
    }

    /** Carpetas habituales donde se acumulan libros. */
    private fun carpetasDelSistema(): List<Map<String, Any?>> {
        if (!BuildConfig.ACCESO_TOTAL) return emptyList()
        val base = Environment.getExternalStorageDirectory().absolutePath
        val candidatas = listOf(
            "Descargas" to listOf(descargas()),
            "WhatsApp" to listOf(
                "$base/Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Documents",
                "$base/WhatsApp/Media/WhatsApp Documents",
            ),
            "WhatsApp Business" to listOf(
                "$base/Android/media/com.whatsapp.w4b/WhatsApp Business/Media/WhatsApp Business Documents",
                "$base/WhatsApp Business/Media/WhatsApp Business Documents",
            ),
            "Telegram" to listOf(
                "$base/Android/media/org.telegram.messenger/Telegram/Telegram Documents",
                "$base/Telegram/Telegram Documents",
            ),
        )
        // Sin permiso no siempre se puede comprobar si existen: se ofrece la
        // primera ruta y se verifica al agregarla.
        val acceso = tieneAccesoTotal()
        return candidatas.mapNotNull { (nombre, rutas) ->
            val ruta = if (acceso) rutas.firstOrNull { File(it).isDirectory } else rutas.first()
            ruta?.let { mapOf("nombre" to nombre, "ruta" to it) }
        }
    }

    private fun descargas(): String =
        Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS).absolutePath

    private fun prefs() = getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    private fun leerLocales(): Set<String> =
        prefs().getStringSet(CLAVE_LOCALES, emptySet())?.toSet() ?: emptySet()

    private fun guardarLocales(rutas: Set<String>) {
        prefs().edit().putStringSet(CLAVE_LOCALES, rutas).apply()
    }

    private fun quitarLocal(ruta: String) = guardarLocales(leerLocales() - ruta)

    /** Igual que [describirCarpeta], pero para una ruta local. */
    private fun describirLocal(ruta: String): Map<String, Any?> {
        val base = Environment.getExternalStorageDirectory().absolutePath
        val interna = ruta.startsWith(base)
        val relativa = ruta.removePrefix(base).trim('/')
        val nombre = when {
            ruta == descargas() -> "Descargas"
            ruta.contains("WhatsApp Business") -> "WhatsApp Business"
            ruta.contains("WhatsApp") -> "WhatsApp"
            ruta.contains("Telegram") -> "Telegram"
            else -> ruta.trimEnd('/').substringAfterLast('/')
        }
        return mapOf(
            "id" to ruta,
            // Mismo formato que SAF, para detectar carpetas solapadas.
            "docId" to if (interna) "primary:$relativa" else ruta,
            "nombre" to nombre,
            "descripcion" to if (interna) "Memoria interna/$relativa" else ruta,
        )
    }

    private fun quitarCarpeta(uri: Uri) {
        try {
            contentResolver.releasePersistableUriPermission(uri, Intent.FLAG_GRANT_READ_URI_PERMISSION)
        } catch (_: Exception) {
            // Ya no estaba concedida.
        }
    }

    /** id = URI del árbol; docId = "primary:Books/Novelas"; nombre legible. */
    private fun describirCarpeta(uri: Uri): Map<String, Any?> {
        val docId = DocumentsContract.getTreeDocumentId(uri)
        val volumen = docId.substringBefore(':')
        val ruta = docId.substringAfter(':', "")
        val ubicacion = if (volumen == "primary") "Memoria interna" else "Tarjeta SD"
        return mapOf(
            "id" to uri.toString(),
            "docId" to docId,
            "nombre" to (ruta.substringAfterLast('/').ifEmpty { ubicacion }),
            "descripcion" to if (ruta.isEmpty()) ubicacion else "$ubicacion/$ruta",
        )
    }

    /** Recorre el árbol completo y devuelve los archivos con [extensiones]. */
    private fun listar(arbol: Uri, extensiones: Set<String>): List<Map<String, Any?>> {
        val columnas = arrayOf(
            DocumentsContract.Document.COLUMN_DOCUMENT_ID,
            DocumentsContract.Document.COLUMN_DISPLAY_NAME,
            DocumentsContract.Document.COLUMN_MIME_TYPE,
            DocumentsContract.Document.COLUMN_SIZE,
            DocumentsContract.Document.COLUMN_LAST_MODIFIED,
        )
        val resultado = ArrayList<Map<String, Any?>>()
        val pendientes = ArrayDeque<String>()
        pendientes.add(DocumentsContract.getTreeDocumentId(arbol))

        while (pendientes.isNotEmpty()) {
            val docId = pendientes.removeLast()
            val hijos = DocumentsContract.buildChildDocumentsUriUsingTree(arbol, docId)
            val cursor = contentResolver.query(hijos, columnas, null, null, null)
                ?: throw SecurityException("No se puede leer la carpeta")
            cursor.use { c ->
                while (c.moveToNext()) {
                    val id = c.getString(0) ?: continue
                    val nombre = c.getString(1) ?: continue
                    if (nombre.startsWith(".")) continue // Ocultos: .thumbnails, .trashed...

                    if (c.getString(2) == DocumentsContract.Document.MIME_TYPE_DIR) {
                        pendientes.add(id)
                        continue
                    }
                    if (nombre.substringAfterLast('.', "").lowercase() !in extensiones) continue

                    resultado.add(
                        mapOf(
                            "id" to DocumentsContract.buildDocumentUriUsingTree(arbol, id).toString(),
                            "nombre" to nombre,
                            "tamano" to (if (c.isNull(3)) 0L else c.getLong(3)),
                            "modificado" to (if (c.isNull(4)) 0L else c.getLong(4)),
                        ),
                    )
                }
            }
        }
        return resultado
    }

    // ─── Archivos ────────────────────────────────────────────────────────────

    /** Copia un documento a un archivo local (para leerlo con dart:io). */
    private fun copiar(uri: Uri, destino: String) {
        val archivo = File(destino)
        archivo.parentFile?.mkdirs()
        val entrada = contentResolver.openInputStream(uri)
            ?: throw IllegalStateException("No se pudo abrir el archivo")
        entrada.use { input ->
            FileOutputStream(archivo).use { output -> input.copyTo(output, 256 * 1024) }
        }
    }

    private fun existe(uri: Uri): Boolean = try {
        contentResolver.query(
            uri,
            arrayOf(DocumentsContract.Document.COLUMN_DOCUMENT_ID),
            null, null, null,
        )?.use { it.moveToFirst() } ?: false
    } catch (_: Exception) {
        false
    }

    /**
     * Miniatura JPEG de la 1.ª página leyendo el PDF directamente desde el
     * URI (sin copiarlo). Devuelve null si está cifrado o dañado.
     */
    private fun portadaPdf(uri: Uri, ancho: Int): ByteArray? = try {
        val descriptor = contentResolver.openFileDescriptor(uri, "r")
            ?: throw IllegalStateException("No se pudo abrir el archivo")
        descriptor.use { pfd ->
            PdfRenderer(pfd).use { renderer ->
                if (renderer.pageCount == 0) return@use null
                renderer.openPage(0).use { pagina ->
                    val alto = (ancho * pagina.height / pagina.width.toFloat())
                        .toInt().coerceIn(1, ancho * 4)
                    val bitmap = Bitmap.createBitmap(ancho, alto, Bitmap.Config.ARGB_8888)
                    bitmap.eraseColor(Color.WHITE) // Los PDF asumen fondo blanco.
                    pagina.render(bitmap, null, null, PdfRenderer.Page.RENDER_MODE_FOR_DISPLAY)
                    val salida = ByteArrayOutputStream()
                    bitmap.compress(Bitmap.CompressFormat.JPEG, 75, salida)
                    bitmap.recycle()
                    salida.toByteArray()
                }
            }
        }
    } catch (_: Exception) {
        null
    }
}
