import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class Helper {
  Helper._();

  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;

    final carpeta = await getDatabasesPath();
    final ruta = join(carpeta, 'inventario.db');
    _database = await openDatabase(
      ruta,
      version: 1,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (database, version) async {
        await database.execute('''
          CREATE TABLE proveedores (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre TEXT NOT NULL,
            telefono TEXT,
            correo TEXT
          )
        ''');
        await database.execute('''
          CREATE TABLE productos (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre TEXT NOT NULL,
            precio REAL NOT NULL,
            stock INTEGER NOT NULL,
            proveedor_id INTEGER NOT NULL,
            FOREIGN KEY (proveedor_id) REFERENCES proveedores(id)
              ON UPDATE CASCADE ON DELETE RESTRICT
          )
        ''');
        await database.execute(
          'CREATE INDEX idx_productos_proveedor ON productos(proveedor_id)',
        );
      },
    );
    return _database!;
  }
}
