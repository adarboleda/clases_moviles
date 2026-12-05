const _meses = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];

//$1,899.00
String dinero(double valor) {
  final partes = valor.toStringAsFixed(2).split('.');
  final entero = partes[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return '\$$entero.${partes[1]}';
}

String _dosDigitos(int n) => n.toString().padLeft(2, '0');

String hora(DateTime fecha) =>
    '${_dosDigitos(fecha.hour)}:${_dosDigitos(fecha.minute)}';

//4 dic, 16:40
String fechaCorta(DateTime fecha) =>
    '${fecha.day} ${_meses[fecha.month - 1]}, ${hora(fecha)}';

//4 de diciembre
String fechaLarga(DateTime fecha) {
  const nombres = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];
  return '${fecha.day} de ${nombres[fecha.month - 1]}';
}

//hace 5 min, ayer, 2 dic
String haceCuanto(DateTime fecha, DateTime ahora) {
  final diferencia = ahora.difference(fecha);
  if (diferencia.inMinutes < 1) return 'Ahora';
  if (diferencia.inMinutes < 60) return 'Hace ${diferencia.inMinutes} min';
  final hoy = DateTime(ahora.year, ahora.month, ahora.day);
  final dia = DateTime(fecha.year, fecha.month, fecha.day);
  final dias = hoy.difference(dia).inDays;
  if (dias == 0) return 'Hoy, ${hora(fecha)}';
  if (dias == 1) return 'Ayer, ${hora(fecha)}';
  return fechaCorta(fecha);
}

String unidades(int n) => n == 1 ? '1 producto' : '$n productos';
