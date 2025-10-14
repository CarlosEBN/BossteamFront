import 'dart:convert';
import 'package:http/http.dart' as http;
import '../api/client.dart';
import '../models/user.dart';

class UserService {
  final ApiClient _api;
  UserService(this._api);

  Future<List<UserModel>> list() async {
    final http.Response r = await _api.get('/api/users/listarusuarios');
    if (r.statusCode != 200) {
      throw Exception('Error al listar usuarios (${r.statusCode})');
    }
    final List data = jsonDecode(r.body) as List;
    return data
        .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<UserModel> create(UserModel u) async {
    final r = await _api.post('/api/users/crearusuario', body: u.toJson());
    if (r.statusCode == 201) {
      return UserModel.fromJson(jsonDecode(r.body) as Map<String, dynamic>);
    }
    final body = r.body;
    print(
      'POST /api/users/crearusuario -> ${r.statusCode}\n$body',
    ); // mira "errors"
    if (r.statusCode == 409)
      throw Exception('Este correo ya está asignado a otro usuario.');
    try {
      final msg =
          (jsonDecode(body) as Map<String, dynamic>)['message'] ??
          'Error creando usuario';
      throw Exception(msg.toString());
    } catch (_) {
      throw Exception('Error creando usuario (${r.statusCode}): $body');
    }
  }
}
