const { test, beforeEach, afterEach } = require('node:test');
const assert = require('node:assert/strict');

const { crearApp } = require('../src/app');
const { dbEnMemoria } = require('../src/db');
const { generarSemilla, CLAVE_DEMO } = require('../src/semilla');
const { crearMensaje } = require('../src/push');

let servidor;
let url;
let db;
let enviados;
let fidsInvalidos;

// push falso: guarda lo que se habría enviado a Firebase
const pushFalso = {
  modo: 'prueba',
  async enviar(fids, contenido) {
    enviados.push({ fids, ...contenido });
    const invalidos = fids.filter((f) => fidsInvalidos.includes(f));
    return { modo: 'prueba', enviados: fids.length - invalidos.length, fallidos: invalidos.length, invalidos };
  },
};

beforeEach(async () => {
  enviados = [];
  fidsInvalidos = [];
  db = dbEnMemoria(generarSemilla(new Date('2026-12-04T12:00:00Z')));
  servidor = crearApp({ db, push: pushFalso }).listen(0);
  await new Promise((resolver) => servidor.once('listening', resolver));
  url = `http://localhost:${servidor.address().port}`;
});

afterEach(() => servidor.close());

const pedir = async (metodo, ruta, cuerpo, token) => {
  const respuesta = await fetch(url + ruta, {
    method: metodo,
    headers: {
      'Content-Type': 'application/json',
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    },
    body: cuerpo ? JSON.stringify(cuerpo) : undefined,
  });
  const texto = await respuesta.text();
  return { estado: respuesta.status, datos: texto ? JSON.parse(texto) : null };
};

const iniciarSesion = async (correo = 'ana@voltio.ec') => {
  const r = await pedir('POST', '/auth/login', { correo, clave: CLAVE_DEMO });
  return r.datos.token;
};

const producto = (id) => db.datos.productos.find((p) => p.id === id);

test('inicia sesión sin devolver la contraseña', async () => {
  const r = await pedir('POST', '/auth/login', { correo: 'ANA@voltio.ec ', clave: CLAVE_DEMO });
  assert.equal(r.estado, 200);
  assert.equal(r.datos.usuario.nombre, 'Ana Torres');
  assert.equal(r.datos.usuario.clave, undefined);
  assert.ok(r.datos.token.length > 20);
});

test('rechaza una contraseña incorrecta', async () => {
  const r = await pedir('POST', '/auth/login', { correo: 'ana@voltio.ec', clave: 'otra' });
  assert.equal(r.estado, 401);
  assert.match(r.datos.mensaje, /no son correctos/);
});

test('las rutas de pedidos exigen sesión', async () => {
  const r = await pedir('GET', '/pedidos');
  assert.equal(r.estado, 401);
});

test('filtra el catálogo por categoría y por texto', async () => {
  const audio = await pedir('GET', '/productos?categoria=audio');
  assert.ok(audio.datos.length > 0);
  assert.ok(audio.datos.every((p) => p.categoria === 'audio'));
  const busqueda = await pedir('GET', '/productos?q=macbook');
  assert.equal(busqueda.datos.length, 1);
});

test('confirma una compra, descuenta stock y envía la notificación', async () => {
  const token = await iniciarSesion();
  await pedir('POST', '/dispositivos', { fid: 'fid-del-celular-de-ana' }, token);
  const stockAntes = producto(1).stock;

  const r = await pedir('POST', '/pedidos', {
    items: [{ productoId: 1, cantidad: 1 }, { productoId: 13, cantidad: 2 }, { productoId: 1, cantidad: 1 }],
  }, token);

  assert.equal(r.estado, 201);
  assert.equal(r.datos.estado, 'registrado');
  assert.equal(r.datos.items.length, 2);
  assert.equal(r.datos.total, 999 * 2 + 49 * 2);
  assert.equal(r.datos.siguienteEstado, 'en_preparacion');
  assert.equal(producto(1).stock, stockAntes - 2);

  assert.equal(enviados.length, 1);
  assert.deepEqual(enviados[0].fids, ['fid-del-celular-de-ana']);
  assert.equal(enviados[0].titulo, 'Compra confirmada');
  assert.equal(enviados[0].datos.estado, 'registrado');
  assert.deepEqual(r.datos.notificacion, { modo: 'prueba', dispositivos: 1, enviados: 1 });
});

