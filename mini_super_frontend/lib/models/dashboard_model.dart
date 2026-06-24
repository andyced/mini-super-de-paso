class DashboardModel {
  final double ventasHoy;
  final double comprasHoy;
  final int facturas;
  final int stockBajo;
  final int turnos;

  DashboardModel({
    required this.ventasHoy,
    required this.comprasHoy,
    required this.facturas,
    required this.stockBajo,
    required this.turnos,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    return DashboardModel(
      ventasHoy: (json['ventas_hoy']['total'] as num).toDouble(),
      comprasHoy: (json['compras_hoy']['total'] as num).toDouble(),
      facturas: json['facturas_emitidas'] ?? 0,
      stockBajo: json['productos_stock_bajo'] ?? 0,
      turnos: json['turnos_abiertos'] ?? 0,
    );
  }
}
