import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_styles.dart';
import '../core/widgets/custom_app_bar.dart';
import '../core/widgets/custom_button.dart';
import '../core/widgets/custom_card.dart';
import '../core/widgets/custom_elevated_button.dart';
import '../core/widgets/custom_icon.dart';
import '../core/widgets/custom_text.dart';
import '../core/widgets/custom_text_field.dart';
import '../viewmodel/pin_viewmodel.dart';
import 'home.dart';

class PinView extends StatelessWidget {
  const PinView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Acceso con PIN'),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            spacing: 16,
            children: [
              const _PinCard(),
              const _Keypad(),
              CustomElevatedButton(
                text: 'Cambiar PIN',
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => const _ChangePinDialog(),
                ),
              ),
              CustomElevatedButton(
                text: 'Olvidé mi PIN',
                onPressed: () => context.read<PinViewModel>().forgotPin(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Card con el candado, los 4 puntos del PIN y el mensaje.
class _PinCard extends StatelessWidget {
  const _PinCard();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<PinViewModel>();
    final color = viewModel.isIncorrect ? AppColors.error : AppColors.primary;
    return CustomCard(
      child: Column(
        spacing: 12,
        children: [
          CustomIcon(icon: Icons.lock, size: 64, color: color),
          const CustomText(text: 'Ingrese su PIN', style: AppStyles.title),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 12,
            children: List.generate(
              4,
              (index) => CustomIcon(
                icon: index < viewModel.pinLength
                    ? Icons.circle
                    : Icons.circle_outlined,
                size: 20,
              ),
            ),
          ),
          CustomText(
            text: viewModel.message,
            textAlign: TextAlign.center,
            style: AppStyles.subtitle.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

/// Teclado numérico: dígitos del 0 al 9 y borrar.
class _Keypad extends StatelessWidget {
  const _Keypad();

  static const String _delete = '⌫';
  static const List<List<String>> _rows = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['', '0', _delete],
  ];

  void _onKey(BuildContext context, String key) {
    final viewModel = context.read<PinViewModel>();
    if (key == _delete) return viewModel.deleteNumber();
    viewModel.addNumber(key);
    if (!viewModel.isCorrect) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(builder: (_) => const HomePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 12,
      children: [
        for (final row in _rows)
          Row(
            spacing: 12,
            children: [
              for (final key in row)
                Expanded(
                  child: key.isEmpty
                      ? const SizedBox()
                      : CustomButton(
                          text: key,
                          onPressed: () => _onKey(context, key),
                        ),
                ),
            ],
          ),
      ],
    );
  }
}

class _ChangePinDialog extends StatefulWidget {
  const _ChangePinDialog();

  @override
  State<_ChangePinDialog> createState() => _ChangePinDialogState();
}

class _ChangePinDialogState extends State<_ChangePinDialog> {
  final _currentPin = TextEditingController();
  final _newPin = TextEditingController();

  @override
  void dispose() {
    _currentPin.dispose();
    _newPin.dispose();
    super.dispose();
  }

  /// El resultado (éxito o error) se ve en el mensaje de la pantalla.
  Future<void> _save() async {
    final viewModel = context.read<PinViewModel>();
    final navigator = Navigator.of(context);
    await viewModel.changePin(_currentPin.text, _newPin.text);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const CustomText(text: 'Cambiar PIN', style: AppStyles.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          CustomTextField(
            label: 'PIN actual',
            controller: _currentPin,
            keyboardType: TextInputType.number,
            obscureText: true,
          ),
          CustomTextField(
            label: 'PIN nuevo (4 dígitos)',
            controller: _newPin,
            keyboardType: TextInputType.number,
            obscureText: true,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        TextButton(onPressed: _save, child: const Text('Guardar')),
      ],
    );
  }
}
