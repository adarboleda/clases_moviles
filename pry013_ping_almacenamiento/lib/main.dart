import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'view/pin_view.dart';
import 'viewmodel/pin_viewmodel.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      // loadPin() lee el PIN guardado (o crea 1234 la primera vez).
      create: (_) => PinViewModel()..loadPin(),
      child: MaterialApp(
        title: 'PIN App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const PinView(),
      ),
    );
  }
}
