import 'package:ConejoLector/Bloc/Books/Books_bloc.dart';
import 'package:ConejoLector/Bloc/Books/Books_event.dart';
import 'package:ConejoLector/Bloc/Books/Books_state.dart';
import 'package:ConejoLector/Feature/Components/BookCard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ConejoLector/Core/Repository/permisson.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Conejo Lector',
          style: TextStyle(
            color: Color.fromARGB(255, 167, 202, 173),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: BlocBuilder<Booksbloc, BooksState>(
        builder: (context, state) {
          if (state is BooksEmpy) {
            return _buildEmptyState(context);
          } else if (state is BooksLoaded) {
            if (state.books.isEmpty) {
              return const Center(child: Text('No se encontraron libros en el escaneo'));
            }
            // Si hay libros, construye la lista
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: state.books.length,
              itemBuilder: (context, index) {
                final libro = state.books[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: BookCard(libro: libro, onTap: () {}),
                );
              },
            );
              }  else if (state is BooksLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is BooksError) {
                    return Center(child: Text('Error: ${state.message}'));
                  } else if (state is BooksPermissionDenied) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Se necesita permiso de almacenamiento para escanear tus libros.',
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: () => PermissionUtil.openSettings(),
                                child: const Text('Abrir configuración'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }else {
                      // cubre BooksInitial y cualquier estado no manejado explícitamente
                      return const Center(child: CircularProgressIndicator());
                    }
          },
        ),
      );
    }


  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Card(
        elevation: 4,
        margin: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(9),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Nota',
                textAlign: TextAlign.right,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 12),
              const Text(
                'Concede permiso para escanear tus libros.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.bottomRight,
                child: TextButton(
                  onPressed: () {
                    context.read<Booksbloc>().add(ScanBooks());
                  },
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Escanear',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}