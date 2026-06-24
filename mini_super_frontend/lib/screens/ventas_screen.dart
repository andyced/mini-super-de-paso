import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import '../core/api_client.dart';
import '../services/clientes_service.dart';
import '../services/productos_service.dart';
import '../services/turnos_service.dart';
import '../services/ventas_service.dart';

class VentasScreen extends StatefulWidget {
  const VentasScreen({super.key});

  @override
  State<VentasScreen> createState() => _VentasScreenState();
}

class _VentasScreenState extends State<VentasScreen> {
  final VentasService ventasService = VentasService();
  final ProductosService productosService = ProductosService();
  final ClientesService clientesService = ClientesService();
  final TurnosService turnosService = TurnosService();
  final ApiClient api = ApiClient();

  final TextEditingController rtnController = TextEditingController();

  bool cargando = true;
  bool guardando = false;

  List<dynamic> ventas = [];
  List<dynamic> productos = [];
  List<dynamic> clientes = [];
  List<dynamic> turnos = [];
  List<Map<String, dynamic>> carrito = [];

  dynamic clienteSeleccionado;
  dynamic productoSeleccionado;
  dynamic turnoSeleccionado;

  int cantidad = 1;
  int metodoPago = 1;

  final List<String> motivosAnulacion = [
    'Error en la digitación',
    'Cliente desistió',
    'Producto incorrecto',
    'Cobro duplicado',
    'Factura emitida por error',
    'Error en precios',
    'Error en cantidades',
    'Solicitud del cliente',
    'Otro',
  ];

  @override
  void initState() {
    super.initState();
    cargarDatos();
  }

