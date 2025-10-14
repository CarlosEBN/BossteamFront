import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/user_service.dart';

class UserController extends ChangeNotifier {
  final UserService _svc;
  UserController(this._svc);

  List<UserModel> items = [];
  bool loading = false;

  Future<void> fetch() async {
    loading = true; notifyListeners();
    try {
      items = await _svc.list();
    } finally {
      loading = false; notifyListeners();
    }
  }

  Future<void> add(UserModel u) async {
    final created = await _svc.create(u);
    items = [...items, created];
    notifyListeners();
  }
}
