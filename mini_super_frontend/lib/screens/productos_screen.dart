import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../layout/main_layout.dart';
import '../services/productos_service.dart';

class ProductosScreen extends StatefulWidget {
  const ProductosScreen({super.key});

  @override
  State<ProductosScreen> createState() => _ProductosScreenState();
}

class _ProductosScreenState extends State<ProductosScreen> {
  final ProductosService service = ProductosService();
  late Future<List<dynamic>> productosFuture;

  final codigoController = TextEditingController();
  final nombreController = TextEditingController();
  final descripcionController = TextEditingController();
  final costoController = TextEditingController();
  final precioVentaController = TextEditingController();
  final imagenUrlController = TextEditingController();

  bool aplicaIsv = true;
  String estado = 'activo';

  @override
  void initState() {
    super.initState();
    cargarProductos();
  }

  void cargarProductos() {
    productosFuture = service.listarProductos();
  }

  void limpiarFormulario() {
    codigoController.clear();
    nombreController.clear();
    descripcionController.clear();
    costoController.clear();
    precioVentaController.clear();
    imagenUrlController.clear();
    aplicaIsv = true;
    estado = 'activo';
  }

  void cargarDatosProducto(dynamic producto) {
    codigoController.text = producto['codigo']?.toString() ?? '';
    nombreController.text = producto['nombre']?.toString() ?? '';
    descripcionController.text = producto['descripcion']?.toString() ?? '';
    costoController.text = producto['costo']?.toString() ?? '0';
    precioVentaController.text = producto['precio_venta']?.toString() ?? '0';
    imagenUrlController.text = producto['imagen_url']?.toString() ?? '';
    aplicaIsv = producto['aplica_isv'].toString() == '1';
    estado = producto['estado']?.toString() ?? 'activo';
  }

