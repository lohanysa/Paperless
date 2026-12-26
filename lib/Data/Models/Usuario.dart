import 'package:isar_community/isar.dart';
part 'Usuario.g.dart';

@collection
class Usuario {
  late Id id;

  String? nickname;

  String? email;

  String? foto_perfil_url;

  String? proveedor_auth;

  String? token_auth;

  DateTime? creado;

  DateTime? ultima_conexion;
}
