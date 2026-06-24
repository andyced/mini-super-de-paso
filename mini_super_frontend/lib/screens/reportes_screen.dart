import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../config/app_theme.dart';
import '../layout/main_layout.dart';
import '../services/reportes_service.dart';

class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key});

  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {
  final ReportesService service = ReportesService();

  late Future<List<dynamic>> ventasFuture;
  late Future<List<dynamic>> comprasFuture;
  late Future<List<dynamic>> inventarioFuture;
  late Future<List<dynamic>> facturasFuture;

  DateTime? fechaInicio;
  DateTime? fechaFin;

  @override
  void initState() {
    super.initState();
    cargarReportes();
  }

  String? fechaSql(DateTime? fecha) {
    if (fecha == null) return null;
    return fecha.toIso8601String().substring(0, 10);
  }

  void cargarReportes() {
    final inicio = fechaSql(fechaInicio);
    final fin = fechaSql(fechaFin);

    ventasFuture = service.ventas(fechaInicio: inicio, fechaFin: fin);
    comprasFuture = service.compras(fechaInicio: inicio, fechaFin: fin);
    inventarioFuture = service.inventario();
    facturasFuture = service.facturas(fechaInicio: inicio, fechaFin: fin);
  }

  Future<void> seleccionarFechaInicio() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: fechaInicio ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (fecha != null) {
      setState(() => fechaInicio = fecha);
    }
  }

  Future<void> seleccionarFechaFin() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: fechaFin ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (fecha != null) {
      setState(() => fechaFin = fecha);
    }
  }

  void filtrar() {
    if (fechaInicio == null || fechaFin == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleccione fecha inicio y fecha fin')),
      );
      return;
    }

    setState(() {
      cargarReportes();
    });
  }

  void limpiarFiltro() {
    setState(() {
      fechaInicio = null;
      fechaFin = null;
      cargarReportes();
    });
  }

  String textoFecha(DateTime? fecha) {
    if (fecha == null) return 'Seleccionar';
    return fecha.toIso8601String().substring(0, 10);
  }

  Future<void> imprimirReporte(String titulo, List<dynamic> datos) async {
    final pdf = pw.Document();

    final columnas = datos.isNotEmpty
        ? (datos.first as Map<String, dynamic>).keys.toList()
        : <String>['Mensaje'];

    final filas = datos.isNotEmpty
        ? datos.map((item) {
            final map = item as Map<String, dynamic>;
            return columnas.map((col) => '${map[col] ?? ''}').toList();
          }).toList()
        : [
            ['No hay datos disponibles'],
          ];

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(20),
        build: (context) => [
          pw.Text(
            'Mini Súper De Paso',
            style: pw.TextStyle(
              fontSize: 22,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blue900,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            titulo,
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.grey800,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            fechaInicio != null && fechaFin != null
                ? 'Rango: ${textoFecha(fechaInicio)} al ${textoFecha(fechaFin)}'
                : 'Rango: Todos los registros',
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
          ),
          pw.Text(
            'Fecha de impresión: ${DateTime.now().toString().substring(0, 19)}',
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
          ),
          pw.SizedBox(height: 18),
          pw.Table.fromTextArray(
            headers: columnas,
            data: filas,
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
              fontSize: 8,
            ),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.blue800),
            cellStyle: const pw.TextStyle(fontSize: 7),
            cellAlignment: pw.Alignment.centerLeft,
            cellPadding: const pw.EdgeInsets.all(4),
            border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
          ),
          pw.SizedBox(height: 14),
          pw.Text(
            'Total de registros: ${datos.length}',
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.grey700,
            ),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  Widget filtrosFecha() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: seleccionarFechaInicio,
              icon: const Icon(Icons.calendar_month_rounded),
              label: Text('Inicio: ${textoFecha(fechaInicio)}'),
            ),
            OutlinedButton.icon(
              onPressed: seleccionarFechaFin,
              icon: const Icon(Icons.event_rounded),
              label: Text('Fin: ${textoFecha(fechaFin)}'),
            ),
            ElevatedButton.icon(
              onPressed: filtrar,
              icon: const Icon(Icons.filter_alt_rounded),
              label: const Text('Filtrar'),
            ),
            TextButton.icon(
              onPressed: limpiarFiltro,
              icon: const Icon(Icons.cleaning_services_rounded),
              label: const Text('Limpiar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      title: 'Reportes',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reportes del sistema',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Filtre reportes por fecha e imprima resultados.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 16),
            filtrosFecha(),
            const SizedBox(height: 18),
            _ReporteBloque(
              titulo: 'Ventas',
              icono: Icons.point_of_sale_rounded,
              color: AppColors.success,
              future: ventasFuture,
              onImprimir: imprimirReporte,
              itemBuilder: (item) =>
                  'Venta #${item['id_venta']} — ${item['cliente']} — L. ${item['total']}',
            ),
            const SizedBox(height: 18),
            _ReporteBloque(
              titulo: 'Compras',
              icono: Icons.shopping_bag_rounded,
              color: AppColors.primary,
              future: comprasFuture,
              onImprimir: imprimirReporte,
              itemBuilder: (item) =>
                  'Compra #${item['id_compra']} — ${item['proveedor']} — L. ${item['total']}',
            ),
            const SizedBox(height: 18),
            _ReporteBloque(
              titulo: 'Inventario actual',
              icono: Icons.warehouse_rounded,
              color: AppColors.warning,
              future: inventarioFuture,
              onImprimir: imprimirReporte,
              itemBuilder: (item) =>
                  '${item['nombre']} — Stock: ${item['stock_actual']} — ${item['estado_stock']}',
            ),
            const SizedBox(height: 18),
            _ReporteBloque(
              titulo: 'Facturas SAR',
              icono: Icons.receipt_long_rounded,
              color: AppColors.purple,
              future: facturasFuture,
              onImprimir: imprimirReporte,
              itemBuilder: (item) =>
                  '${item['numero_factura']} — ${item['nombre_cliente']} — L. ${item['total']}',
            ),
          ],
        ),
      ),
    );
  }
}

class _ReporteBloque extends StatelessWidget {
  final String titulo;
  final IconData icono;
  final Color color;
  final Future<List<dynamic>> future;
  final String Function(dynamic item) itemBuilder;
  final Future<void> Function(String titulo, List<dynamic> datos) onImprimir;

  const _ReporteBloque({
    required this.titulo,
    required this.icono,
    required this.color,
    required this.future,
    required this.itemBuilder,
    required this.onImprimir,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: FutureBuilder<List<dynamic>>(
          future: future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 90,
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (snapshot.hasError) {
              return Text(
                'Error: ${snapshot.error}',
                style: const TextStyle(color: AppColors.danger),
              );
            }

            final data = snapshot.data ?? [];
            final visibles = data.take(5).toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(icono, color: color),
                    ),
                    Text(
                      titulo,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      '${data.length} registros',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => onImprimir(titulo, data),
                      icon: const Icon(Icons.print_rounded, size: 18),
                      label: const Text('Imprimir'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (visibles.isEmpty)
                  const Text(
                    'No hay registros disponibles',
                    style: TextStyle(color: AppColors.textSecondary),
                  )
                else
                  ...visibles.map(
                    (item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.circle,
                            size: 7,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              itemBuilder(item),
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
