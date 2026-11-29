import '../../data/model/producto.dart';
import 'helper.dart';

class ProductosService {
  static Future<int> registrar(Producto producto) async {
    final database = await Helper.database;
    return database.insert('productos', producto.toMap());
  }

  static Future<int> actualizar(Producto producto) async {
    final id = producto.id;
    if (id == null) throw ArgumentError('El producto debe tener un id.');

    final database = await Helper.database;
    return database.update(
      'productos',
      producto.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> eliminar(int id) async {
    final database = await Helper.database;
    return database.delete('productos', where: 'id = ?', whereArgs: [id]);
  }

  static Future<List<Producto>> listar() async {
    final database = await Helper.database;
    final filas = await database.rawQuery('''
      SELECT productos.id, productos.nombre, productos.precio,
             productos.stock, productos.proveedor_id,
             proveedores.nombre AS proveedor_nombre
      FROM productos
      INNER JOIN proveedores ON proveedores.id = productos.proveedor_id
      ORDER BY productos.nombre COLLATE NOCASE
    ''');
    return filas.map(Producto.fromMap).toList();
  }

  static Future<int> contar() async {
    final database = await Helper.database;
    final filas = await database.rawQuery(
      'SELECT COUNT(*) AS total FROM productos',
    );
    return (filas.first['total'] as num).toInt();
  }
}