  void abrirDialogoProducto({dynamic producto}) {
    final bool esEdicion = producto != null;

    if (esEdicion) {
      cargarDatosProducto(producto);
    } else {
      limpiarFormulario();
    }

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text(esEdicion ? 'Editar producto' : 'Nuevo producto'),
            content: SizedBox(
              width: 450,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: codigoController,
                      decoration: const InputDecoration(
                        labelText: 'Código',
                        hintText: 'Ejemplo: COC001',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: nombreController,
                      decoration: const InputDecoration(
                        labelText: 'Nombre',
                        hintText: 'Ejemplo: Coca Cola 600ml',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descripcionController,
                      decoration: const InputDecoration(
                        labelText: 'Descripción',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: costoController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Costo',
                        hintText: 'Ejemplo: 14.00',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: precioVentaController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Precio venta',
                        hintText: 'Ejemplo: 20.00',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: imagenUrlController,
                      decoration: const InputDecoration(
                        labelText: 'URL de imagen',
                        hintText: 'https://...',
                      ),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      value: aplicaIsv,
                      title: const Text('Aplica ISV'),
                      onChanged: (value) {
                        setDialogState(() {
                          aplicaIsv = value;
                        });
                      },
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: estado,
                      decoration: const InputDecoration(labelText: 'Estado'),
                      items: const [
                        DropdownMenuItem(
                          value: 'activo',
                          child: Text('Activo'),
                        ),
                        DropdownMenuItem(
                          value: 'inactivo',
                          child: Text('Inactivo'),
                        ),
                      ],
                      onChanged: (value) {
                        setDialogState(() {
                          estado = value ?? 'activo';
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              ElevatedButton.icon(
                onPressed: () => guardarProducto(producto: producto),
                icon: const Icon(Icons.save_rounded),
                label: Text(esEdicion ? 'Actualizar' : 'Guardar'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> guardarProducto({dynamic producto}) async {
    try {
      final codigo = codigoController.text.trim();
      final nombre = nombreController.text.trim();
      final descripcion = descripcionController.text.trim();
      final costo = double.tryParse(costoController.text.trim());
      final precioVenta = double.tryParse(precioVentaController.text.trim());
      final imagenUrl = imagenUrlController.text.trim();

      if (codigo.isEmpty ||
          nombre.isEmpty ||
          costo == null ||
          precioVenta == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Complete código, nombre, costo y precio de venta'),
          ),
        );
        return;
      }

      if (producto == null) {
        await service.crearProducto(
          codigo: codigo,
          nombre: nombre,
          descripcion: descripcion.isEmpty ? nombre : descripcion,
          costo: costo,
          precioVenta: precioVenta,
          aplicaIsv: aplicaIsv,
          estado: estado,
          imagenUrl: imagenUrl.isEmpty ? null : imagenUrl,
        );
      } else {
        await service.actualizarProducto(
          idProducto: int.parse(producto['id_producto'].toString()),
          codigo: codigo,
          nombre: nombre,
          descripcion: descripcion.isEmpty ? nombre : descripcion,
          costo: costo,
          precioVenta: precioVenta,
          aplicaIsv: aplicaIsv,
          estado: estado,
          imagenUrl: imagenUrl.isEmpty ? null : imagenUrl,
        );
      }

      if (!mounted) return;

      Navigator.pop(context);

      setState(() {
        cargarProductos();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            producto == null
                ? 'Producto creado correctamente'
                : 'Producto actualizado correctamente',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error al guardar producto: $e')));
    }
  }

  Future<void> desactivarProducto(dynamic producto) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Desactivar producto'),
        content: Text(
          '¿Desea desactivar el producto "${producto['nombre']}"?\n\nNo se eliminará de la base de datos, solo quedará inactivo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.delete_rounded),
            label: const Text('Desactivar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      await service.desactivarProducto(
        int.parse(producto['id_producto'].toString()),
      );

      if (!mounted) return;

      setState(() {
        cargarProductos();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Producto desactivado correctamente')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al desactivar producto: $e')),
      );
    }
  }

  Widget imagenProducto(dynamic producto) {
    final imagenUrl = producto['imagen_url']?.toString();

    if (imagenUrl != null && imagenUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.network(
          imagenUrl,
          width: 46,
          height: 46,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) {
            return _iconoProducto();
          },
        ),
      );
    }

    return _iconoProducto();
  }

  Widget _iconoProducto() {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Icon(Icons.inventory_2_rounded, color: AppColors.primary),
    );
  }

  Color colorEstado(String estado) {
    return estado == 'activo' ? AppColors.success : AppColors.danger;
  }

  @override
  void dispose() {
    codigoController.dispose();
    nombreController.dispose();
    descripcionController.dispose();
    costoController.dispose();
    precioVentaController.dispose();
    imagenUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      title: 'Productos',
      child: FutureBuilder<List<dynamic>>(
        future: productosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error al cargar productos: ${snapshot.error}',
                style: const TextStyle(color: AppColors.danger),
              ),
            );
          }

          final productos = snapshot.data ?? [];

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
                          'Catálogo de productos',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Productos registrados en el sistema.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => abrirDialogoProducto(),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Nuevo producto'),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Expanded(
                child: Card(
                  child: productos.isEmpty
                      ? const Center(
                          child: Text(
                            'No hay productos registrados',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        )
                      : ListView.separated(
                          itemCount: productos.length,
                          separatorBuilder: (_, __) =>
                              const Divider(height: 1, color: AppColors.border),
                          itemBuilder: (context, index) {
                            final p = productos[index];
                            final estadoProducto =
                                p['estado']?.toString() ?? 'activo';

                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                              leading: imagenProducto(p),
                              title: Text(
                                p['nombre'] ?? 'Producto',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: estadoProducto == 'activo'
                                      ? AppColors.textPrimary
                                      : AppColors.textSecondary,
                                  decoration: estadoProducto == 'activo'
                                      ? null
                                      : TextDecoration.lineThrough,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'ID: ${p['id_producto'] ?? '-'} | Código: ${p['codigo'] ?? '-'}',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: colorEstado(
                                            estadoProducto,
                                          ).withOpacity(0.12),
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                        child: Text(
                                          estadoProducto.toUpperCase(),
                                          style: TextStyle(
                                            color: colorEstado(estadoProducto),
                                            fontWeight: FontWeight.w800,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryLight,
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                        child: Text(
                                          p['aplica_isv'].toString() == '1'
                                              ? 'CON ISV'
                                              : 'SIN ISV',
                                          style: const TextStyle(
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              trailing: Wrap(
                                spacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    'L. ${p['precio_venta'] ?? '0.00'}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.primary,
                                      fontSize: 16,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Editar producto',
                                    onPressed: () =>
                                        abrirDialogoProducto(producto: p),
                                    icon: const Icon(
                                      Icons.edit_rounded,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Desactivar producto',
                                    onPressed: estadoProducto == 'activo'
                                        ? () => desactivarProducto(p)
                                        : null,
                                    icon: Icon(
                                      Icons.delete_rounded,
                                      color: estadoProducto == 'activo'
                                          ? AppColors.danger
                                          : AppColors.textSecondary,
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