test('rechaza un pedido vacío o sin stock', async () => {
  const token = await iniciarSesion();
  const vacio = await pedir('POST', '/pedidos', { items: [] }, token);
  assert.equal(vacio.estado, 409);

  const agotado = await pedir('POST', '/pedidos', { items: [{ productoId: 18, cantidad: 1 }] }, token);
  assert.equal(agotado.estado, 409);
  assert.match(agotado.datos.mensaje, /agotado/);

  const excede = await pedir('POST', '/pedidos', { items: [{ productoId: 6, cantidad: 3 }] }, token);
  assert.match(excede.datos.mensaje, /Solo quedan 2/);
  assert.equal(enviados.length, 0);
});

test('el pedido avanza un estado a la vez y notifica cada cambio', async () => {
  const token = await iniciarSesion();
  await pedir('POST', '/dispositivos', { fid: 'fid-ana' }, token);
  const { datos: pedido } = await pedir('POST', '/pedidos', { items: [{ productoId: 4, cantidad: 1 }] }, token);

  const salto = await pedir('PATCH', `/admin/api/pedidos/${pedido.id}`, { estado: 'listo' });
  assert.equal(salto.estado, 409);
  assert.match(salto.datos.mensaje, /solo puede pasar a "En preparación"/);

  for (const estado of ['en_preparacion', 'listo', 'entregado']) {
    const r = await pedir('PATCH', `/admin/api/pedidos/${pedido.id}`, { estado });
    assert.equal(r.estado, 200);
    assert.equal(r.datos.estado, estado);
  }

  const final = await pedir('PATCH', `/admin/api/pedidos/${pedido.id}`, { estado: 'entregado' });
  assert.match(final.datos.mensaje, /ya fue entregado/);

  assert.deepEqual(
    enviados.map((e) => e.datos.estado),
    ['registrado', 'en_preparacion', 'listo', 'entregado'],
  );
  assert.equal(enviados[3].titulo, `Pedido #${pedido.id} entregado`);

  const detalle = await pedir('GET', `/pedidos/${pedido.id}`, null, token);
  assert.equal(detalle.datos.historial.length, 4);
  assert.equal(detalle.datos.siguienteEstado, null);
});

test('un usuario no ve los pedidos de otro', async () => {
  const token = await iniciarSesion('luis@voltio.ec');
  const lista = await pedir('GET', '/pedidos', null, token);
  assert.equal(lista.datos.length, 0);
  const ajeno = await pedir('GET', '/pedidos/1', null, token);
  assert.equal(ajeno.estado, 404);
});

test('un dispositivo pasa al último usuario que inició sesión', async () => {
  const ana = await iniciarSesion();
  const luis = await iniciarSesion('luis@voltio.ec');
  await pedir('POST', '/dispositivos', { fid: 'fid-compartido' }, ana);
  await pedir('POST', '/dispositivos', { fid: 'fid-compartido' }, luis);
  assert.deepEqual(db.datos.dispositivos.map((d) => d.usuarioId), [2]);
});

test('cerrar sesión elimina el dispositivo y el token', async () => {
  const token = await iniciarSesion();
  await pedir('POST', '/dispositivos', { fid: 'fid-ana' }, token);
  const r = await pedir('POST', '/auth/logout', { fid: 'fid-ana' }, token);
  assert.equal(r.estado, 204);
  assert.equal(db.datos.dispositivos.length, 0);
  assert.equal((await pedir('GET', '/auth/yo', null, token)).estado, 401);
});

test('olvida los dispositivos que Firebase ya no reconoce', async () => {
  const token = await iniciarSesion();
  await pedir('POST', '/dispositivos', { fid: 'fid-viejo' }, token);
  await pedir('POST', '/dispositivos', { fid: 'fid-nuevo' }, token);
  fidsInvalidos = ['fid-viejo'];

  const r = await pedir('POST', '/admin/api/notificaciones', { usuarioId: 1, titulo: 'Hola', cuerpo: 'Prueba' });
  assert.equal(r.estado, 201);
  assert.deepEqual(db.datos.dispositivos.map((d) => d.fid), ['fid-nuevo']);
});

test('el mensaje de FCM apunta a FIDs y usa el canal de pedidos', () => {
  const m = crearMensaje(['a'], { titulo: 'T', cuerpo: 'C', datos: { pedidoId: 3 } });
  assert.deepEqual(m.fids, ['a']);
  assert.equal(m.data.pedidoId, '3');
  assert.equal(m.android.notification.channelId, 'pedidos');
});
