import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/reglas/reglas_compra.dart';
import '../../routes/app_routes.dart';
import '../theme/app_tema.dart';
import '../utils/sesion.dart';
import '../viewmodels/sesion_viewmodel.dart';
import '../widgets/marca.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formulario = GlobalKey<FormState>();
  final _correo = TextEditingController();
  final _clave = TextEditingController();
  bool _ocultarClave = true;

  @override
  void dispose() {
    _correo.dispose();
    _clave.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    FocusScope.of(context).unfocus();
    if (!_formulario.currentState!.validate()) return;
    final sesion = context.read<SesionViewModel>();
    final ok = await sesion.iniciarSesion(_correo.text, _clave.text);
    if (!ok || !mounted) return;
    prepararTienda(context);
    Navigator.pushReplacementNamed(context, AppRoutes.principal);
  }

  void _usarCuentaDePrueba() {
    _correo.text = 'ana@voltio.ec';
    _clave.text = 'voltio123';
    //los campos ya estan llenos: se quitan los errores anteriores
    _formulario.currentState?.validate();
    context.read<SesionViewModel>().limpiarError();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SesionViewModel>();
    final texto = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formulario,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: MarcaVoltio(tamano: 56),
                    ),
                    const SizedBox(height: 28),
                    Text('Inicia sesión', style: texto.displaySmall),
                    const SizedBox(height: 10),
                    Text(
                      'Compra tecnología y sigue cada pedido. Te avisamos '
                      'en el teléfono cuando cambie de estado.',
                      style: texto.bodyLarge?.copyWith(color: Paleta.gris),
                    ),
                    const SizedBox(height: 32),
                    TextFormField(
                      controller: _correo,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Correo',
                        prefixIcon: Icon(Icons.alternate_email),
                      ),
                      validator: (v) => ReglasCompra.validarCorreo(v ?? ''),
                      onChanged: (_) => vm.limpiarError(),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _clave,
                      obscureText: _ocultarClave,
                      autofillHints: const [AutofillHints.password],
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _entrar(),
                      decoration: InputDecoration(
                        labelText: 'Contraseña',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          tooltip: _ocultarClave
                              ? 'Mostrar contraseña'
                              : 'Ocultar contraseña',
                          icon: Icon(
                            _ocultarClave
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () =>
                              setState(() => _ocultarClave = !_ocultarClave),
                        ),
                      ),
                      validator: (v) => ReglasCompra.validarClave(v ?? ''),
                      onChanged: (_) => vm.limpiarError(),
                    ),
                    if (vm.error.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFBE9E5),
                          borderRadius: BorderRadius.circular(Radios.control),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: Paleta.error,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                vm.error,
                                style: const TextStyle(color: Paleta.error),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: vm.enviando ? null : _entrar,
                      child: vm.enviando
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Paleta.tinta,
                              ),
                            )
                          : const Text('Iniciar sesión'),
                    ),
                    const SizedBox(height: 28),
                    _CuentaDePrueba(alUsar: _usarCuentaDePrueba),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CuentaDePrueba extends StatelessWidget {
  final VoidCallback alUsar;

  const _CuentaDePrueba({required this.alUsar});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 8, 14),
      decoration: BoxDecoration(
        color: Paleta.niebla,
        borderRadius: BorderRadius.circular(Radios.mosaico),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cuenta de prueba',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 2),
                Text(
                  'ana@voltio.ec, contraseña voltio123',
                  style: TextStyle(fontSize: 13, color: Paleta.gris),
                ),
              ],
            ),
          ),
          TextButton(onPressed: alUsar, child: const Text('Usar')),
        ],
      ),
    );
  }
}
