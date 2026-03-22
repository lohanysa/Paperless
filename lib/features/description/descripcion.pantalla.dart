import 'package:flutter/material.dart';

/// Modelo simple para representar los datos del archivo.
/// En un gestor de estado (BLoC/Cubit/etc.) este modelo vendría de la capa de dominio.
class FileDescriptionData {
  final String title;
  final String author;
  final String downloadedAt;
  final String lastReadAt;
  final int currentPage;
  final int totalPages;
  final String coverImageUrl;

  const FileDescriptionData({
    required this.title,
    required this.author,
    required this.downloadedAt,
    required this.lastReadAt,
    required this.currentPage,
    required this.totalPages,
    required this.coverImageUrl,
  });
}

/// Pantalla de descripción de un archivo. Recibe los datos por constructor.
/// Comentarios explican el flujo de datos y cómo integrar un gestor de estado.
class DescripcionPantalla extends StatelessWidget {
  final FileDescriptionData file;

  const DescripcionPantalla({super.key, required this.file});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de archivo'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildCover(),
              const SizedBox(height: 24),
              _buildInfoCard(),
              const SizedBox(height: 20),
              _buildProgressRow(),
              const Spacer(),
              _buildContinueButton(context),
            ],
          ),
        ),
      ),
    );
  }

  /// Aquí se crea la área de imagen de portada centrada.
  Widget _buildCover() {
    return Center(
      child: Container(
        width: 180,
        height: 240,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            const BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.15),
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
          image: DecorationImage(
            image: NetworkImage(file.coverImageUrl),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  /// Esta tarjeta muestra el nombre, autor y fechas.
  /// En un BLoC, estos valores vendrían desde el estado actual.
  Widget _buildInfoCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(file.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.person, size: 18, color: Colors.grey),
                const SizedBox(width: 6),
                Text('Autor: ${file.author}', style: const TextStyle(fontSize: 14)),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.download, size: 18, color: Colors.grey),
                const SizedBox(width: 6),
                Text('Descargado: ${file.downloadedAt}', style: const TextStyle(fontSize: 14)),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.history, size: 18, color: Colors.grey),
                const SizedBox(width: 6),
                Text('Última lectura: ${file.lastReadAt}', style: const TextStyle(fontSize: 14)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Muestra el progreso en texto en formato 'página X de Y'.
  /// Si se integra con BLoC, esta función se llamaría desde el estado para actualizar dinámicamente.
  Widget _buildProgressRow() {
    return Text(
      'página ${file.currentPage} de ${file.totalPages}',
      textAlign: TextAlign.left,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    );
  }

  /// Botón de acción destacado que continúa la lectura.
  /// En un gestor de estado, al presionar se dispararía un evento como `ContinueReadingRequested`.
  Widget _buildContinueButton(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        // El flujo de datos típico con BLoC:
        // 1) Dispatch evento en el BLoC/Cubit.
        // 2) BLoC actualiza el estado con la página actual.
        // 3) UI se rebuild con el nuevo estado.
        // Por ahora se usa un Navigator.pop simulado.
        Navigator.of(context).pop();
      },
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: const Text('Continuar lectura', style: TextStyle(fontSize: 16)),
    );
  }
}
