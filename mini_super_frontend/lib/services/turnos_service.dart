import '../core/api_client.dart';

class TurnosService {
  final ApiClient api = ApiClient();

  Future<List<dynamic>> listarTurnos() async {
    final json = await api.get('/turnos');

    if (json is List) return json;

    if (json is Map && json['data'] is List) {
      return json['data'];
    }

    if (json is Map && json['turnos'] is List) {
      return json['turnos'];
    }

    return [];
  }

  Future<dynamic> abrirTurno({required double montoInicial}) async {
    return await api.post('/turnos/abrir', {"monto_inicial": montoInicial});
  }

  Future<dynamic> cerrarTurno({
    required int idTurno,
    required double montoFinal,
  }) async {
    return await api.post('/turnos/cerrar/$idTurno', {
      "monto_final": montoFinal,
    });
  }
}
