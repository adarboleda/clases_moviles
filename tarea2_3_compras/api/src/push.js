// Envío de notificaciones push con Firebase Cloud Messaging (FCM).
//
// La app registra cada dispositivo con su FID (Firebase Installation ID),
// que es el identificador que entrega firebase_messaging 17 con register().
// Para enviar se usa firebase-admin con la clave de una cuenta de servicio.
// Si la clave no existe, el servidor funciona en modo simulado: registra
// la notificación pero no la envía.

const fs = require('node:fs');

// Canal de Android que la app crea al iniciar (ver notificaciones_push.dart)
const CANAL_ANDROID = 'pedidos';

// Errores de FCM que indican que el dispositivo ya no existe
const ERRORES_DISPOSITIVO_INVALIDO = new Set([
  'messaging/installation-id-not-registered',
  'messaging/registration-token-not-registered',
  'messaging/invalid-argument',
]);

function crearMensaje(fids, { titulo, cuerpo, datos = {} }) {
  // FCM solo acepta textos en el bloque data
  const data = Object.fromEntries(
    Object.entries({ ...datos, titulo, cuerpo }).map(([k, v]) => [k, String(v)]),
  );
  return {
    fids,
    notification: { title: titulo, body: cuerpo },
    data,
    android: {
      priority: 'high',
      notification: { channelId: CANAL_ANDROID, icon: 'ic_notificacion', color: '#B7D433' },
    },
  };
}

function crearPushFirebase(rutaCredenciales) {
  if (!fs.existsSync(rutaCredenciales)) return null;

  const { initializeApp, cert } = require('firebase-admin/app');
  const { getMessaging } = require('firebase-admin/messaging');
  const credenciales = JSON.parse(fs.readFileSync(rutaCredenciales, 'utf8'));
  const app = initializeApp({ credential: cert(credenciales) });
  const messaging = getMessaging(app);

  return {
    modo: 'firebase',
    proyecto: credenciales.project_id,
    async enviar(fids, contenido) {
      if (fids.length === 0) return { modo: 'firebase', enviados: 0, fallidos: 0, invalidos: [] };

      const respuesta = await messaging.sendEachForMulticast(crearMensaje(fids, contenido));
      const invalidos = [];
      respuesta.responses.forEach((r, i) => {
        if (r.success) return;
        console.warn(`FCM no pudo enviar a ${fids[i].slice(0, 12)}…: ${r.error?.code} ${r.error?.message}`);
        if (ERRORES_DISPOSITIVO_INVALIDO.has(r.error?.code)) invalidos.push(fids[i]);
      });
      return {
        modo: 'firebase',
        enviados: respuesta.successCount,
        fallidos: respuesta.failureCount,
        invalidos,
      };
    },
  };
}

function crearPushSimulado() {
  return {
    modo: 'simulado',
    async enviar(fids, { titulo, cuerpo }) {
      console.log(`[push simulado] a ${fids.length} dispositivo(s): ${titulo} - ${cuerpo}`);
      return { modo: 'simulado', enviados: 0, fallidos: 0, invalidos: [] };
    },
  };
}

module.exports = { crearPushFirebase, crearPushSimulado, crearMensaje, CANAL_ANDROID };
