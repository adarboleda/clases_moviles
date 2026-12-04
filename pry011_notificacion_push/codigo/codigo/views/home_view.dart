import 'package:flutter/material.dart';
import '../widgets/app_menu.dart';

class HomeView extends StatelessWidget {

  final String username;

  const HomeView({
    super.key,
    required this.username,
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text('Inicio'),
      ),

      drawer: AppMenu(username: username),

      body: Center(
        child: Text(
          'Bienvenido, $username',
          style: const TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}