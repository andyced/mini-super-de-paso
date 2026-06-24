import '../core/api_client.dart';

class InventarioService {
  final ApiClient api = ApiClient();

  Future<List<dynamic>> listarInventario() async {
    final json = await api.get('/reportes/inventario');

    if (json is List) return json;
    return json['data'] ?? [];
  }

  Future<dynamic> registrarEntrada({
    required int idProducto,
    required int cantidad,
    String motivo = 'Ajuste manual desde app',
  }) async {
    return await api.post('/inventario/entrada', {
      'id_producto': idProducto,
      'cantidad': cantidad,
      'motivo': motivo,
    });
  }

  Future<dynamic> registrarSalida({
    required int idProducto,
    required int cantidad,
    String motivo = 'Ajuste manual desde app',
  }) async {
    return await api.post('/inventario/salida', {
      'id_producto': idProducto,
      'cantidad': cantidad,
      'motivo': motivo,
    });
  }
}
