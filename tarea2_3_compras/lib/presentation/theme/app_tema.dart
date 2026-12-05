import 'package:flutter/material.dart';

import '../../domain/entities/pedido.dart';

//paleta de Voltio
class Paleta {
  static const papel = Color(0xFFFFFFFF);
  static const niebla = Color(0xFFF0F1EC);
  static const nieblaOscura = Color(0xFFE3E5DD);
  static const tinta = Color(0xFF1B1D1F);
  static const gris = Color(0xFF7D8279);
  static const lima = Color(0xFFC8EE3C);
  static const limaProfunda = Color(0xFFB7D433);
  static const menta = Color(0xFFA7DCCF);
  static const ambar = Color(0xFFF3C969);
  static const error = Color(0xFFC2412D);

  static Color deEstado(EstadoPedido estado) => switch (estado) {
    EstadoPedido.registrado => nieblaOscura,
    EstadoPedido.enPreparacion => ambar,
    EstadoPedido.listo => menta,
    EstadoPedido.entregado => lima,
  };
}

//radios: cada nivel de la jerarquia tiene el suyo
class Radios {
  static const hoja = 28.0;
  static const tarjeta = 22.0;
  static const mosaico = 18.0;
  static const control = 14.0;
}

class AppTema {
  static const _fuente = 'Onest';

  //escala tipografica: 12, 13, 15, 17, 20, 26, 34
  static const _texto = TextTheme(
    displaySmall: TextStyle(
      fontSize: 34,
      height: 1.1,
      fontWeight: FontWeight.w700,
      letterSpacing: -1,
    ),
    headlineSmall: TextStyle(
      fontSize: 26,
      height: 1.15,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.6,
    ),
    titleLarge: TextStyle(
      fontSize: 20,
      height: 1.2,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
    ),
    titleMedium: TextStyle(
      fontSize: 17,
      height: 1.25,
      fontWeight: FontWeight.w600,
    ),
    titleSmall: TextStyle(
      fontSize: 15,
      height: 1.3,
      fontWeight: FontWeight.w600,
    ),
    bodyLarge: TextStyle(fontSize: 15, height: 1.5),
    bodyMedium: TextStyle(fontSize: 13, height: 1.45),
    bodySmall: TextStyle(fontSize: 12, height: 1.4, color: Paleta.gris),
    labelLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
    labelMedium: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
  );

  static ThemeData get tema {
    final esquema =
        ColorScheme.fromSeed(
          seedColor: Paleta.lima,
          brightness: Brightness.light,
        ).copyWith(
          primary: Paleta.tinta,
          onPrimary: Paleta.papel,
          secondary: Paleta.lima,
          onSecondary: Paleta.tinta,
          surface: Paleta.papel,
          onSurface: Paleta.tinta,
          surfaceContainerHighest: Paleta.niebla,
          error: Paleta.error,
        );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: esquema,
      fontFamily: _fuente,
      textTheme: _texto.apply(
        bodyColor: Paleta.tinta,
        displayColor: Paleta.tinta,
        fontFamily: _fuente,
      ),
      scaffoldBackgroundColor: Paleta.papel,
      splashFactory: InkSparkle.splashFactory,
    );

    final botonForma = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Radios.control),
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: Paleta.papel,
        foregroundColor: Paleta.tinta,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: _fuente,
          fontSize: 26,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
          color: Paleta.tinta,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: Paleta.lima,
          foregroundColor: Paleta.tinta,
          disabledBackgroundColor: Paleta.niebla,
          disabledForegroundColor: Paleta.gris,
          minimumSize: const Size.fromHeight(56),
          shape: botonForma,
          textStyle: const TextStyle(
            fontFamily: _fuente,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Paleta.tinta,
          minimumSize: const Size.fromHeight(52),
          side: const BorderSide(color: Paleta.nieblaOscura, width: 1.5),
          shape: botonForma,
          textStyle: const TextStyle(
            fontFamily: _fuente,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: Paleta.tinta,
          textStyle: const TextStyle(
            fontFamily: _fuente,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Paleta.niebla,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        hintStyle: const TextStyle(color: Paleta.gris),
        labelStyle: const TextStyle(color: Paleta.gris),
        floatingLabelStyle: const TextStyle(color: Paleta.tinta),
        prefixIconColor: Paleta.gris,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radios.control),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radios.control),
          borderSide: const BorderSide(color: Paleta.tinta, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radios.control),
          borderSide: const BorderSide(color: Paleta.error, width: 1.5),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: Paleta.papel,
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        shadowColor: const Color(0x401B1D1F),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radios.mosaico),
        ),
        textStyle: const TextStyle(
          fontFamily: _fuente,
          fontSize: 15,
          color: Paleta.tinta,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Paleta.papel,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(Radios.hoja),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Paleta.papel,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radios.tarjeta),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Paleta.tinta,
        contentTextStyle: const TextStyle(
          fontFamily: _fuente,
          fontSize: 14,
          color: Paleta.papel,
        ),
        actionTextColor: Paleta.lima,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radios.control),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (estados) => estados.contains(WidgetState.selected)
              ? Paleta.menta
              : Colors.transparent,
        ),
        checkColor: const WidgetStatePropertyAll(Paleta.tinta),
        side: const BorderSide(color: Paleta.nieblaOscura, width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Paleta.papel,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Paleta.lima,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (estados) => TextStyle(
            fontFamily: _fuente,
            fontSize: 12,
            fontWeight: estados.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
            color: estados.contains(WidgetState.selected)
                ? Paleta.tinta
                : Paleta.gris,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (estados) => IconThemeData(
            color: estados.contains(WidgetState.selected)
                ? Paleta.tinta
                : Paleta.gris,
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: Paleta.niebla,
        thickness: 1.5,
        space: 1,
      ),
    );
  }
}
