// Datos iniciales de la tienda. Las imágenes están en public/productos
// y provienen de DummyJSON (https://dummyjson.com), un catálogo de prueba.

const { hashClave } = require('./seguridad');

const CATEGORIAS = [
  { id: 'telefonos', nombre: 'Teléfonos', icono: 'telefono' },
  { id: 'laptops', nombre: 'Laptops', icono: 'laptop' },
  { id: 'tablets', nombre: 'Tablets', icono: 'tablet' },
  { id: 'audio', nombre: 'Audio', icono: 'audio' },
  { id: 'accesorios', nombre: 'Accesorios', icono: 'reloj' },
];

const imagenes = (carpeta, cantidad) =>
  Array.from({ length: cantidad }, (_, i) => `/productos/${carpeta}/${i + 1}.webp`);

// [nombre, marca, categoría, precio, precio anterior, stock, calificación, reseñas, carpeta, n.º imágenes, descripción]
const PRODUCTOS = [
  ['iPhone 13 Pro, azul sierra', 'Apple', 'telefonos', 999, 1099, 6, 4.8, 212, 'iphone-13-pro', 3,
    'Pantalla Super Retina XDR de 6,1 pulgadas a 120 Hz, chip A15 Bionic y triple cámara de 12 MP con modo macro. 128 GB de almacenamiento.'],
  ['Samsung Galaxy S10, negro prisma', 'Samsung', 'telefonos', 549, null, 4, 4.5, 167, 'samsung-galaxy-s10', 3,
    'Pantalla Dynamic AMOLED de 6,1 pulgadas, lector de huellas ultrasónico y carga inalámbrica reversible para compartir batería.'],
  ['Oppo F19 Pro+ 5G', 'Oppo', 'telefonos', 379, 399, 8, 4.3, 88, 'oppo-f19-pro-plus', 3,
    'Conectividad 5G, cámara principal de 48 MP y carga rápida de 50 W que llena la batería en unos 48 minutos.'],
  ['Realme XT', 'Realme', 'telefonos', 289, null, 10, 4.2, 64, 'realme-xt', 3,
    'Cámara cuádruple de 64 MP, pantalla Super AMOLED de 6,4 pulgadas y batería de 4000 mAh para todo el día.'],
  ['MacBook Pro 14", gris espacial', 'Apple', 'laptops', 1899, 1999, 3, 4.9, 141, 'apple-macbook-pro-14-inch-space-grey', 3,
    'Chip M1 Pro con CPU de 8 núcleos, pantalla Liquid Retina XDR, 16 GB de memoria unificada y SSD de 512 GB.'],
  ['Asus Zenbook Pro Duo', 'Asus', 'laptops', 1749, null, 2, 4.6, 52, 'asus-zenbook-pro-dual-screen-laptop', 3,
    'Dos pantallas: OLED 4K de 15,6 pulgadas y ScreenPad Plus táctil para paletas, líneas de tiempo y ventanas extra.'],
  ['Huawei MateBook X Pro', 'Huawei', 'laptops', 1299, 1399, 5, 4.5, 73, 'huawei-matebook-x-pro', 3,
    'Pantalla táctil 3K de 13,9 pulgadas casi sin bordes, cuerpo de aluminio de 1,33 kg y batería de hasta 13 horas.'],
  ['Dell XPS 13 9300', 'Dell', 'laptops', 1399, null, 4, 4.7, 98, 'new-dell-xps-13-9300-laptop', 3,
    'Intel Core i7 de 10.ª generación, pantalla InfinityEdge de 13,4 pulgadas y teclado retroiluminado de recorrido amplio.'],
  ['iPad mini, blanco estelar', 'Apple', 'tablets', 499, null, 7, 4.8, 120, 'ipad-mini-2021-starlight', 4,
    'Pantalla Liquid Retina de 8,3 pulgadas, chip A15 Bionic, USB-C y compatibilidad con Apple Pencil de 2.ª generación.'],
  ['Galaxy Tab S8+, grafito', 'Samsung', 'tablets', 579, 599, 5, 4.6, 76, 'samsung-galaxy-tab-s8-plus-grey', 4,
    'Pantalla Super AMOLED de 12,4 pulgadas a 120 Hz con S Pen incluido. Ideal para tomar apuntes y dibujar.'],
  ['AirPods (3.ª generación)', 'Apple', 'audio', 129, null, 15, 4.7, 310, 'apple-airpods', 3,
    'Audio espacial con seguimiento dinámico de la cabeza, resistencia al agua IPX4 y estuche con carga MagSafe.'],
  ['AirPods Max, plata', 'Apple', 'audio', 529, 549, 3, 4.6, 95, 'apple-airpods-max-silver', 1,
    'Audífonos de diadema con cancelación activa de ruido, modo ambiente y 20 horas de batería.'],
  ['Beats Flex inalámbricos', 'Beats', 'audio', 49, null, 20, 4.3, 140, 'beats-flex-wireless-earphones', 1,
    'Audífonos con cable de nuca flexible, puntas magnéticas que pausan la música y 12 horas de reproducción.'],
  ['HomePod mini, gris', 'Apple', 'audio', 99, null, 9, 4.5, 60, 'apple-homepod-mini-cosmic-grey', 1,
    'Parlante inteligente con sonido de 360 grados, Siri integrada y control de accesorios del hogar.'],
  ['Amazon Echo Plus', 'Amazon', 'audio', 89, 99, 6, 4.2, 45, 'amazon-echo-plus', 1,
    'Parlante con Alexa, hub de hogar inteligente integrado y sonido Dolby para llenar una habitación.'],
  ['Apple Watch Series 4, dorado', 'Apple', 'accesorios', 299, null, 5, 4.6, 130, 'apple-watch-series-4-gold', 3,
    'Caja de aluminio de 40 mm, electrocardiograma, detección de caídas y correa loop deportiva.'],
  ['Batería MagSafe', 'Apple', 'accesorios', 99, null, 12, 4.4, 58, 'apple-magsafe-battery-pack', 2,
    'Se adhiere con imanes a la parte trasera del iPhone y lo carga sin cables mientras lo usas.'],
  ['Base de carga inalámbrica', 'Apple', 'accesorios', 69, null, 0, 4.1, 22, 'apple-airpower-wireless-charger', 1,
    'Carga a la vez el teléfono, el reloj y los audífonos en una sola base delgada.'],
];

