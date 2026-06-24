import '../core/api_client.dart';

class VentasService {
  final ApiClient api = ApiClient();

  Future<List<dynamic>> listarVentas() async {
    final json = await api.get('/ventas');

    if (json is List) return json;

    if (json is Map && json['data'] is List) {
      return json['data'];
    }

    if (json is Map && json['ventas'] is List) {
      return json['ventas'];
    }

    return [];
  }

  Future<dynamic> obtenerVentaPorId(int idVenta) async {
    return await api.get('/ventas/$idVenta');
  }

  Future<dynamic> registrarVenta({
    required int idCliente,
    required int idTurno,
    required int idMetodoPago,
    required List<Map<String, dynamic>> productos,
    String? rtnClienteFactura,
    double descuento = 0,
    String origenVenta = 'web',
  }) async {
    return await api.post('/ventas', {
      "id_cliente": idCliente,
      "id_turno": idTurno,
      "id_metodo_pago": idMetodoPago,
      "productos": productos,
      "rtn_cliente_factura": rtnClienteFactura,
      "descuento": descuento,
      "origen_venta": origenVenta,
    });
  }

  Future<dynamic> anularFactura(int idVenta, String motivo) async {
    return await api.post('/facturacion/anular/$idVenta', {"motivo": motivo});
  }

  Future<void> imprimirFactura(int idVenta) async {
    await api.openPdf('/facturacion/pdf/$idVenta');
  }
}
