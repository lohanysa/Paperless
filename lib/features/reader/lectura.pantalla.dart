import 'package:flutter/material.dart';

/// Tipo de documento para la pantalla de lectura.
enum DocumentFormat { pdf, epub }

/// Modelo de documento simplificado. En un gestor de estado esto vendría del repositorio.
class ReaderDocument {
  final String title;
  final String author;
  final DocumentFormat format;
  final String source;
  final int currentPage;
  final int totalPages;

  ReaderDocument({
    required this.title,
    required this.author,
    required this.format,
    required this.source,
    required this.currentPage,
    required this.totalPages,
  });
}

/// Pantalla principal de lectura. Soporta PDF y EPUB.
/// Comentarios sobre guardado automático y separación de temas incluidos.
class LecturaPantalla extends StatefulWidget {
  final ReaderDocument document;

  const LecturaPantalla({super.key, required this.document});

  @override
  State<LecturaPantalla> createState() => _LecturaPantallaState();
}

class _LecturaPantallaState extends State<LecturaPantalla> {
  // Configuración de EPUB local a este widget (independiente del tema general).
  String _epubFontFamily = 'Roboto';
  double _epubFontSize = 18;
  Color _epubBackground = const Color(0xFFFFFBF0);
  Color _epubTextColor = Colors.black87;

  int _currentPage = 1;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.document.currentPage;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.document.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark),
            tooltip: 'Guardar progreso',
            onPressed: _saveProgress,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildDocInfoHeader(),
          const Divider(height: 1),
          Expanded(child: _buildReaderArea()),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildDocInfoHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.menu_book, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.document.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('Autor: ${widget.document.author}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
              ],
            ),
          ),
          Text('página $_currentPage / ${widget.document.totalPages}'),
        ],
      ),
    );
  }

  Widget _buildReaderArea() {
    if (widget.document.format == DocumentFormat.pdf) {
      // Para PDF, se recomienda un package externo como `syncfusion_flutter_pdfviewer`.
      // Ejemplo: PdfViewer.asset(widget.document.source)
      return _buildPdfPlaceholder();
    }
    return _buildEpubReader();
  }

  Widget _buildPdfPlaceholder() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.picture_as_pdf, size: 72, color: Colors.redAccent),
            const SizedBox(height: 14),
            const Text('Visualización PDF', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            const Text('Agrega un paquete de PDF y renderiza aquí con el source del documento.'),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: _nextPage,
              child: const Text('Avanzar 1 página (demo)'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEpubReader() {
    // El contenido de EPUB se renderiza con la configuración local de fuente/colores.
    return Container(
      color: _epubBackground,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Text('Ejemplo de texto EPUB (página $_currentPage)',
                style: TextStyle(
                  fontFamily: _epubFontFamily,
                  fontSize: _epubFontSize,
                  color: _epubTextColor,
                )),
            const SizedBox(height: 12),
            const Text(
              'Este es un texto de ejemplo para ver cómo se aplica la configuración de lectura.\nPuedes cambiar el tamaño de letra, la fuente y los colores sin afectar el tema global de la app.',
              style: TextStyle(height: 1.5),
            ),
            const SizedBox(height: 20),
            _buildEpubControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildEpubControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Opciones EPUB', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Row(
          children: [
            const Text('Fuente:'),
            const SizedBox(width: 8),
            DropdownButton<String>(
              value: _epubFontFamily,
              items: const [
                DropdownMenuItem(value: 'Roboto', child: Text('Roboto')),
                DropdownMenuItem(value: 'Georgia', child: Text('Georgia')),
                DropdownMenuItem(value: 'Merriweather', child: Text('Merriweather')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _epubFontFamily = value);
                }
              },
            ),
          ],
        ),
        Row(
          children: [
            const Text('Tamaño:'),
            Expanded(
              child: Slider(
                value: _epubFontSize,
                min: 12,
                max: 28,
                divisions: 8,
                label: '${_epubFontSize.toInt()}',
                onChanged: (value) => setState(() => _epubFontSize = value),
              ),
            ),
          ],
        ),
        Row(
          children: [
            const Text('Fondo:'),
            const SizedBox(width: 8),
            _colorButton(Colors.white, 'Blanco'),
            const SizedBox(width: 6),
            _colorButton(const Color(0xFFFFF7E0), 'Marfil'),
            const SizedBox(width: 6),
            _colorButton(const Color(0xFF222222), 'Noche'),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Text('Texto:'),
            const SizedBox(width: 8),
            _textColorButton(Colors.black87, 'Negro'),
            const SizedBox(width: 6),
            _textColorButton(Colors.blueGrey, 'Gris'),
            const SizedBox(width: 6),
            _textColorButton(Colors.white, 'Claro'),
          ],
        ),
      ],
    );
  }

  Widget _colorButton(Color color, String label) {
    return InkWell(
      onTap: () => setState(() => _epubBackground = color),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color,
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(label, style: TextStyle(fontSize: 12, color: color.computeLuminance() > 0.5 ? Colors.black : Colors.white)),
      ),
    );
  }

  Widget _textColorButton(Color color, String label) {
    return InkWell(
      onTap: () => setState(() => _epubTextColor = color),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color,
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(label, style: TextStyle(fontSize: 12, color: color.computeLuminance() > 0.5 ? Colors.black : Colors.white)),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: Colors.grey.shade100,
      child: Row(
        children: [
          Expanded(
            child: Text('página $_currentPage de ${widget.document.totalPages}', style: const TextStyle(fontWeight: FontWeight.w500)),
          ),
          IconButton(onPressed: _prevPage, icon: const Icon(Icons.chevron_left)),
          IconButton(onPressed: _nextPage, icon: const Icon(Icons.chevron_right)),
        ],
      ),
    );
  }

  void _nextPage() {
    setState(() {
      if (_currentPage < widget.document.totalPages) {
        _currentPage++;
      }
    });
    _saveProgress();
  }

  void _prevPage() {
    setState(() {
      if (_currentPage > 1) {
        _currentPage--;
      }
    });
    _saveProgress();
  }

  void _saveProgress() {
    // Guardado automático de la última página leída:
    // - En un BLoC, disparar evento `SaveLastPageRead(documentId, _currentPage)`.
    // - En un repositorio local, persisite en SharedPreferences o base de datos.
    // - Se puede hacer cada vez que cambia de página, o con debounce para no escribir demasiado.
    debugPrint('Guardar progreso: página $_currentPage');
  }
}
