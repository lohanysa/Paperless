# PAPERLESS
![logo de paperless](image.png)
esta es la version 3 del proyecto paperless

### flujo para la extraccion de metadatos de los archivos
![estructura_para la extraccion optimas de metadatos](metadata_bloc_architecture.svg)

estructura de archivos involucrados

lib/
├── core/
│   └── metadata/
│       ├── metadata_extractor.dart        ← interface abstracta
│       ├── pdf_metadata_extractor.dart    ← implementación PDF
│       └── epub_metadata_extractor.dart   ← implementación EPUB
├── models/
│   └── booksModels/
│       └── book.dart                      ← (ya existe, se extiende)
├── data/
│   └── dataBooks/
│       └── book_repository.dart           ← coordina cache vs extracción
└── bloc/
    └── books/
        ├── books_bloc.dart
        ├── books_event.dart
        └── books_state.dart

! mas adelante se utilizara una base de datos local cuando sea mas grande

### Flujo completo de una sola mirada

initState()
    │
    ▼
PermissionHandler → DirectoryHelper → FileScanner
    │  (rutas de archivos físicos)
    ▼
context.read<BooksBloc>().add(LoadAllBooks([...rutas...]))
    │
    ▼
BooksBloc revisa _cache
    ├── Si ya están → emite BooksLoaded(cache) inmediato
    └── Si no → BookRepository.extractAll() → guarda en _cache → emite BooksLoaded
    │
    ▼
BlocBuilder reconstruye la UI
    └── state.books.values  →  List<Book>  →  _BookCard(book)
            │
            ├── book.title          → título de la tarjeta
            ├── book.author         → subtítulo
            ├── book.coverImage     → Image.memory()
            ├── book.lastPageRead   → barra de progreso
            ├── book.totalPages     → "pág. X de Y"
            └── book.lastReadAt     → "Hace 2 días" / "Nuevo"