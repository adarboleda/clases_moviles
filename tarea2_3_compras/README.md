# Voltio: tienda con menús contextuales y notificaciones push

Aplicación Flutter para comprar artículos de tecnología. El usuario inicia sesión, revisa el catálogo, registra un pedido y recibe notificaciones push (Firebase Cloud Messaging) cuando confirma la compra y cada vez que el pedido cambia de estado: registrado, en preparación, listo y entregado. Las notificaciones recibidas se pueden ver en la pestaña **Avisos**.

Usa Provider, MVVM y Clean Architecture, rutas nombradas y una API REST propia hecha con Node.js y Express (carpeta `api/`). Usa el mismo proyecto de Firebase que `pry012_notificaciones_push` (`appnotipush-94cf3`).

## Menús contextuales

| Dónde | Cómo se abre | Opciones |
|---|---|---|
| Producto (catálogo e inicio) | Mantener presionado (o clic derecho) | Ver detalle, Agregar al carrito, Agregar o quitar de favoritos, Más de la categoría |
| Producto en el carrito | Mantener presionado | Ver producto, Agregar uno más, Quitar uno, Quitar del carrito (con Deshacer) |
| Pedido | Mantener presionado | Ver seguimiento, Volver a comprar, Copiar número de pedido, Actualizar estado |
| Aviso (notificación) | Mantener presionado | Ver pedido, Marcar como leído o no leído, Eliminar aviso (con Deshacer) |
| Catálogo, carrito, avisos, detalle | Botón "···" | Favoritos y filtros; seleccionar, quitar o vaciar; marcar todos o borrar todos |

El widget reutilizable está en `lib/presentation/widgets/menu_contextual.dart`.

## Puesta en marcha

### 1. Configurar Firebase (una sola vez)

1. Inicia sesión en Firebase: `firebase login`
2. Registra la app en el proyecto de pry012 (no se crea un proyecto nuevo). Esto genera `lib/firebase_options.dart`, `android/app/google-services.json` y `firebase.json`:

   ```bash
   flutterfire configure --project=appnotipush-94cf3 --platforms=android --android-package-name=com.example.tarea2_3_compras --yes
   ```

3. Descarga la clave del servidor: en la consola de Firebase, abre **Configuración del proyecto**, luego **Cuentas de servicio** y **Generar nueva clave privada**. Guarda el archivo como `api/serviceAccountKey.json`. No se sube al repositorio.

### 2. Iniciar la API

```bash
cd api
npm install
npm start
```

La consola muestra si las notificaciones están en modo **Firebase** o **simulado** (sin la clave), y las direcciones para el emulador y los celulares. Para volver a los datos iniciales ejecuta `npm run reset`. Las pruebas de la API se ejecutan con `npm test`.

### 3. Ejecutar la app

| Dónde | Comando |
|---|---|
| Emulador Android | `flutter run` (usa `http://10.0.2.2:3000`) |
| Celular físico | `flutter run --dart-define=API_URL=http://IP_DE_TU_PC:3000` |
| APK | `flutter build apk --release --dart-define=API_URL=http://IP_DE_TU_PC:3000` |

Cuenta de prueba: `ana@voltio.ec`, contraseña `voltio123` (también existe `luis@voltio.ec`).

El emulador debe tener **Google Play** para recibir notificaciones push.

### 4. Probar las notificaciones

1. Inicia sesión en la app y acepta el permiso de notificaciones.
2. Agrega productos al carrito y toca **Confirmar compra**. Llega la notificación "Compra confirmada".
3. Abre el panel de la tienda en la PC: `http://localhost:3000/admin`. Cada botón **Pasar a…** cambia el estado del pedido y envía la notificación al teléfono.
4. Con la app abierta, la pista del pedido avanza sola. Con la app cerrada, Android muestra la notificación; al tocarla se abre el pedido.
5. Desde el panel también se puede enviar un aviso libre a un cliente.

## Estructura

```
lib/
├── core/            Dirección de la API
├── domain/          Entidades, reglas de compra, contratos de repositorios y casos de uso
├── data/            API REST, FCM y notificaciones locales, almacenamiento en el dispositivo
├── presentation/    ViewModels (Provider), vistas, widgets (menú contextual, pista del pedido) y tema
├── routes/          Rutas nombradas y sus argumentos
└── main.dart        Inyección de dependencias y MaterialApp
api/
├── src/             Servidor Express, reglas, envío push (firebase-admin) y datos iniciales
├── public/admin     Panel de la tienda
├── public/productos Imágenes de los productos (DummyJSON)
└── test/            Pruebas de la API
```

## Endpoints de la API

| Método | Ruta | Descripción |
|---|---|---|
| POST | `/auth/login` | Inicia sesión y devuelve un token |
| GET | `/auth/yo` | Usuario de la sesión |
| POST | `/auth/logout` | Cierra la sesión y olvida el dispositivo |
| GET | `/categorias` | Categorías |
| GET | `/productos?categoria=&q=` | Catálogo |
| POST | `/dispositivos` | Registra el FID de Firebase del teléfono |
| GET | `/pedidos` | Pedidos del usuario |
| GET | `/pedidos/:id` | Un pedido con su historial |
| POST | `/pedidos` | Registra la compra, descuenta stock y envía "Compra confirmada" |
| PATCH | `/admin/api/pedidos/:id` | `{"estado": "en_preparacion"}` avanza el pedido y envía la notificación |
| POST | `/admin/api/notificaciones` | Envía un aviso libre a un cliente |

Las rutas de usuario piden la cabecera `Authorization: Bearer <token>`.

## Reglas de negocio

- El pedido debe tener al menos un producto y no puede superar el stock disponible.
- Máximo 5 unidades de cada producto por compra.
- Al confirmar la compra se descuenta el stock.
- El pedido avanza un estado a la vez: no se puede saltar ni retroceder.
- Un dispositivo recibe solo las notificaciones del último usuario que inició sesión en él.

Las imágenes de los productos provienen de [DummyJSON](https://dummyjson.com).
