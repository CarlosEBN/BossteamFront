class UserModel {
  final int? id;
  final String name;
  final String email;
  final String role;
  final String? password; // solo para crear/actualizar

  UserModel({this.id, required this.name, required this.email, required this.role, this.password});

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
        id: j['id'] as int?,
        name: j['name'] as String,
        email: j['email'] as String,
        role: j['role'] as String,
      );

  Map<String, dynamic> toJson() => {
        // Claves tal como las espera el backend:
        'name': name,
        'email': email,
        'role': role,            // 'ADMIN' o 'VENDEDOR'
        if (password != null) 'password': password,
      };
}