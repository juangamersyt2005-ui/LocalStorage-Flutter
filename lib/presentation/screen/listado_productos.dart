import 'package:flutter/material.dart';

import '../../core/services/productos.dart';
import '../../data/model/producto.dart';
import '../../routes/rutas.dart';

class ListadoProductos extends StatefulWidget {
  const ListadoProductos({super.key});

  @override
  State<ListadoProductos> createState() => _ListadoProductosState();
}

class _ListadoProductosState extends State<ListadoProductos> {
  final _busqueda = TextEditingController();
  late Future<List<Producto>> _productos;

  @override
  void initState() {
    super.initState();
    _productos = ProductosService.listar();
  }

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  void _recargar() {
    setState(() {
      _productos = ProductosService.listar();
    });
  }

  Future<void> _formulario([Producto? producto]) async {
    final guardado = await Navigator.pushNamed<bool>(
      context,
      Rutas.formularioProducto,
      arguments: producto,
    );
    if (!mounted) return;
    if (guardado == true) {
      _recargar();
      _mensaje(producto == null ? 'Producto guardado.' : 'Cambios guardados.');
    }
  }

  Future<void> _eliminar(Producto producto) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: Text('¿Quieres eliminar "${producto.nombre}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmar != true) return;
    try {
      await ProductosService.eliminar(producto.id!);
      if (!mounted) return;
      _recargar();
      _mensaje('Producto eliminado.');
    } catch (_) {
      if (mounted) {
        _mensaje('No se pudo eliminar el producto.');
      }
    }
  }

  void _mensaje(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Productos')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _formulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo producto'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: TextField(
                  controller: _busqueda,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Buscar producto por nombre',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _busqueda.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Limpiar búsqueda',
                            onPressed: () {
                              _busqueda.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close),
                          ),
                  ),
                ),
              ),
              Expanded(
                child: FutureBuilder<List<Producto>>(
                  future: _productos,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return _EstadoLista(
                        icono: Icons.error_outline,
                        titulo: 'No se pudieron cargar los productos',
                        detalle:
                            'Revisa la base de datos e inténtalo de nuevo.',
                        onRetry: _recargar,
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final texto = _busqueda.text.trim().toLowerCase();
                    final lista = snapshot.data!
                        .where(
                          (producto) =>
                              producto.nombre.toLowerCase().contains(texto),
                        )
                        .toList();
                    if (snapshot.data!.isEmpty) {
                      return _EstadoLista(
                        icono: Icons.inventory_2_outlined,
                        titulo: 'Todavía no hay productos',
                        detalle: 'Agrega el primer producto para empezar a llevar el inventario.',
                        onRetry: null,
                      );
                    }
                    if (lista.isEmpty) {
                      return _EstadoLista(
                        icono: Icons.search_off_rounded,
                        titulo: 'No encontramos ese producto',
                        detalle: 'Prueba con otro nombre.',
                        onRetry: null,
                      );
                    }
                    return RefreshIndicator(
                      onRefresh: () async => _recargar(),
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
                        itemCount: lista.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final producto = lista[index];
                          return Card(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
                              child: Row(
                                children: [
                                  const CircleAvatar(
                                    backgroundColor: Color(0xFFE7F4F0),
                                    child: Icon(
                                      Icons.widgets_outlined,
                                      color: Color(0xFF147D72),
                                    ),
                                  ),
                                  const SizedBox(width: 13),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          producto.nombre,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          'Proveedor: ${producto.proveedorNombre ?? 'Sin nombre'}',
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          '\$${producto.precio.toStringAsFixed(2)}  ·  Stock: ${producto.stock}',
                                          style: const TextStyle(
                                            color: Color(0xFF52605B),
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    tooltip: 'Opciones del producto',
                                    onSelected: (opcion) {
                                      if (opcion == 'editar') {
                                        _formulario(producto);
                                      }
                                      if (opcion == 'eliminar') {
                                        _eliminar(producto);
                                      }
                                    },
                                    itemBuilder: (_) => const [
                                      PopupMenuItem(
                                        value: 'editar',
                                        child: Text('Editar'),
                                      ),
                                      PopupMenuItem(
                                        value: 'eliminar',
                                        child: Text('Eliminar'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EstadoLista extends StatelessWidget {
  const _EstadoLista({
    required this.icono,
    required this.titulo,
    required this.detalle,
    required this.onRetry,
  });

  final IconData icono;
  final String titulo;
  final String detalle;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 48, color: const Color(0xFF82908B)),
            const SizedBox(height: 14),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
            ),
            const SizedBox(height: 6),
            Text(
              detalle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF66736F)),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Intentar de nuevo'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
