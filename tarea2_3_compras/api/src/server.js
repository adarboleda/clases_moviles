const os = require('node:os');
const path = require('node:path');

const { crearApp } = require('./app');
const { abrirDb } = require('./db');
const { crearPushFirebase, crearPushSimulado } = require('./push');

const PUERTO = Number(process.env.PORT) || 3000;
const RUTA_CLAVE = process.env.FIREBASE_CREDENCIALES
  ?? path.join(__dirname, '..', 'serviceAccountKey.json');

const db = abrirDb(path.join(__dirname, '..', 'data', 'db.json'));
const push = crearPushFirebase(RUTA_CLAVE) ?? crearPushSimulado();

// 0.0.0.0 permite conexiones desde el emulador y desde celulares en la misma red
crearApp({ db, push }).listen(PUERTO, '0.0.0.0', () => {
  console.log(`API Voltio escuchando en el puerto ${PUERTO}`);
  if (push.modo === 'firebase') {
    console.log(`  Notificaciones push: Firebase (${push.proyecto})`);
  } else {
    console.log('  Notificaciones push: SIMULADAS. Falta api/serviceAccountKey.json (ver README).');
  }
  console.log(`  Panel de la tienda: http://localhost:${PUERTO}/admin`);
  console.log(`  Emulador Android:   http://10.0.2.2:${PUERTO}`);
  for (const interfaces of Object.values(os.networkInterfaces())) {
    for (const red of interfaces ?? []) {
      if (red.family === 'IPv4' && !red.internal) {
        console.log(`  Celular (Wi-Fi):    http://${red.address}:${PUERTO}`);
      }
    }
  }
});
