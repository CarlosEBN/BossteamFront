import 'package:flutter/material.dart';
import 'api/client.dart';
import 'models/user.dart';
import 'services/user_service.dart';
import 'state/user_controller.dart';

void main() => runApp(const CRMApp());

class CRMApp extends StatelessWidget {
  const CRMApp({super.key});
  @override
  Widget build(BuildContext context) {
    final controller = UserController(UserService(ApiClient()));
    return MaterialApp(
      title: 'CRM Usuarios',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: HomeShell(controller: controller),
    );
  }
}

class HomeShell extends StatefulWidget {
  final UserController controller;
  const HomeShell({super.key, required this.controller});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.fetch().catchError((e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      UsersListPage(controller: widget.controller),
      UserFormPage(onSave: (u) async {
        try {
          await widget.controller.add(u);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Usuario creado')));
            setState(() => _index = 0);
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
          }
        }
      }),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('CRM • Usuarios'),
        actions: [
          IconButton(
            tooltip: 'Probar API',
            icon: const Icon(Icons.cloud_done),
            onPressed: () async {
              try {
                await widget.controller.fetch();
                if (mounted) {
                  final n = widget.controller.items.length;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('API OK. Usuarios: $n')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Fallo API: $e')),
                  );
                }
              }
            },
          ),
        ],
      ),
      body: pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Listado'),
          BottomNavigationBarItem(icon: Icon(Icons.add), label: 'Crear'),
        ],
      ),
      floatingActionButton: _index == 0
          ? FloatingActionButton.extended(
              onPressed: () => setState(() => _index = 1),
              icon: const Icon(Icons.add),
              label: const Text('Nuevo'),
            )
          : null,
    );
  }
}

class UsersListPage extends StatefulWidget {
  final UserController controller;
  const UsersListPage({super.key, required this.controller});
  @override
  State<UsersListPage> createState() => _UsersListPageState();
}

class _UsersListPageState extends State<UsersListPage> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChange);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() => setState(() {});

  @override
  Widget build(BuildContext context) {
    if (widget.controller.loading) return const Center(child: CircularProgressIndicator());
    final users = widget.controller.items;
    if (users.isEmpty) return const Center(child: Text('No hay usuarios'));
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: users.length,
      separatorBuilder: (_, __) => const Divider(),
      itemBuilder: (_, i) {
        final u = users[i];
        return ListTile(
          leading: CircleAvatar(child: Text(u.name.isNotEmpty ? u.name[0] : '?')),
          title: Text(u.name),
          subtitle: Text('${u.email} • ${u.role}'),
        );
      },
    );
  }
}

class UserFormPage extends StatefulWidget {
  final void Function(UserModel) onSave;
  const UserFormPage({super.key, required this.onSave});
  @override
  State<UserFormPage> createState() => _UserFormPageState();
}

class _UserFormPageState extends State<UserFormPage> {
  final _f = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _correo = TextEditingController();
  final _password = TextEditingController();
  String _rolUI = 'Vendedor'; // etiqueta para UI
  bool _obscure = true;

  String? _req(String? v) => (v == null || v.trim().isEmpty) ? 'Obligatorio' : null;
  String? _emailVal(String? v) {
    if (_req(v) != null) return 'Obligatorio';
    final ok = RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(v!.trim());
    return ok ? null : 'Correo inválido';
  }
  String? _passVal(String? v) {
    if (_req(v) != null) return 'Obligatorio';
    return (v!.length < 8 || v.length > 16) ? '8–16 caracteres' : null;
  }

  @override
  void dispose() {
    _nombre.dispose();
    _correo.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _f,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _nombre,
            maxLength: 30,
            decoration: const InputDecoration(labelText: 'Nombre'),
            validator: _req,
          ),
          TextFormField(
            controller: _correo,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Correo'),
            validator: _emailVal,
          ),
          DropdownButtonFormField<String>(
            value: _rolUI,
            decoration: const InputDecoration(labelText: 'Rol'),
            items: const [
              DropdownMenuItem(value: 'Vendedor', child: Text('Vendedor')),
              DropdownMenuItem(value: 'Administrador', child: Text('Administrador')),
            ],
            onChanged: (r) => setState(() => _rolUI = r ?? 'Vendedor'),
          ),
          TextFormField(
            controller: _password,
            obscureText: _obscure,
            decoration: InputDecoration(
              labelText: 'Contraseña (8–16)',
              suffixIcon: IconButton(
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
              ),
            ),
            validator: _passVal,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            icon: const Icon(Icons.check),
            label: const Text('Crear usuario'),
            onPressed: () {
              if (_f.currentState!.validate()) {
                // Mapear etiqueta UI -> enum del backend
                final roleEnum = _rolUI == 'Administrador' ? 'ADMIN' : 'VENDEDOR';
                widget.onSave(UserModel(
                  name: _nombre.text.trim(),
                  email: _correo.text.trim(),
                  role: roleEnum,
                  password: _password.text,
                ));
              }
            },
          ),
        ],
      ),
    );
  }
}
