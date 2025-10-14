import 'dart:convert';
import 'package:http/http.dart' as http;

/// Cambia la BASE_URL por la de tu EC2.
/// - Con dominio/https: https://api.tu-dominio.com
/// - Con IP:           http://<IP-EC2>:8080
class ApiClient {
  final String baseUrl ;
  ApiClient([String? override])
      : baseUrl = override ??
            const String.fromEnvironment('BASE_URL', defaultValue: 'http://ec2-18-188-128-204.us-east-2.compute.amazonaws.com:8089');

  Uri _u(String path, [Map<String, String>? q]) =>
      Uri.parse('$baseUrl$path').replace(queryParameters: q);

  Future<http.Response> get(String path, {Map<String, String>? query}) {
    return http.get(_u(path, query), headers: {'Accept': 'application/json'});
  }

  Future<http.Response> post(String path, {Object? body}) {
    return http.post(
      _u(path),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode(body),
    );
  }
}
