import 'dart:io';

import 'package:ConejoLector/Models/Metadata.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'Books_event.dart';
import 'Books_state.dart';
import '/Core/Repository/permisson.dart';
import 'package:isar/isar.dart';
import 'package:ConejoLector/Core/Repository/StorageUtil.dart';

import 'package:ConejoLector/core/Metadatos/GlobalExtractor.dart';

class Booksbloc extends Bloc<BooksEvent,BooksState>{
  
  final Isar isar;

   
   Booksbloc({required this.isar}) : super(BooksInitial()){
    //// 1. EVENTO: Escaneo Inicial
   on<ScanBooks>((event, emit) async {
      emit(BooksLoading());

      try {
        final result = await PermissionUtil.checkAndRequestFilePermissions();

        if (!result.granted) {
          emit(BooksPermissionDenied());
          return;
        }

        final raices = await StorageUtil.obtenerRaicesAlmacenamiento();

        if (raices.isEmpty) {
          emit(BooksError('No se encontraron ubicaciones de almacenamiento.'));
          return;
        }

        for (final raiz in raices) {
          await for (final metadata in GlobalExtractor().escanear(raiz)) {
            await isar.writeTxn(() async {
              await isar.metadatas.putByRuta_archivo(metadata);
            });
          }
        }

        final todosLosLibros = await isar.metadatas.where().findAll();
        emit(BooksLoaded(books: todosLosLibros));
      } catch (e) {
        debugPrint('Error en scanbooks $e');
        emit(BooksError('Error al escanear: $e'));
      }
    });

    //verificacion de datos en la base de datos
    on<CheckInitialStatus>((event, emit)async {
       
          final isdatos = await isar.metadatas.count(); 

          //debugPrint('ESTO ES LO QUE TIENE EL COUNT ${isdatos}');

        if (isdatos == 0){ 

          emit(BooksEmpy());

        }else {
          List<Metadata> todosLosLibros = await isar.metadatas.where().findAll();
          
          emit(BooksLoaded(books: todosLosLibros));
        }       
      

    });
  }

    
   
   
}