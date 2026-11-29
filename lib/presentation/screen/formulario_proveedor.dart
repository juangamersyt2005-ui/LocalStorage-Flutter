import 'package:flutter/material.dart';

import '../../core/services/proveedores.dart';
import '../../data/model/proveedor.dart';

class FormularioProveedor extends StatefulWidget {
  const FormularioProveedor({super.key, this.proveedor});

  final Proveedor? proveedor;

  @override
  State<FormularioProveedor> createState() => _FormularioProveedorState();
}

class _FormularioProveedorState extends State<FormularioProveedor> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _telefono = TextEditingController();
  final _correo = TextEditingController();
  bool _guardando = false;

  bool get _editando => widget.proveedor != null;

  @override
  void initState() {
    super.initState();
    final proveedor = widget.proveedor;
    if (proveedor != null) {
      _nombre.text = proveedor.nombre;
      _telefono.text = proveedor.telefono ?? '';
      _correo.text = proveedor.correo ?? '';
    }
  }

  @override
  void dispose() {
    _nombre.dispose();
    _telefono.dispose();
    _correo.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);
    final correo = _correo.text.trim();
    final proveedor = Proveedor(
      id: widget.proveedor?.id,
      nombre: _nombre.text.trim(),
      telefono: _telefono.text.trim().isEmpty ? null : _telefono.text.trim(),
      correo: correo.isEmpty ? null : correo,
    );

    try {
      late final int id;
      if (_editando) {
        await ProveedoresService.actualizar(proveedor);
        id = proveedor.id!;
      } else {
        id = await ProveedoresService.registrar(proveedor);
      }
      if (mounted) Navigator.pop(context, id);
    } catch (_) {
      if (mounted) {
        _mensaje('No se pudo guardar el proveedor. Inténtalo de nuevo.');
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
        title: Text(_editando ? 'Editar proveedor' : 'Nuevo proveedor'),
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
                  'Datos de contacto',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                const Text('El teléfono y el correo son opcionales.'),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _nombre,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nombre o razón social',
                  ),
                  validator: (valor) => valor == null || valor.trim().isEmpty
                      ? 'Escribe el nombre del proveedor.'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _telefono,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Teléfono'),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _correo,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico',
                  ),
                  validator: (valor) {
                    final correo = (valor ?? '').trim();
                    if (correo.isEmpty) {
                      return null;
                    }
                    final valido = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                        .hasMatch(correo);
                    return valido
                        ? null
                        : 'Escribe un correo con formato válido.';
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
                  label: Text(_guardando ? 'Guardando…' : 'Guardar proveedor'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
