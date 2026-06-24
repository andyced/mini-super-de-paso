import '../core/api_client.dart';

class ProductosService {
  final ApiClient api = ApiClient();

  Future<List<dynamic>> listarProductos() async {
    final json = await api.get('/productos');
    return json is List ? json : json['data'] ?? [];
  }

  Future<dynamic> crearProducto({
    required String codigo,
    required String nombre,
    required String descripcion,
    required double costo,
    required double precioVenta,
    required bool aplicaIsv,
    required String estado,
    String? imagenUrl,
  }) async {
    return await api.post('/productos', {
      'id_familia': 1,
      'codigo': codigo,
      'nombre': nombre,
      'descripcion': descripcion,
      'costo': costo,
      'precio_venta': precioVenta,
      'aplica_isv': aplicaIsv ? 1 : 0,
      'tipo_isv': aplicaIsv ? '15' : '0',
      'estado': estado,
      'imagen_url': imagenUrl,
    });
  }

  Future<dynamic> actualizarProducto({
    required int idProducto,
    required String codigo,
    required String nombre,
    required String descripcion,
    required double costo,
    required double precioVenta,
    required bool aplicaIsv,
    required String estado,
    String? imagenUrl,
  }) async {
    return await api.put('/productos/$idProducto', {
      'id_familia': 1,
      'codigo': codigo,
      'nombre': nombre,
      'descripcion': descripcion,
      'costo': costo,
      'precio_venta': precioVenta,
      'aplica_isv': aplicaIsv ? 1 : 0,
      'tipo_isv': aplicaIsv ? '15' : '0',
      'estado': estado,
      'imagen_url': imagenUrl,
    });
  }

  Future<dynamic> desactivarProducto(int idProducto) async {
    return await api.delete('/productos/$idProducto');
  }
}
