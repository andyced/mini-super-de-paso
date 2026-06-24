import '../core/api_client.dart';

class ComprasService {
  final ApiClient api = ApiClient();

  Future<List<dynamic>> listarCompras() async {
    final json = await api.get('/compras');

    if (json is List) return json;
    return json['data'] ?? [];
  }

  Future<dynamic> registrarCompra({
    required int idProveedor,
    required int idProducto,
    required int cantidad,
    required double costoUnitario,
  }) async {
    return await api.post('/compras', {
      "id_proveedor": idProveedor,
      "productos": [
        {
          "id_producto": idProducto,
          "cantidad": cantidad,
          "costo_unitario": costoUnitario,
        },
      ],
      "observaciones": "Compra registrada desde Flutter Web",
    });
  }
}
