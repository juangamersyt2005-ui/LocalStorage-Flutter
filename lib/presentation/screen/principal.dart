import 'package:flutter/material.dart';

import '../../core/services/productos.dart';
import '../../core/services/proveedores.dart';
import '../../routes/rutas.dart';

class Principal extends StatefulWidget {
  const Principal({super.key});

  @override
  State<Principal> createState() => _PrincipalState();
}

class _PrincipalState extends State<Principal> {
  late Future<List<int>> _totales;

  @override
  void initState() {
    super.initState();
    _cargarTotales();
  }

  void _cargarTotales() {
    _totales = Future.wait([
      ProductosService.contar(),
      ProveedoresService.contar(),
    ]);
  }

  Future<void> _abrirSeccion(String ruta) async {
    await Navigator.pushNamed(context, ruta);
    if (mounted) setState(_cargarTotales);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'LocalStorage Flutter',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: () => setState(_cargarTotales),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF147D72),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white24,
                      child: Icon(
                        Icons.inventory_2_outlined,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Control sencillo para tu negocio',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Inventario al día',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 23,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              const Text(
                'Resumen',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              FutureBuilder<List<int>>(
                future: _totales,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Card(
                      child: ListTile(
                        leading: const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                        ),
                        title: const Text('No se pudo leer la base de datos'),
                        trailing: IconButton(
                          tooltip: 'Intentar de nuevo',
                          onPressed: () => setState(_cargarTotales),
                          icon: const Icon(Icons.refresh),
                        ),
                      ),
                    );
                  }
                  final totales = snapshot.data ?? const [0, 0];
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final ancho = (constraints.maxWidth - 12) / 2;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          _TarjetaResumen(
                            ancho: ancho,
                            titulo: 'Productos',
                            total: snapshot.hasData ? totales[0] : null,
                            icono: Icons.widgets_outlined,
                            color: const Color(0xFFE7F4F0),
                          ),
                          _TarjetaResumen(
                            ancho: ancho,
                            titulo: 'Proveedores',
                            total: snapshot.hasData ? totales[1] : null,
                            icono: Icons.storefront_outlined,
                            color: const Color(0xFFEEF0FA),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 26),
              const Text(
                '¿Qué quieres hacer?',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              _AccesoSeccion(
                icono: Icons.inventory_2_outlined,
                titulo: 'Ver productos',
                detalle: 'Consulta existencias y administra el catálogo',
                onTap: () => _abrirSeccion(Rutas.productos),
              ),
              const SizedBox(height: 12),
              _AccesoSeccion(
                icono: Icons.people_outline_rounded,
                titulo: 'Ver proveedores',
                detalle: 'Guarda y actualiza los datos de contacto',
                onTap: () => _abrirSeccion(Rutas.proveedores),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TarjetaResumen extends StatelessWidget {
  const _TarjetaResumen({
    required this.ancho,
    required this.titulo,
    required this.total,
    required this.icono,
    required this.color,
  });

  final double ancho;
  final String titulo;
  final int? total;
  final IconData icono;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: ancho,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color,
                child: Icon(icono, color: const Color(0xFF147D72)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(
                        color: Color(0xFF66736F),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      total?.toString() ?? '…',
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccesoSeccion extends StatelessWidget {
  const _AccesoSeccion({
    required this.icono,
    required this.titulo,
    required this.detalle,
    required this.onTap,
  });

  final IconData icono;
  final String titulo;
  final String detalle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE7F4F0),
          child: Icon(icono, color: const Color(0xFF147D72)),
        ),
        title: Text(
          titulo,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(detalle),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 17),
        onTap: onTap,
      ),
    );
  }
}
