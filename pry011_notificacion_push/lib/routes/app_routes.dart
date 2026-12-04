import 'package:flutter/material.dart';

import '../views/home_view.dart';
import '../views/login_view.dart';
import '../views/profile_view.dart';

class AppRoutes {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/login':
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const LoginView(),
        );
      case '/home':
        final username = settings.arguments;
        if (username is! String || username.trim().isEmpty) {
          return _errorRoute('La ruta /home requiere un usuario válido.');
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => HomeView(username: username),
        );
      case '/profile':
        final username = settings.arguments;
        if (username is! String || username.trim().isEmpty) {
          return _errorRoute('La ruta /profile requiere un usuario válido.');
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ProfileView(username: username),
        );
      default:
        return _errorRoute(
          'Ruta no encontrada: ${settings.name ?? '(sin nombre)'}',
        );
    }
  }

  static MaterialPageRoute<void> _errorRoute(String message) {
    return MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Error de navegación')),
        body: Center(child: Text(message)),
      ),
    );
  }
}
