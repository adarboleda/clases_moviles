import 'package:shared_preferences/shared_preferences.dart';

//guarda textos en el dispositivo. Las pruebas usan una version en memoria
abstract class AlmacenLocal {
  Future<String?> leer(String clave);

  Future<void> escribir(String clave, String valor);

  Future<void> borrar(String clave);
}

//SharedPreferencesAsync no usa cache, asi lee lo que escribio
//el manejador de mensajes en segundo plano (otro isolate)
class AlmacenPreferencias implements AlmacenLocal {
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  @override
  Future<String?> leer(String clave) => _prefs.getString(clave);

  @override
  Future<void> escribir(String clave, String valor) =>
      _prefs.setString(clave, valor);

  @override
  Future<void> borrar(String clave) => _prefs.remove(clave);
}
