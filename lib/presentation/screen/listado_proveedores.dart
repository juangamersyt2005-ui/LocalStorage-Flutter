import 'package:flutter/material.dart';

import '../../core/services/proveedores.dart';
import '../../data/model/proveedor.dart';
import '../../routes/rutas.dart';

class ListadoProveedores extends StatefulWidget {
  const ListadoProveedores({super.key});

  @override
  State<ListadoProveedores> createState() => _ListadoProveedoresState();
}

class _ListadoProveedoresState extends State<ListadoProveedores> {
  late Future<List<Proveedor>> _proveedores;

  @override
  void initState() {
    super.initState();
    _proveedores = ProveedoresService.listar();
  }

  void _recargar() {
    setState(() {
      _proveedores = ProveedoresService.listar();
    });
  }

  Future<void> _formulario([Proveedor? proveedor]) async {
    final id = await Navigator.pushNamed<int?>(
      context,
      Rutas.formularioProveedor,
      arguments: proveedor,
    );
    if (!mounted) return;
    if (id != null) {
      _recargar();
      _mensaje(
        proveedor == null ? 'Proveedor guardado.' : 'Cambios guardados.',
      );
    }
  }

  Future<void> _eliminar(Proveedor proveedor) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar proveedor'),
        content: Text('¿Quieres eliminar a "${proveedor.nombre}"?'),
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
      await ProveedoresService.eliminar(proveedor.id!);
      if (!mounted) return;
      _recargar();
      _mensaje('Proveedor eliminado.');
    } on ProveedorConProductosException {
      if (mounted) {
        _mensaje(
          'No se puede eliminar este proveedor porque tiene productos asociados.',
        );
      }
    } catch (_) {
      if (mounted) {
        _mensaje('No se pudo eliminar el proveedor. Inténtalo de nuevo.');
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
      appBar: AppBar(title: const Text('Proveedores')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _formulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo proveedor'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: FutureBuilder<List<Proveedor>>(
            future: _proveedores,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return _EstadoProveedores(
                  titulo: 'No se pudieron cargar los proveedores',
                  detalle: 'Revisa la base de datos e inténtalo de nuevo.',
                  icono: Icons.error_outline,
                  onRetry: _recargar,
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final lista = snapshot.data!;
              if (lista.isEmpty) {
                return _EstadoProveedores(
                  titulo: 'Todavía no hay proveedores',
                  detalle: 'Registra el primero para poder agregar productos al inventario.',
                  icono: Icons.storefront_outlined,
                );
              }
              return RefreshIndicator(
                onRefresh: () async => _recargar(),
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
                  itemCount: lista.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final proveedor = lista[index];
                    final contacto = [
                      if (proveedor.telefono?.isNotEmpty == true)
                        proveedor.telefono!,
                      if (proveedor.correo?.isNotEmpty == true)
                        proveedor.correo!,
                    ].join(' · ');
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
                        child: Row(
                          children: [
                            const CircleAvatar(
                              backgroundColor: Color(0xFFEEF0FA),
                              child: Icon(
                                Icons.storefront_outlined,
                                color: Color(0xFF5864A5),
                              ),
                            ),
                            const SizedBox(width: 13),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    proveedor.nombre,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    contacto.isEmpty
                                        ? 'Sin datos de contacto'
                                        : contacto,
                                    style: const TextStyle(
                                      color: Color(0xFF52605B),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              tooltip: 'Opciones del proveedor',
                              onSelected: (opcion) {
                                if (opcion == 'editar') {
                                  _formulario(proveedor);
                                }
                                if (opcion == 'eliminar') {
                                  _eliminar(proveedor);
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
      ),
    );
  }
}

class _EstadoProveedores extends StatelessWidget {
  const _EstadoProveedores({
    required this.titulo,
    required this.detalle,
    required this.icono,
    this.onRetry,
  });

  final String titulo;
  final String detalle;
  final IconData icono;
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
