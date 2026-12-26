import 'package:ConejoLector/Bloc/Lector/ProgresoLecturaCubit.dart';
import 'package:ConejoLector/Domain/Entities/Book.dart';
import 'package:ConejoLector/Domain/Repositories/ContenidoRepository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pdfx/pdfx.dart';

/// Lector de archivos PDF.
///
/// Utiliza [pdfx] para renderizar páginas. El progreso de lectura lo
/// gestiona [ProgresoLecturaCubit] (debe estar disponible en el contexto):
/// este widget solo le informa la página actual.
class PdfReader extends StatefulWidget {
  final Book libro;

  const PdfReader({super.key, required this.libro});

  @override
  State<PdfReader> createState() => _PdfReaderState();
}

class _PdfReaderState extends State<PdfReader> {
  late PdfControllerPinch _controller;

  int _paginaActual = 1;
  int _totalPaginas = 0;
  bool _cargando = true;
  String? _error;

  /// Controla si la barra de navegación inferior es visible.
  bool _barraVisible = true;

  @override
  void initState() {
    super.initState();

    final paginaInicial = widget.libro.ultimaPagina > 0
        ? widget.libro.ultimaPagina
        : 1;

    _paginaActual = paginaInicial;

    _controller = PdfControllerPinch(
      // Si el libro está en una carpeta del selector del sistema, primero se
      // obtiene una copia local (cacheada) que pdfx pueda abrir.
      document: context
          .read<ContenidoRepository>()
          .archivoParaLeer(widget.libro)
          .then(PdfDocument.openFile),
      initialPage: paginaInicial,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ─── Progreso ────────────────────────────────────────────────────────────────

  /// Informa la posición actual al cubit, que decide el estado y la guarda.
  void _informarProgreso() {
    context.read<ProgresoLecturaCubit>().actualizar(
      posicion: _paginaActual,
      total: _totalPaginas,
    );
  }

  /// Al salir: espera a que el progreso quede escrito ANTES de cerrar la
  /// ruta, para que la pantalla anterior lea el valor actualizado.
  Future<void> _alIntentarSalir(bool didPop, Object? _) async {
    if (didPop) return;
    await context.read<ProgresoLecturaCubit>().esperarGuardado();
    if (mounted) Navigator.of(context).pop();
  }

  // ─── Navegación ──────────────────────────────────────────────────────────────

  void _irAPagina(int pagina) {
    final destino = pagina.clamp(1, _totalPaginas > 0 ? _totalPaginas : 1);
    _controller.jumpToPage(destino);
  }

  void _paginaAnterior() => _irAPagina(_paginaActual - 1);
  void _paginaSiguiente() => _irAPagina(_paginaActual + 1);

  void _toggleBarra() => setState(() => _barraVisible = !_barraVisible);

  // ─── Diálogo "ir a página" ───────────────────────────────────────────────────

  void _mostrarIrAPagina() {
    final controller = TextEditingController(text: '$_paginaActual');

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ir a página'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(
            labelText: 'Página (1 – $_totalPaginas)',
            border: const OutlineInputBorder(),
          ),
          onSubmitted: (_) {
            final n = int.tryParse(controller.text);
            if (n != null) _irAPagina(n);
            Navigator.pop(ctx);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final n = int.tryParse(controller.text);
              if (n != null) _irAPagina(n);
              Navigator.pop(ctx);
            },
            child: const Text('Ir'),
          ),
        ],
      ),
    );
  }

  // ─── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Intercepta el "atrás" (gesto, botón del sistema o maybePop) para
    // esperar a que el progreso quede guardado antes de cerrar.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: _alIntentarSalir,
      child: Scaffold(
        backgroundColor: theme.colorScheme.surface,
        body: Stack(
          children: [
            // ── Visor PDF ────────────────────────────────────────────────────────
            GestureDetector(
              onTap: _toggleBarra,
              child: _error != null
                  ? _buildError()
                  : PdfViewPinch(
                      controller: _controller,
                      onDocumentLoaded: (doc) {
                        setState(() {
                          _totalPaginas = doc.pagesCount;
                          _cargando = false;
                        });
                        // Registra la apertura (y el total real de páginas).
                        _informarProgreso();
                      },
                      onDocumentError: (err) {
                        setState(() {
                          _error = err.toString();
                          _cargando = false;
                        });
                      },
                      onPageChanged: (page) {
                        setState(() => _paginaActual = page);
                        _informarProgreso();
                      },
                      builders: PdfViewPinchBuilders<DefaultBuilderOptions>(
                        options: const DefaultBuilderOptions(),
                        documentLoaderBuilder: (_) => const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        ),
                        pageLoaderBuilder: (_) => const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        ),
                        errorBuilder: (_, err) => _buildError(),
                      ),
                    ),
            ),

            // ── Indicador de carga inicial ────────────────────────────────────────
            if (_cargando)
              const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),

            // ── AppBar flotante ───────────────────────────────────────────────────
            AnimatedPositioned(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              top: _barraVisible ? 0 : -120,
              left: 0,
              right: 0,
              child: _buildAppBar(theme),
            ),

            // ── Barra de navegación inferior ──────────────────────────────────────
            AnimatedPositioned(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              bottom: _barraVisible ? 0 : -120,
              left: 0,
              right: 0,
              child: _buildBottomBar(theme),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Widgets auxiliares ──────────────────────────────────────────────────────

  Widget _buildAppBar(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.black87, Colors.transparent],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
              onPressed: () => Navigator.maybePop(context),
            ),
            Expanded(
              child: Text(
                widget.libro.nombre,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              icon: const Icon(
                Icons.find_in_page_outlined,
                color: Colors.white,
              ),
              tooltip: 'Ir a página',
              onPressed: _mostrarIrAPagina,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(ThemeData theme) {
    final progreso = _totalPaginas > 0 ? _paginaActual / _totalPaginas : 0.0;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Colors.black87, Colors.transparent],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Slider de progreso
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 2,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                activeTrackColor: theme.colorScheme.primary,
                inactiveTrackColor: Colors.white30,
                thumbColor: theme.colorScheme.primary,
              ),
              child: Slider(
                value: progreso.clamp(0.0, 1.0),
                onChanged: _totalPaginas > 0
                    ? (v) {
                        final destino = (v * _totalPaginas).round().clamp(
                          1,
                          _totalPaginas,
                        );
                        _irAPagina(destino);
                      }
                    : null,
              ),
            ),

            // Controles y contador de páginas
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Botón anterior
                  IconButton(
                    icon: const Icon(
                      Icons.chevron_left,
                      color: Colors.white,
                      size: 30,
                    ),
                    onPressed: _paginaActual > 1 ? _paginaAnterior : null,
                  ),

                  // Contador
                  GestureDetector(
                    onTap: _mostrarIrAPagina,
                    child: Text(
                      '$_paginaActual / $_totalPaginas',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),

                  // Botón siguiente
                  IconButton(
                    icon: const Icon(
                      Icons.chevron_right,
                      color: Colors.white,
                      size: 30,
                    ),
                    onPressed: _paginaActual < _totalPaginas
                        ? _paginaSiguiente
                        : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.broken_image_outlined,
              size: 64,
              color: Colors.white54,
            ),
            const SizedBox(height: 16),
            const Text(
              'No se pudo abrir el PDF',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: const TextStyle(color: Colors.white54, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => Navigator.maybePop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Volver'),
            ),
          ],
        ),
      ),
    );
  }
}
