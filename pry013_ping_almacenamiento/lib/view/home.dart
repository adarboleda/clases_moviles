import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_styles.dart';
import '../core/widgets/custom_app_bar.dart';
import '../core/widgets/custom_card.dart';
import '../core/widgets/custom_icon.dart';
import '../core/widgets/custom_text.dart';

//poner un etiqueta que diga bienenido, dentro del card tener por ejemplo el tema de los iconos, tambien otra caja que diga pin correcto

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: CustomAppBar(title: 'Inicio'),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Etiqueta de bienvenida
            CustomText(text: 'Bienvenido', style: AppStyles.title),
            SizedBox(height: 20),
            // Card con iconos
            CustomCard(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 24,
                children: [
                  CustomIcon(icon: Icons.lock, size: 48),
                  CustomIcon(icon: Icons.person, size: 48),
                  CustomIcon(icon: Icons.settings, size: 48),
                ],
              ),
            ),
            SizedBox(height: 20),
            // Caja de PIN correcto
            CustomCard(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  CustomIcon(
                    icon: Icons.check_circle,
                    color: AppColors.secondary,
                  ),
                  CustomText(text: 'Pin correcto', style: AppStyles.subtitle),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
