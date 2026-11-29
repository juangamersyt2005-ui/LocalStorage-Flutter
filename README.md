# LocalStorage Flutter

Aplicación sencilla para registrar productos y proveedores en una base de datos SQLite local.

## Instalar dependencias

Desde la carpeta del proyecto, ejecuta:

```bash
flutter pub get
```

SQLite viene integrado mediante los paquetes de Flutter; no se necesita instalar un servidor ni crear una base de datos aparte.

## Ejecutar

```bash
flutter run
```

La app usa `sqflite` en Android e iOS. Para ejecutar el proyecto en Windows o Linux también configura `sqflite_common_ffi`.

## Base de datos

El archivo `inventario.db` se crea en el dispositivo cuando se abre la aplicación por primera vez.

- `proveedores`: `id`, `nombre`, `telefono`, `correo`.
- `productos`: `id`, `nombre`, `precio`, `stock`, `proveedor_id`.
- Un proveedor puede tener varios productos. La clave foránea está activa y evita borrar un proveedor que todavía tenga productos.
- El listado de productos usa `INNER JOIN` para mostrar el nombre del proveedor.

Los datos de ejemplo se agregan desde los formularios de la aplicación.
