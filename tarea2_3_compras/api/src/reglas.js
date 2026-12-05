// Reglas de negocio de los pedidos y textos de las notificaciones push.

// Orden en que avanza un pedido. No se puede saltar ni retroceder un estado.
const ESTADOS = ['registrado', 'en_preparacion', 'listo', 'entregado'];

const ETIQUETAS = {
  registrado: 'Registrado',
  en_preparacion: 'En preparación',
  listo: 'Listo',
  entregado: 'Entregado',
};

const MAX_POR_PRODUCTO = 5;

function siguienteEstado(estado) {
  const i = ESTADOS.indexOf(estado);
  return i >= 0 && i < ESTADOS.length - 1 ? ESTADOS[i + 1] : null;
}

// Devuelve un mensaje de error o null si el cambio es válido
function validarCambioEstado(actual, nuevo) {
  if (!ESTADOS.includes(nuevo)) {
    return `El estado debe ser uno de: ${ESTADOS.join(', ')}`;
  }
  if (actual === 'entregado') return 'El pedido ya fue entregado';
  if (nuevo !== siguienteEstado(actual)) {
    return `El pedido está "${ETIQUETAS[actual]}" y solo puede pasar a "${ETIQUETAS[siguienteEstado(actual)]}"`;
  }
  return null;
}

// Junta las cantidades de un mismo producto y valida cantidades y stock.
// Devuelve { error } o { lineas: [{ producto, cantidad }] }
function validarItems(items, productos) {
  if (!Array.isArray(items) || items.length === 0) {
    return { error: 'El pedido debe tener al menos un producto' };
  }

  const cantidades = new Map();
  for (const item of items) {
    const cantidad = item?.cantidad;
    if (!Number.isInteger(cantidad) || cantidad < 1) {
      return { error: 'La cantidad de cada producto debe ser un número entero mayor que 0' };
    }
    const id = Number(item.productoId);
    cantidades.set(id, (cantidades.get(id) ?? 0) + cantidad);
  }

  const lineas = [];
  for (const [id, cantidad] of cantidades) {
    const producto = productos.find((p) => p.id === id);
    if (!producto) return { error: `El producto ${id} no existe` };
    if (cantidad > MAX_POR_PRODUCTO) {
      return { error: `Solo se pueden comprar ${MAX_POR_PRODUCTO} unidades de ${producto.nombre}` };
    }
    if (producto.stock < cantidad) {
      return {
        error: producto.stock === 0
          ? `${producto.nombre} está agotado`
          : `Solo quedan ${producto.stock} unidades de ${producto.nombre}`,
      };
    }
    lineas.push({ producto, cantidad });
  }
  return { lineas };
}

const redondear = (valor) => Math.round(valor * 100) / 100;

const dinero = (valor) => `$${valor.toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`;

// Texto de la notificación que se envía en cada estado del pedido
function mensajeEstado(pedido) {
  const numero = `#${pedido.id}`;
  switch (pedido.estado) {
    case 'registrado':
      return {
        titulo: 'Compra confirmada',
        cuerpo: `Tu pedido ${numero} por ${dinero(pedido.total)} quedó registrado.`,
      };
    case 'en_preparacion':
      return {
        titulo: `Pedido ${numero} en preparación`,
        cuerpo: 'Estamos revisando y empacando tus productos.',
      };
    case 'listo':
      return {
        titulo: `Pedido ${numero} listo`,
        cuerpo: 'Tu pedido está empacado y sale a entrega en breve.',
      };
    case 'entregado':
      return {
        titulo: `Pedido ${numero} entregado`,
        cuerpo: 'Gracias por comprar en Voltio. Esperamos que lo disfrutes.',
      };
    default:
      return { titulo: `Pedido ${numero}`, cuerpo: 'Tu pedido cambió de estado.' };
  }
}

module.exports = {
  ESTADOS,
  ETIQUETAS,
  MAX_POR_PRODUCTO,
  siguienteEstado,
  validarCambioEstado,
  validarItems,
  mensajeEstado,
  redondear,
};
