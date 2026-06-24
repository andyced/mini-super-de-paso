import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../layout/main_layout.dart';
import '../services/inventario_service.dart';

class InventarioScreen extends StatefulWidget {
  const InventarioScreen({super.key});

  @override
  State<InventarioScreen> createState() => _InventarioScreenState();
}

class _InventarioScreenState extends State<InventarioScreen> {
  final InventarioService service = InventarioService();
  late Future<List<dynamic>> inventarioFuture;

  final TextEditingController productoController = TextEditingController();
  final TextEditingController cantidadController = TextEditingController();
  final TextEditingController motivoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargarInventario();
  }

  void _cargarInventario() {
    inventarioFuture = service.listarInventario();
  }

  Color _colorEstado(String estado) {
    if (estado == 'Stock bajo') return AppColors.danger;
    if (estado == 'Stock alto') return AppColors.warning;
    return AppColors.success;
  }

  Future<void> _mostrarDialogoEntrada() async {
    productoController.clear();
    cantidadController.clear();
    motivoController.text = 'Entrada manual de inventario';

    await showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Agregar inventario'),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: productoController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'ID del producto',
                    hintText: 'Ejemplo: 1',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: cantidadController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Cantidad a agregar',
                    hintText: 'Ejemplo: 10',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: motivoController,
                  decoration: const InputDecoration(labelText: 'Motivo'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton.icon(
              icon: const Icon(Icons.add_rounded),
              label: const Text('Agregar'),
              onPressed: () async {
                final idProducto = int.tryParse(productoController.text.trim());
                final cantidad = int.tryParse(cantidadController.text.trim());

                if (idProducto == null || cantidad == null || cantidad <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Ingrese producto y cantidad válidos'),
                    ),
                  );
                  return;
                }

                try {
                  await service.registrarEntrada(
                    idProducto: idProducto,
                    cantidad: cantidad,
                    motivo: motivoController.text.trim().isEmpty
                        ? 'Entrada manual de inventario'
                        : motivoController.text.trim(),
                  );

                  if (!mounted) return;

                  Navigator.pop(context);

                  setState(() {
                    _cargarInventario();
                  });

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Inventario agregado correctamente'),
                    ),
                  );
                } catch (e) {
                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error al agregar inventario: $e')),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _editarStock(dynamic item) async {
    final idProducto = int.parse(item['id_producto'].toString());
    final stockActual = int.parse(item['stock_actual'].toString());

    cantidadController.text = stockActual.toString();
    motivoController.text = 'Ajuste manual de stock';

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Editar stock - ${item['nombre']}'),
        content: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Stock actual: $stockActual',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: cantidadController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Nuevo stock',
                  hintText: 'Ejemplo: 30',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: motivoController,
                decoration: const InputDecoration(labelText: 'Motivo'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.save_rounded),
            label: const Text('Guardar'),
            onPressed: () async {
              final nuevoStock = int.tryParse(cantidadController.text.trim());

              if (nuevoStock == null || nuevoStock < 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Ingrese un stock válido')),
                );
                return;
              }

              final diferencia = nuevoStock - stockActual;

              try {
                if (diferencia > 0) {
                  await service.registrarEntrada(
                    idProducto: idProducto,
                    cantidad: diferencia,
                    motivo: motivoController.text.trim().isEmpty
                        ? 'Ajuste manual de stock'
                        : motivoController.text.trim(),
                  );
                } else if (diferencia < 0) {
                  await service.registrarSalida(
                    idProducto: idProducto,
                    cantidad: diferencia.abs(),
                    motivo: motivoController.text.trim().isEmpty
                        ? 'Ajuste manual de stock'
                        : motivoController.text.trim(),
                  );
                }

                if (!mounted) return;

                Navigator.pop(context);

                setState(() {
                  _cargarInventario();
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Stock actualizado correctamente'),
                  ),
                );
              } catch (e) {
                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error al actualizar stock: $e')),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    productoController.dispose();
    cantidadController.dispose();
    motivoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      title: 'Inventario',
      child: FutureBuilder<List<dynamic>>(
        future: inventarioFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error al cargar inventario: ${snapshot.error}',
                style: const TextStyle(color: AppColors.danger),
              ),
            );
          }

          final inventario = snapshot.data ?? [];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                runSpacing: 12,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Inventario general',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Existencias actuales y estado de stock.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: _mostrarDialogoEntrada,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Agregar inventario'),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Expanded(
                child: Card(
                  child: inventario.isEmpty
                      ? const Center(
                          child: Text(
                            'No hay inventario registrado',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        )
                      : ListView.separated(
                          itemCount: inventario.length,
                          separatorBuilder: (_, __) =>
                              const Divider(height: 1, color: AppColors.border),
                          itemBuilder: (context, index) {
                            final item = inventario[index];
                            final estado =
                                item['estado_stock']?.toString() ?? 'Normal';

                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                              leading: Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryLight,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.warehouse_rounded,
                                  color: AppColors.primary,
                                ),
                              ),
                              title: Text(
                                item['nombre']?.toString() ?? 'Producto',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              subtitle: Text(
                                'ID: ${item['id_producto'] ?? '-'} | Código: ${item['codigo'] ?? '-'}',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              trailing: Wrap(
                                spacing: 12,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    'Stock: ${item['stock_actual'] ?? 0}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _colorEstado(
                                        estado,
                                      ).withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      estado,
                                      style: TextStyle(
                                        color: _colorEstado(estado),
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Editar stock',
                                    onPressed: () => _editarStock(item),
                                    icon: const Icon(
                                      Icons.edit_rounded,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
