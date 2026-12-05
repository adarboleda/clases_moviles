const path = require('node:path');
const express = require('express');
const cors = require('cors');

const reglas = require('./reglas');
const { verificarClave, crearToken } = require('./seguridad');
const { crearPushSimulado } = require('./push');

function crearApp({ db, push = crearPushSimulado(), ahora = () => new Date() }) {
  const app = express();
  app.use(cors());
  app.use(express.json());

  const publico = path.join(__dirname, '..', 'public');
  app.use('/productos', express.static(path.join(publico, 'productos')));
  app.use('/admin', express.static(path.join(publico, 'admin')));

  const datos = () => db.datos;
  const buscar = (lista, id) => lista.find((item) => item.id === Number(id));
  const siguienteId = (lista) => lista.reduce((max, item) => Math.max(max, item.id), 0) + 1;
  const responderError = (res, codigo, mensaje) => res.status(codigo).json({ mensaje });
  const fechaIso = () => ahora().toISOString();

  // nunca se devuelve el hash de la contraseña
  const usuarioPublico = ({ clave, ...usuario }) => usuario;

  const conEstado = (pedido) => ({
    ...pedido,
    etiquetaEstado: reglas.ETIQUETAS[pedido.estado],
    siguienteEstado: reglas.siguienteEstado(pedido.estado),
  });

  // ---------- Notificaciones push ----------

  // Envía la notificación a todos los dispositivos del usuario y guarda el registro
  async function notificar(usuarioId, { titulo, cuerpo, datos: extra = {} }) {
    const fids = datos().dispositivos.filter((d) => d.usuarioId === usuarioId).map((d) => d.fid);

    let resultado;
    try {
      resultado = await push.enviar(fids, { titulo, cuerpo, datos: extra });
    } catch (e) {
      console.error('Error al enviar la notificación push:', e.message);
      resultado = { modo: push.modo, enviados: 0, fallidos: fids.length, invalidos: [], error: e.message };
    }

    // se olvidan los dispositivos que FCM ya no reconoce
    if (resultado.invalidos.length > 0) {
      datos().dispositivos = datos().dispositivos.filter((d) => !resultado.invalidos.includes(d.fid));
    }

    const registro = {
      id: siguienteId(datos().notificaciones),
      usuarioId,
      titulo,
      cuerpo,
      pedidoId: extra.pedidoId ?? null,
      estado: extra.estado ?? null,
      fecha: fechaIso(),
      modo: resultado.modo,
      dispositivos: fids.length,
      enviados: resultado.enviados,
    };
    datos().notificaciones.push(registro);
    db.guardar();
    return { modo: resultado.modo, dispositivos: fids.length, enviados: resultado.enviados };
  }

  const notificarEstado = (pedido) =>
    notificar(pedido.usuarioId, {
      ...reglas.mensajeEstado(pedido),
      datos: { tipo: 'pedido', pedidoId: pedido.id, estado: pedido.estado },
    });

  // ---------- Sesión ----------

  function autenticar(req, res, next) {
    const [tipo, token] = (req.get('Authorization') ?? '').split(' ');
    const sesion = tipo === 'Bearer' && datos().sesiones.find((s) => s.token === token);
    const usuario = sesion && buscar(datos().usuarios, sesion.usuarioId);
    if (!usuario) return responderError(res, 401, 'La sesión no es válida. Inicia sesión otra vez.');
    req.usuario = usuario;
    req.token = token;
    next();
  }

  app.get('/', (req, res) => {
    res.json({
      nombre: 'API Voltio',
      push: push.modo,
      recursos: ['/auth/login', '/productos', '/categorias', '/pedidos', '/dispositivos', '/admin'],
    });
  });

  app.post('/auth/login', (req, res) => {
    const { correo, clave } = req.body ?? {};
    if (typeof correo !== 'string' || typeof clave !== 'string' || !correo.trim() || !clave) {
      return responderError(res, 400, 'Ingresa tu correo y tu contraseña');
    }
    const usuario = datos().usuarios.find((u) => u.correo === correo.trim().toLowerCase());
    if (!usuario || !verificarClave(clave, usuario.clave)) {
      return responderError(res, 401, 'El correo o la contraseña no son correctos');
    }

    const token = crearToken();
    datos().sesiones.push({ token, usuarioId: usuario.id, fecha: fechaIso() });
    db.guardar();
    res.json({ token, usuario: usuarioPublico(usuario) });
  });

  app.get('/auth/yo', autenticar, (req, res) => {
    res.json(usuarioPublico(req.usuario));
  });

  // Cierra la sesión y deja de enviar notificaciones al dispositivo indicado
  app.post('/auth/logout', autenticar, (req, res) => {
    const { fid } = req.body ?? {};
    datos().sesiones = datos().sesiones.filter((s) => s.token !== req.token);
    if (fid) datos().dispositivos = datos().dispositivos.filter((d) => d.fid !== fid);
    db.guardar();
    res.status(204).end();
  });

  // ---------- Catálogo ----------

  app.get('/categorias', (req, res) => {
    res.json(datos().categorias);
  });

  // ?categoria=audio y ?q=texto filtran la lista
  app.get('/productos', (req, res) => {
    let productos = datos().productos;
    if (req.query.categoria) {
      productos = productos.filter((p) => p.categoria === req.query.categoria);
    }
    if (req.query.q) {
      const q = String(req.query.q).toLowerCase();
      productos = productos.filter((p) => `${p.nombre} ${p.marca}`.toLowerCase().includes(q));
    }
    res.json(productos);
  });

  app.get('/productos/:id', (req, res) => {
    const producto = buscar(datos().productos, req.params.id);
    if (!producto) return responderError(res, 404, 'Producto no encontrado');
    res.json(producto);
  });

  // ---------- Dispositivos (FID de Firebase) ----------

  app.post('/dispositivos', autenticar, (req, res) => {
    const { fid, plataforma = 'android' } = req.body ?? {};
    if (typeof fid !== 'string' || !fid.trim()) {
      return responderError(res, 400, 'El identificador del dispositivo no es válido');
    }
    // un dispositivo pertenece solo al último usuario que inició sesión en él
    datos().dispositivos = datos().dispositivos.filter((d) => d.fid !== fid);
    const dispositivo = { fid: fid.trim(), usuarioId: req.usuario.id, plataforma, fecha: fechaIso() };
    datos().dispositivos.push(dispositivo);
    db.guardar();
    res.status(201).json(dispositivo);
  });

  app.delete('/dispositivos/:fid', autenticar, (req, res) => {
    datos().dispositivos = datos().dispositivos.filter(
      (d) => !(d.fid === req.params.fid && d.usuarioId === req.usuario.id),
    );
    db.guardar();
    res.status(204).end();
  });

  // ---------- Pedidos del usuario ----------

  app.get('/pedidos', autenticar, (req, res) => {
    const pedidos = datos()
      .pedidos.filter((p) => p.usuarioId === req.usuario.id)
      .sort((a, b) => b.fecha.localeCompare(a.fecha));
    res.json(pedidos.map(conEstado));
  });

  app.get('/pedidos/:id', autenticar, (req, res) => {
    const pedido = buscar(datos().pedidos, req.params.id);
    if (!pedido || pedido.usuarioId !== req.usuario.id) {
      return responderError(res, 404, 'Pedido no encontrado');
    }
    res.json(conEstado(pedido));
  });

  // Confirma la compra: valida stock, descuenta unidades y envía la notificación
  app.post('/pedidos', autenticar, async (req, res) => {
    const { items, direccion } = req.body ?? {};
    const { error, lineas } = reglas.validarItems(items, datos().productos);
    if (error) return responderError(res, 409, error);

    const fecha = fechaIso();
    const pedido = {
      id: siguienteId(datos().pedidos),
      usuarioId: req.usuario.id,
      items: lineas.map(({ producto, cantidad }) => ({
        productoId: producto.id,
        nombre: producto.nombre,
        imagen: producto.imagenes[0],
        precio: producto.precio,
        cantidad,
      })),
      total: reglas.redondear(lineas.reduce((s, l) => s + l.producto.precio * l.cantidad, 0)),
      direccion: typeof direccion === 'string' && direccion.trim() ? direccion.trim() : req.usuario.direccion,
      estado: 'registrado',
      fecha,
      historial: [{ estado: 'registrado', fecha }],
    };
    for (const { producto, cantidad } of lineas) producto.stock -= cantidad;
    datos().pedidos.push(pedido);
    db.guardar();

    const notificacion = await notificarEstado(pedido);
    res.status(201).json({ ...conEstado(pedido), notificacion });
  });

  // ---------- Administración de la tienda (panel en /admin) ----------

  app.get('/admin/api/resumen', (req, res) => {
    res.json({
      push: push.modo,
      proyecto: push.proyecto ?? null,
      dispositivos: datos().dispositivos.map((d) => ({
        ...d,
        usuario: buscar(datos().usuarios, d.usuarioId)?.nombre ?? '',
      })),
      usuarios: datos().usuarios.map(usuarioPublico),
    });
  });

  app.get('/admin/api/pedidos', (req, res) => {
    const pedidos = [...datos().pedidos].sort((a, b) => b.fecha.localeCompare(a.fecha));
    res.json(
      pedidos.map((p) => ({
        ...conEstado(p),
        cliente: buscar(datos().usuarios, p.usuarioId)?.nombre ?? '',
      })),
    );
  });

  // Actualiza el estado del pedido y envía la notificación push al cliente
  app.patch('/admin/api/pedidos/:id', async (req, res) => {
    const pedido = buscar(datos().pedidos, req.params.id);
    if (!pedido) return responderError(res, 404, 'Pedido no encontrado');

    const { estado } = req.body ?? {};
    const mensaje = reglas.validarCambioEstado(pedido.estado, estado);
    if (mensaje) return responderError(res, 409, mensaje);

    pedido.estado = estado;
    pedido.historial.push({ estado, fecha: fechaIso() });
    db.guardar();

    const notificacion = await notificarEstado(pedido);
    res.json({ ...conEstado(pedido), notificacion });
  });

  app.get('/admin/api/notificaciones', (req, res) => {
    res.json([...datos().notificaciones].reverse().slice(0, 30));
  });

  // Aviso libre a un cliente, por ejemplo una promoción
  app.post('/admin/api/notificaciones', async (req, res) => {
    const { usuarioId, titulo, cuerpo } = req.body ?? {};
    const usuario = buscar(datos().usuarios, usuarioId);
    if (!usuario) return responderError(res, 404, 'Cliente no encontrado');
    if (typeof titulo !== 'string' || !titulo.trim() || typeof cuerpo !== 'string' || !cuerpo.trim()) {
      return responderError(res, 400, 'Escribe el título y el mensaje del aviso');
    }
    const notificacion = await notificar(usuario.id, {
      titulo: titulo.trim(),
      cuerpo: cuerpo.trim(),
      datos: { tipo: 'aviso' },
    });
    res.status(201).json(notificacion);
  });

  // ---------- Errores ----------

  app.use((req, res) => responderError(res, 404, 'Ruta no encontrada'));

  // eslint-disable-next-line no-unused-vars
  app.use((err, req, res, next) => {
    if (err.type === 'entity.parse.failed') {
      return responderError(res, 400, 'El cuerpo de la petición no es un JSON válido');
    }
    console.error(err);
    responderError(res, 500, 'Error interno del servidor');
  });

  return app;
}

module.exports = { crearApp };
