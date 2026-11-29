import 'package:flutter/material.dart';

import '../data/model/producto.dart';
import '../data/model/proveedor.dart';
import '../presentation/screen/formulario_producto.dart';
import '../presentation/screen/formulario_proveedor.dart';
import '../presentation/screen/listado_productos.dart';
import '../presentation/screen/listado_proveedores.dart';
import '../presentation/screen/principal.dart';

class Rutas {
  static const principal = '/';
  static const productos = '/productos';
  static const proveedores = '/proveedores';
  static const formularioProducto = '/producto/formulario';
  static const formularioProveedor = '/proveedor/formulario';

  static Route<dynamic> generar(RouteSettings settings) {
    switch (settings.name) {
      case principal:
        return MaterialPageRoute<void>(builder: (_) => const Principal());
      case productos:
        return MaterialPageRoute<void>(
          builder: (_) => const ListadoProductos(),
        );
      case proveedores:
        return MaterialPageRoute<void>(
          builder: (_) => const ListadoProveedores(),
        );
      case formularioProducto:
        final producto = settings.arguments as Producto?;
        return MaterialPageRoute<bool>(
          builder: (_) => FormularioProducto(producto: producto),
        );
      case formularioProveedor:
        final proveedor = settings.arguments as Proveedor?;
        return MaterialPageRoute<int?>(
          builder: (_) => FormularioProveedor(proveedor: proveedor),
        );
      default:
        return MaterialPageRoute<void>(
          builder: (_) => const Scaffold(
            body: Center(child: Text('No se encontró esta pantalla.')),
          ),
        );
    }
  }
}
