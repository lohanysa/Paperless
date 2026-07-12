import 'package:ConejoLector/Bloc/Books/Books_event.dart';
import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ConejoLector/Models/Metadata.dart';
import 'package:ConejoLector/Bloc/Books/Books_bloc.dart';

import 'Feature/Home.dart';

void main() async {

  WidgetsFlutterBinding.ensureInitialized();
  final dir = await getApplicationDocumentsDirectory();

  //instancia de isar;

  final isar = Isar.getInstance() ?? await Isar.open(
    [MetadataSchema],
    directory: dir.path,
  );
  
  runApp(MyApp(isar: isar));
}

class MyApp extends StatelessWidget {
  final Isar isar ;
  const MyApp({super.key, required this.isar});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        primaryColor: const Color.fromARGB(255, 43, 78, 2),
      
      ),
      home: BlocProvider (
        create: (context)=> Booksbloc(isar: isar)
        ..add(CheckInitialStatus()),
        child : Home()
      )
    );
  }
}

