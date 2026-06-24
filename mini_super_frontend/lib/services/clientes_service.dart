import '../core/api_client.dart';

class ClientesService {
  final ApiClient api = ApiClient();

  Future<List<dynamic>> listarClientes() async {
    final json = await api.get('/clientes');

    if (json is List) return json;

    if (json is Map && json['data'] is List) {
      return json['data'];
    }

    if (json is Map && json['clientes'] is List) {
      return json['clientes'];
    }

    return [];
  }
}
