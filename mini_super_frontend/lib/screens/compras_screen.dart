import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../layout/main_layout.dart';
import '../services/compras_service.dart';

class ComprasScreen extends StatefulWidget {
  const ComprasScreen({super.key});

  @override
  State<ComprasScreen> createState() => _ComprasScreenState();
}

class _ComprasScreenState extends State<ComprasScreen> {
  final ComprasService service = ComprasService();
  late Future<List<dynamic>> comprasFuture;

  final proveedorController = TextEditingController(text: '1');
  final productoController = TextEditingController(text: '1');
  final cantidadController = TextEditingController(text: '1');
  final costoController = TextEditingController(text: '8');

  @override
  void initState() {
    super.initState();
    comprasFuture = service.listarCompras();
  }

  void cargarCompras() {
    setState(() {
      comprasFuture = service.listarCompras();
    });
  }

  Future<void> registrarCompra() async {
    try {
      await service.registrarCompra(
        idProveedor: int.parse(proveedorController.text),
        idProducto: int.parse(productoController.text),
        cantidad: int.parse(cantidadController.text),
        costoUnitario: double.parse(costoController.text),
      );

      if (!mounted) return;
      Navigator.pop(context);
      cargarCompras();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Compra registrada correctamente')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  void abrirDialogoCompra() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Nueva compra'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: proveedorController,
              decoration: const InputDecoration(labelText: 'ID Proveedor'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: productoController,
              decoration: const InputDecoration(labelText: 'ID Producto'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: cantidadController,
              decoration: const InputDecoration(labelText: 'Cantidad'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: costoController,
              decoration: const InputDecoration(labelText: 'Costo unitario'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: registrarCompra,
            child: const Text('Registrar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      title: 'Compras',
      child: FutureBuilder<List<dynamic>>(
        future: comprasFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error al cargar compras: ${snapshot.error}',
                style: const TextStyle(color: AppColors.danger),
              ),
            );
          }

          final compras = snapshot.data ?? [];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Compras registradas',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Entradas de mercadería al inventario.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: abrirDialogoCompra,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Nueva compra'),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Expanded(
                child: Card(
                  child: compras.isEmpty
                      ? const Center(
                          child: Text(
                            'No hay compras registradas',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        )
                      : ListView.separated(
                          itemCount: compras.length,
                          separatorBuilder: (_, __) =>
                              const Divider(height: 1, color: AppColors.border),
                          itemBuilder: (context, index) {
                            final c = compras[index];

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
                                  Icons.shopping_bag_rounded,
                                  color: AppColors.primary,
                                ),
                              ),
                              title: Text(
                                'Compra #${c['id_compra'] ?? '-'}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              subtitle: Text(
                                'Proveedor: ${c['proveedor'] ?? c['nombre_proveedor'] ?? '-'}',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              trailing: Text(
                                'L. ${c['total'] ?? '0.00'}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.primary,
                                  fontSize: 16,
                                ),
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
