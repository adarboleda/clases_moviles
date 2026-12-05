import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../routes/app_routes.dart';
import '../theme/app_tema.dart';
import '../utils/sesion.dart';
import '../viewmodels/sesion_viewmodel.dart';
import '../widgets/marca.dart';

//comprueba si hay una sesion guardada y decide a donde ir
class ArranqueView extends StatefulWidget {
  const ArranqueView({super.key});

  @override
  State<ArranqueView> createState() => _ArranqueViewState();
}

class _ArranqueViewState extends State<ArranqueView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _decidir());
  }

  Future<void> _decidir() async {
    final sesion = context.read<SesionViewModel>();
    await sesion.comprobar();
    if (!mounted) return;
    if (sesion.estado == EstadoSesion.activa) {
      prepararTienda(context);
      Navigator.pushReplacementNamed(context, AppRoutes.principal);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Paleta.papel,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MarcaVoltio(tamano: 72),
            SizedBox(height: 16),
            Text(
              'voltio',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w700,
                letterSpacing: -1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
