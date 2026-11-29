import '../../data/model/proveedor.dart';
import 'helper.dart';

class ProveedorConProductosException implements Exception {
  const ProveedorConProductosException();
}

class ProveedoresService {
  static Future<int> registrar(Proveedor proveedor) async {
    final database = await Helper.database;
    return database.insert('proveedores', proveedor.toMap());
  }

  static Future<int> actualizar(Proveedor proveedor) async {
    final id = proveedor.id;
    if (id == null) throw ArgumentError('El proveedor debe tener un id.');

    final database = await Helper.database;
    return database.update(
      'proveedores',
      proveedor.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<void> eliminar(int id) async {
    final database = await Helper.database;
    await database.transaction((transaccion) async {
      final relacionados = await transaccion.query(
        'productos',
        columns: ['id'],
        where: 'proveedor_id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (relacionados.isNotEmpty) {
        throw const ProveedorConProductosException();
      }
      await transaccion.delete('proveedores', where: 'id = ?', whereArgs: [id]);
    });
  }

  static Future<List<Proveedor>> listar() async {
    final database = await Helper.database;
    final filas = await database.query(
      'proveedores',
      orderBy: 'nombre COLLATE NOCASE',
    );
    return filas.map(Proveedor.fromMap).toList();
  }

  static Future<int> contar() async {
    final database = await Helper.database;
    final filas = await database.rawQuery(
      'SELECT COUNT(*) AS total FROM proveedores',
    );
    return (filas.first['total'] as num).toInt();
  }
}
