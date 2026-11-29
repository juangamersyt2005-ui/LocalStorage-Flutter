import 'package:flutter/material.dart';

import '../../core/services/productos.dart';
import '../../core/services/proveedores.dart';
import '../../data/model/producto.dart';
import '../../data/model/proveedor.dart';
import '../../routes/rutas.dart';

class FormularioProducto extends StatefulWidget {
  const FormularioProducto({super.key, this.producto});

  final Producto? producto;

  @override
  State<FormularioProducto> createState() => _FormularioProductoState();
}

class _FormularioProductoState extends State<FormularioProducto> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _precio = TextEditingController();
  final _stock = TextEditingController();
  late Future<List<Proveedor>> _proveedores;
  int? _proveedorId;
  bool _guardando = false;

  bool get _editando => widget.producto != null;

  @override
  void initState() {
    super.initState();
    final producto = widget.producto;
    if (producto != null) {
      _nombre.text = producto.nombre;
      _precio.text = producto.precio.toString();
      _stock.text = producto.stock.toString();
      _proveedorId = producto.proveedorId;
    }
    _proveedores = ProveedoresService.listar();
  }

  @override
  void dispose() {
    _nombre.dispose();
    _precio.dispose();
    _stock.dispose();
    super.dispose();
  }

  Future<void> _crearProveedor() async {
    final id = await Navigator.pushNamed<int?>(
      context,
      Rutas.formularioProveedor,
    );
    if (!mounted) return;
    setState(() {
      _proveedores = ProveedoresService.listar();
      if (id != null) _proveedorId = id;
    });
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_proveedorId == null) {
      _mensaje('Selecciona un proveedor para el producto.');
      return;
    }

    setState(() => _guardando = true);
    final producto = Producto(
      id: widget.producto?.id,
      nombre: _nombre.text.trim(),
      precio: double.parse(_precio.text.trim().replaceAll(',', '.')),
      stock: int.parse(_stock.text.trim()),
      proveedorId: _proveedorId!,
    );

    try {
      if (_editando) {
        await ProductosService.actualizar(producto);
      } else {
        await ProductosService.registrar(producto);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        _mensaje('No se pudo guardar el producto. Inténtalo de nuevo.');
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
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
      appBar: AppBar(
        title: Text(_editando ? 'Editar producto' : 'Nuevo producto'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Información del producto',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                const Text('Completa los datos y elige quién lo suministra.'),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _nombre,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del producto',
                  ),
                  validator: (valor) => valor == null || valor.trim().isEmpty
                      ? 'Escribe el nombre del producto.'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _precio,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Precio unitario',
                    prefixText: r'$ ',
                  ),
                  validator: (valor) {
                    final numero = double.tryParse(
                      (valor ?? '').trim().replaceAll(',', '.'),
                    );
                    if (numero == null || !numero.isFinite) {
                      return 'Escribe un precio válido.';
                    }
                    if (numero < 0) {
                      return 'El precio no puede ser negativo.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _stock,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Cantidad disponible',
                  ),
                  validator: (valor) {
                    final numero = int.tryParse((valor ?? '').trim());
                    if (numero == null) {
                      return 'Escribe una cantidad entera.';
                    }
                    if (numero < 0) {
                      return 'La cantidad no puede ser negativa.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                FutureBuilder<List<Proveedor>>(
                  future: _proveedores,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Card(
                        child: ListTile(
                          leading: const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                          ),
                          title: const Text(
                            'No se pudo cargar la lista de proveedores.',
                          ),
                          trailing: IconButton(
                            tooltip: 'Volver a cargar',
                            onPressed: () {
                              setState(() {
                                _proveedores = ProveedoresService.listar();
                              });
                            },
                            icon: const Icon(Icons.refresh),
                          ),
                        ),
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    final lista = snapshot.data!;
                    if (lista.isEmpty) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Primero registra un proveedor para poder asociar el producto.',
                              ),
                              const SizedBox(height: 10),
                              OutlinedButton.icon(
                                onPressed: _crearProveedor,
                                icon: const Icon(Icons.add),
                                label: const Text('Registrar proveedor'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    final ids = lista.map((proveedor) => proveedor.id).toSet();
                    final proveedorSeleccionado = ids.contains(_proveedorId)
                        ? _proveedorId
                        : null;
                    return DropdownButtonFormField<int>(
                      initialValue: proveedorSeleccionado,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Proveedor'),
                      items: lista
                          .map(
                            (proveedor) => DropdownMenuItem<int>(
                              value: proveedor.id,
                              child: Text(
                                proveedor.nombre,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (id) => setState(() => _proveedorId = id),
                      validator: (id) =>
                          id == null ? 'Selecciona un proveedor.' : null,
                    );
                  },
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _guardando ? null : _guardar,
                  icon: _guardando
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check_rounded),
                  label: Text(_guardando ? 'Guardando…' : 'Guardar producto'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