const USUARIOS = [
  ['Ana Torres', 'ana@voltio.ec', 'Av. Amazonas N24-03, Quito'],
  ['Luis Pérez', 'luis@voltio.ec', 'Calle Larga 7-45, Cuenca'],
];

// Contraseña de todos los usuarios de prueba
const CLAVE_DEMO = 'voltio123';

function haceDias(ahora, dias, horas = 0) {
  return new Date(ahora.getTime() - (dias * 24 + horas) * 3600 * 1000).toISOString();
}

function generarSemilla(ahora = new Date()) {
  const productos = PRODUCTOS.map(
    ([nombre, marca, categoria, precio, precioAnterior, stock, calificacion, resenas, carpeta, n, descripcion], i) => ({
      id: i + 1,
      nombre,
      marca,
      categoria,
      precio,
      precioAnterior,
      stock,
      calificacion,
      resenas,
      descripcion,
      imagenes: imagenes(carpeta, n),
    }),
  );

  const usuarios = USUARIOS.map(([nombre, correo, direccion], i) => ({
    id: i + 1,
    nombre,
    correo,
    direccion,
    clave: hashClave(CLAVE_DEMO),
  }));

  const linea = (productoId, cantidad) => {
    const p = productos[productoId - 1];
    return {
      productoId,
      nombre: p.nombre,
      imagen: p.imagenes[0],
      precio: p.precio,
      cantidad,
    };
  };

  // Ana ya tiene un pedido entregado y otro en preparación
  const pedidos = [
    {
      id: 1,
      usuarioId: 1,
      items: [linea(11, 1), linea(17, 1)],
      total: 228,
      direccion: usuarios[0].direccion,
      estado: 'entregado',
      fecha: haceDias(ahora, 9),
      historial: [
        { estado: 'registrado', fecha: haceDias(ahora, 9) },
        { estado: 'en_preparacion', fecha: haceDias(ahora, 9, -2) },
        { estado: 'listo', fecha: haceDias(ahora, 8) },
        { estado: 'entregado', fecha: haceDias(ahora, 7) },
      ],
    },
    {
      id: 2,
      usuarioId: 1,
      items: [linea(9, 1)],
      total: 499,
      direccion: usuarios[0].direccion,
      estado: 'en_preparacion',
      fecha: haceDias(ahora, 1),
      historial: [
        { estado: 'registrado', fecha: haceDias(ahora, 1) },
        { estado: 'en_preparacion', fecha: haceDias(ahora, 0, 20) },
      ],
    },
  ];

  return {
    categorias: CATEGORIAS,
    productos,
    usuarios,
    pedidos,
    sesiones: [],
    dispositivos: [],
    notificaciones: [],
  };
}

module.exports = { generarSemilla, CLAVE_DEMO };
