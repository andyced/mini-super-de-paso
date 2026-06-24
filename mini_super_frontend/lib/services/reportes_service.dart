import '../core/api_client.dart';

class ReportesService {
  final ApiClient api = ApiClient();

  String _queryFechas(String? fechaInicio, String? fechaFin) {
    if (fechaInicio == null || fechaFin == null) return '';
    return '?fecha_inicio=$fechaInicio&fecha_fin=$fechaFin';
  }

  Future<List<dynamic>> ventas({String? fechaInicio, String? fechaFin}) async {
    final json = await api.get(
      '/reportes/ventas${_queryFechas(fechaInicio, fechaFin)}',
    );
    return json['data'] ?? [];
  }

  Future<List<dynamic>> compras({String? fechaInicio, String? fechaFin}) async {
    final json = await api.get(
      '/reportes/compras${_queryFechas(fechaInicio, fechaFin)}',
    );
    return json['data'] ?? [];
  }

  Future<List<dynamic>> inventario() async {
    final json = await api.get('/reportes/inventario');
    return json['data'] ?? [];
  }

  Future<List<dynamic>> facturas({
    String? fechaInicio,
    String? fechaFin,
  }) async {
    final json = await api.get(
      '/reportes/facturas${_queryFechas(fechaInicio, fechaFin)}',
    );
    return json['data'] ?? [];
  }
}