  @override
  void dispose() {
    rtnController.dispose();
    super.dispose();
  }

void volverDashboard() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const DashboardScreen()),
      (route) => false,
    );
  }

  Future<void> cargarDatos() async {
    setState(() => cargando = true);

    try {
      final ventasData = await ventasService.listarVentas();
      final productosData = await productosService.listarProductos();
      final clientesData = await clientesService.listarClientes();
      final turnosData = await turnosService.listarTurnos();

      setState(() {
        ventas = ventasData;
        productos = productosData;
        clientes = clientesData;
        turnos = turnosData;

        clienteSeleccionado = clientes.isNotEmpty ? clientes.first : null;
        productoSeleccionado = productos.isNotEmpty ? productos.first : null;

        final abiertos = turnos.where((t) {
          return (t['estado'] ?? '').toString().toLowerCase() == 'abierto';
        }).toList();

        turnoSeleccionado = abiertos.isNotEmpty
            ? abiertos.first
            : (turnos.isNotEmpty ? turnos.first : null);
      });
    } catch (e) {
      mostrarMensaje('Error al cargar datos: $e', error: true);
    } finally {
      if (mounted) setState(() => cargando = false);
    }
  }

  int convertirInt(dynamic valor) {
    if (valor == null) return 0;
    if (valor is int) return valor;
    if (valor is num) return valor.toInt();
    return int.tryParse(valor.toString()) ?? 0;
  }

  double convertirDouble(dynamic valor) {
    if (valor == null) return 0;
    if (valor is num) return valor.toDouble();
    return double.tryParse(valor.toString()) ?? 0;
  }

  String texto(dynamic valor) {
    if (valor == null) return '-';
    return valor.toString();
  }

  String dinero(dynamic valor) {
    return 'L. ${convertirDouble(valor).toStringAsFixed(2)}';
  }

  void mostrarMensaje(String mensaje, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: error ? Colors.red.shade600 : Colors.green.shade600,
      ),
    );
  }

  void agregarProductoAlCarrito() {
    if (productoSeleccionado == null) {
      mostrarMensaje('Seleccione un producto.', error: true);
      return;
    }

    if (cantidad <= 0) {
      mostrarMensaje('La cantidad debe ser mayor a cero.', error: true);
      return;
    }

    final idProducto = convertirInt(productoSeleccionado['id_producto']);

    final index = carrito.indexWhere(
      (item) => convertirInt(item['id_producto']) == idProducto,
    );

    setState(() {
      if (index >= 0) {
        carrito[index]['cantidad'] =
            convertirInt(carrito[index]['cantidad']) + cantidad;
      } else {
        carrito.add({
          'id_producto': idProducto,
          'nombre': productoSeleccionado['nombre'],
          'precio_venta': productoSeleccionado['precio_venta'],
          'cantidad': cantidad,
        });
      }

      cantidad = 1;
    });
  }

  void eliminarProductoDelCarrito(int index) {
    setState(() {
      carrito.removeAt(index);
    });
  }

  double totalCarrito() {
    return carrito.fold<double>(0, (sum, item) {
      return sum +
          (convertirDouble(item['precio_venta']) *
              convertirInt(item['cantidad']));
    });
  }

  Future<void> registrarVenta() async {
    if (clienteSeleccionado == null || turnoSeleccionado == null) {
      mostrarMensaje('Seleccione cliente y turno.', error: true);
      return;
    }

    if (carrito.isEmpty) {
      mostrarMensaje(
        'Debe agregar al menos un producto al carrito.',
        error: true,
      );
      return;
    }

    setState(() => guardando = true);

    try {
      final resultado = await ventasService.registrarVenta(
        idCliente: convertirInt(clienteSeleccionado['id_cliente']),
        idTurno: convertirInt(turnoSeleccionado['id_turno']),
        idMetodoPago: metodoPago,
        productos: carrito.map((item) {
          return {
            'id_producto': item['id_producto'],
            'cantidad': item['cantidad'],
          };
        }).toList(),
        rtnClienteFactura: rtnController.text.trim().isEmpty
            ? null
            : rtnController.text.trim(),
      );

      mostrarMensaje('Venta registrada correctamente.');

      setState(() {
        cantidad = 1;
        carrito.clear();
      });

      rtnController.clear();

      await cargarDatos();

      final idVenta = convertirInt(resultado['id_venta']);

      if (idVenta > 0) {
        await api.openPdf('/facturacion/pdf/$idVenta');
      }
    } catch (e) {
      mostrarMensaje('Error al registrar venta: $e', error: true);
    } finally {
      if (mounted) setState(() => guardando = false);
    }
  }

  Future<void> imprimirFactura(dynamic venta) async {
    try {
      final idVenta = convertirInt(venta['id_venta']);
      await api.openPdf('/facturacion/pdf/$idVenta');
    } catch (e) {
      mostrarMensaje('Error al imprimir factura: $e', error: true);
    }
  }

  Future<void> anularVenta(dynamic venta, String motivo) async {
    setState(() => guardando = true);

    try {
      final idVenta = convertirInt(venta['id_venta']);
      await ventasService.anularFactura(idVenta, motivo);

      mostrarMensaje('Factura anulada correctamente.');
      await cargarDatos();
    } catch (e) {
      mostrarMensaje('Error al anular factura: $e', error: true);
    } finally {
      if (mounted) setState(() => guardando = false);
    }
  }

  Future<void> mostrarDialogoAnulacion(dynamic venta) async {
    String motivoSeleccionado = motivosAnulacion.first;
    final otroController = TextEditingController();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            final esOtro = motivoSeleccionado == 'Otro';

            return AlertDialog(
              title: const Text('Anular factura'),
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Seleccione el motivo de anulación.'),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: motivoSeleccionado,
                      decoration: const InputDecoration(
                        labelText: 'Motivo',
                        border: OutlineInputBorder(),
                      ),
                      items: motivosAnulacion.map((motivo) {
                        return DropdownMenuItem<String>(
                          value: motivo,
                          child: Text(motivo),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value == null) return;
                        setDialogState(() => motivoSeleccionado = value);
                      },
                    ),
                    if (esOtro) ...[
                      const SizedBox(height: 16),
                      TextField(
                        controller: otroController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Especifique el motivo',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.cancel),
                  label: const Text('Anular'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade600,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    final motivoFinal = motivoSeleccionado == 'Otro'
                        ? otroController.text.trim()
                        : motivoSeleccionado;

                    if (motivoFinal.isEmpty) {
                      mostrarMensaje('Debe ingresar el motivo.', error: true);
                      return;
                    }

                    Navigator.pop(dialogContext);
                    await anularVenta(venta, motivoFinal);
                  },
                ),
              ],
            );
          },
        );
      },
    );

    otroController.dispose();
  }

  Color colorEstado(String estado) {
    final e = estado.toLowerCase();

    if (e == 'anulada') return Colors.red.shade100;
    if (e == 'emitida' || e == 'activa') return Colors.green.shade100;

    return Colors.blueGrey.shade100;
  }

  Color colorTextoEstado(String estado) {
    final e = estado.toLowerCase();

    if (e == 'anulada') return Colors.red.shade800;
    if (e == 'emitida' || e == 'activa') return Colors.green.shade800;

    return Colors.blueGrey.shade800;
  }

  Widget tarjetaResumen({
    required String titulo,
    required String valor,
    required IconData icono,
  }) {
    return Expanded(
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              CircleAvatar(radius: 24, child: Icon(icono)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      valor,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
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

  Widget carritoWidget() {
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Carrito', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (carrito.isEmpty)
            Text(
              'No hay productos agregados.',
              style: TextStyle(color: Colors.grey.shade600),
            )
          else
            ...carrito.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final subtotal =
                  convertirDouble(item['precio_venta']) *
                  convertirInt(item['cantidad']);

              return ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(texto(item['nombre'])),
                subtitle: Text(
                  'Cant: ${item['cantidad']} x ${dinero(item['precio_venta'])}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(dinero(subtotal)),
                    IconButton(
                      icon: Icon(Icons.delete, color: Colors.red.shade600),
                      onPressed: () => eliminarProductoDelCarrito(index),
                    ),
                  ],
                ),
              );
            }),
          const Divider(),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Total estimado: ${dinero(totalCarrito())}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget formularioNuevaVenta() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Nueva venta',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 18),
            DropdownButtonFormField<dynamic>(
              value: clienteSeleccionado,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Cliente',
                border: OutlineInputBorder(),
              ),
              items: clientes.map((cliente) {
                return DropdownMenuItem<dynamic>(
                  value: cliente,
                  child: Text(
                    texto(cliente['nombre'] ?? cliente['nombre_cliente']),
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => clienteSeleccionado = value);
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<dynamic>(
              value: turnoSeleccionado,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Turno',
                border: OutlineInputBorder(),
              ),
              items: turnos.map((turno) {
                final nombreTurno =
                    turno['nombre_turno'] ??
                    turno['turno'] ??
                    'Turno ${turno['id_turno']}';

                final cajero =
                    turno['cajero'] ??
                    turno['usuario'] ??
                    turno['nombre_usuario'] ??
                    '';

                return DropdownMenuItem<dynamic>(
                  value: turno,
                  child: Text(
                    cajero.toString().isEmpty
                        ? texto(nombreTurno)
                        : '${texto(nombreTurno)} - ${texto(cajero)}',
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => turnoSeleccionado = value);
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<dynamic>(
              value: productoSeleccionado,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Producto',
                border: OutlineInputBorder(),
              ),
              items: productos.map((producto) {
                return DropdownMenuItem<dynamic>(
                  value: producto,
                  child: Text(
                    '${texto(producto['nombre'])} - ${dinero(producto['precio_venta'])}',
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => productoSeleccionado = value);
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: ValueKey(cantidad),
              initialValue: cantidad.toString(),
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Cantidad',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                cantidad = int.tryParse(value) ?? 1;
              },
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: agregarProductoAlCarrito,
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text('Agregar producto'),
              ),
            ),
            carritoWidget(),
            const SizedBox(height: 14),
            DropdownButtonFormField<int>(
              value: metodoPago,
              decoration: const InputDecoration(
                labelText: 'Método de pago',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem<int>(value: 1, child: Text('Efectivo')),
                DropdownMenuItem<int>(value: 2, child: Text('Tarjeta')),
              ],
              onChanged: (value) {
                if (value == null) return;
                setState(() => metodoPago = value);
              },
            ),
            const SizedBox(height: 14),
            TextField(
              controller: rtnController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'RTN',
                hintText: 'Opcional',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: guardando ? null : registrarVenta,
                icon: guardando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.point_of_sale),
                label: Text(guardando ? 'Procesando...' : 'Registrar venta'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget tablaVentas() {
    if (ventas.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(30),
          child: Center(child: Text('No hay ventas registradas.')),
        ),
      );
    }

    return Card(
      elevation: 2,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Factura')),
            DataColumn(label: Text('Cliente')),
            DataColumn(label: Text('Cajero')),
            DataColumn(label: Text('Turno')),
            DataColumn(label: Text('Fecha')),
            DataColumn(label: Text('Total')),
            DataColumn(label: Text('Estado')),
            DataColumn(label: Text('Acciones')),
          ],
          rows: ventas.map<DataRow>((venta) {
            final estado = texto(
              venta['estado_factura'] ??
                  venta['estado'] ??
                  venta['estado_venta'] ??
                  'emitida',
            );

            final anulada = estado.toLowerCase() == 'anulada';

            final factura =
                venta['numero_factura'] ??
                venta['factura'] ??
                'Venta #${venta['id_venta']}';

            final cliente =
                venta['cliente'] ??
                venta['nombre_cliente'] ??
                venta['cliente_nombre'] ??
                'Consumidor final';

            final cajero =
                venta['cajero'] ??
                venta['usuario'] ??
                venta['nombre_usuario'] ??
                '-';

            final turno =
                venta['turno'] ??
                venta['nombre_turno'] ??
                venta['descripcion_turno'] ??
                '-';

            final fecha =
                venta['fecha'] ??
                venta['fecha_venta'] ??
                venta['fecha_emision'] ??
                '-';

            return DataRow(
              cells: [
                DataCell(Text(texto(factura))),
                DataCell(Text(texto(cliente))),
                DataCell(Text(texto(cajero))),
                DataCell(Text(texto(turno))),
                DataCell(Text(texto(fecha))),
                DataCell(Text(dinero(venta['total']))),
                DataCell(
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colorEstado(estado),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      estado.toUpperCase(),
                      style: TextStyle(
                        color: colorTextoEstado(estado),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
                DataCell(
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Imprimir factura',
                        icon: const Icon(Icons.print),
                        onPressed: () => imprimirFactura(venta),
                      ),
                      if (!anulada)
                        IconButton(
                          tooltip: 'Anular factura',
                          icon: Icon(Icons.cancel, color: Colors.red.shade600),
                          onPressed: () => mostrarDialogoAnulacion(venta),
                        ),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget contenidoDesktop() {
    final totalVentas = ventas.length;

    final ventasEmitidas = ventas.where((v) {
      final estado = texto(v['estado_factura'] ?? v['estado']);
      return estado.toLowerCase() != 'anulada';
    }).length;

    final ventasAnuladas = ventas.where((v) {
      final estado = texto(v['estado_factura'] ?? v['estado']);
      return estado.toLowerCase() == 'anulada';
    }).length;

    final totalDinero = ventas.fold<double>(0, (sum, v) {
      final estado = texto(v['estado_factura'] ?? v['estado']);
      if (estado.toLowerCase() == 'anulada') return sum;
      return sum + convertirDouble(v['total']);
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Volver al dashboard',
              icon: const Icon(Icons.arrow_back),
              onPressed: volverDashboard,
            ),
            const SizedBox(width: 8),
            const Text(
              'Ventas',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Gestión de ventas, facturación SAR, impresión y anulación.',
          style: TextStyle(color: Colors.grey.shade700),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            tarjetaResumen(
              titulo: 'Ventas registradas',
              valor: totalVentas.toString(),
              icono: Icons.receipt_long,
            ),
            tarjetaResumen(
              titulo: 'Ventas emitidas',
              valor: ventasEmitidas.toString(),
              icono: Icons.check_circle,
            ),
            tarjetaResumen(
              titulo: 'Ventas anuladas',
              valor: ventasAnuladas.toString(),
              icono: Icons.cancel,
            ),
            tarjetaResumen(
              titulo: 'Total vendido',
              valor: dinero(totalDinero),
              icono: Icons.payments,
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 390, child: formularioNuevaVenta()),
            const SizedBox(width: 18),
            Expanded(child: tablaVentas()),
          ],
        ),
      ],
    );
  }

  Widget contenidoMobile() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Volver al dashboard',
              icon: const Icon(Icons.arrow_back),
              onPressed: volverDashboard,
            ),
            const Text(
              'Ventas',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 16),
        formularioNuevaVenta(),
        const SizedBox(height: 18),
        ...ventas.map<Widget>((venta) {
          final estado = texto(
            venta['estado_factura'] ?? venta['estado'] ?? 'emitida',
          );

          final anulada = estado.toLowerCase() == 'anulada';

          final factura =
              venta['numero_factura'] ??
              venta['factura'] ??
              'Venta #${venta['id_venta']}';

          final cliente =
              venta['cliente'] ?? venta['nombre_cliente'] ?? 'Consumidor final';

          return Card(
            child: ListTile(
              title: Text(
                texto(factura),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                '${texto(cliente)}\nTotal: ${dinero(venta['total'])}\nEstado: ${estado.toUpperCase()}',
              ),
              isThreeLine: true,
              trailing: Wrap(
                spacing: 4,
                children: [
                  IconButton(
                    icon: const Icon(Icons.print),
                    onPressed: () => imprimirFactura(venta),
                  ),
                  if (!anulada)
                    IconButton(
                      icon: Icon(Icons.cancel, color: Colors.red.shade600),
                      onPressed: () => mostrarDialogoAnulacion(venta),
                    ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final esDesktop = MediaQuery.of(context).size.width >= 1000;

    return Scaffold(
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: cargarDatos,
              child: esDesktop
                  ? SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(24),
                      child: contenidoDesktop(),
                    )
                  : contenidoMobile(),
            ),
    );
  }
}
