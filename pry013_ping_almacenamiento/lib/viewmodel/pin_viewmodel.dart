import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/pin_model.dart';

class PinViewModel with ChangeNotifier {
  static const String _pinKey = 'user_pin';
  static const String _incorrectMessage = 'Pin incorrecto';

  PinModel _pinModel = PinModel.empty();

  //declarar variables
  String _enteredPin = '';
  String _message = '';
  bool _isCorrect = false;
  //Metodos de acceso
  String get enteredPin => _enteredPin;
  String get message => _message;
  bool get isCorrect => _isCorrect;
  bool get isIncorrect => _message == _incorrectMessage;
  int get pinLength => _enteredPin.length;
  // metodo cargar pin
  Future<void> loadPin() async {
    //llamar a shared preference
    final prefs = await SharedPreferences.getInstance();
    //guardar el pin
    String savedPin = prefs.getString(_pinKey) ?? '';
    //validacion
    if (savedPin.isEmpty) {
      savedPin = '1234';
      await prefs.setString(_pinKey, savedPin);
    }
    //notifylistener
    _pinModel = PinModel(pin: savedPin);
    notifyListeners();
  }

  static const String _defaultPin = '1234';
  static final RegExp _pinFormat = RegExp(r'^\d{4}$');

  //metodo para agregar numero
  void addNumber(String number) {
    if (_enteredPin.length >= 4) return;
    _enteredPin += number;
    _message = '';
    _isCorrect = false;
    if (_enteredPin.length == 4) _validatePin();
    notifyListeners();
  }

  //metodo para validar el pin
  void _validatePin() {
    _isCorrect = _enteredPin == _pinModel.pin;
    _message = _isCorrect ? 'Pin correcto' : _incorrectMessage;
    if (!_isCorrect) _enteredPin = ''; // permite reintentar
  }

  //metodo para eliminar un numero
  void deleteNumber() {
    if (_enteredPin.isEmpty) return;
    _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
    _message = '';
    _isCorrect = false;
    notifyListeners();
  }

  //metodo para cambiar el pin (pide el actual)
  Future<bool> changePin(String currentPin, String newPin) async {
    if (currentPin != _pinModel.pin) return _reject('PIN actual incorrecto');
    if (!_pinFormat.hasMatch(newPin)) {
      return _reject('El PIN debe tener 4 dígitos');
    }
    await _savePin(newPin, 'Pin cambiado correctamente');
    return true;
  }

  //metodo si olvidaron el pin: vuelve al PIN por defecto
  Future<void> forgotPin() =>
      _savePin(_defaultPin, 'PIN restablecido a $_defaultPin');

  bool _reject(String message) {
    _message = message;
    notifyListeners();
    return false;
  }

  Future<void> _savePin(String pin, String message) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pinKey, pin);
    _pinModel = PinModel(pin: pin);
    _enteredPin = '';
    _message = message;
    _isCorrect = false;
    notifyListeners();
  }
}
