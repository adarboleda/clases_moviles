import 'package:flutter/material.dart';

import '../models/user_model.dart';

class AuthViewModel extends ChangeNotifier {
  UserModel? user;
  String error = '';
  //validacion
  bool login(String username, String password) {
    if (username == 'estudiante' && password == '1234') {
      user = UserModel(username: username);
      error = '';
      notifyListeners();
      return true;
    }
    error = 'Usuario o contraseña incorrectos';
    notifyListeners();
    return false;
  }

  void logout() {
    user = null;
    error = '';
    notifyListeners();
  }
}
