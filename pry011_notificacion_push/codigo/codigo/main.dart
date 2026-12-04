import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'viewmodels/auth_viewmodel.dart';
import 'services/notification_service.dart';
import 'routes/app_routes.dart';

void main() async {

  WidgetsFlutterBinding.ensureInitialized();

  await NotificationService.initialize();

  runApp(

    ChangeNotifierProvider(
      create: (_) => AuthViewModel(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {

  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(

      debugShowCheckedModeBanner: false,

      title: 'Mi App Universitaria',

      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),

      initialRoute: '/login',

      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}