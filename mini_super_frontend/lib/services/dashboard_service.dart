import '../core/api_client.dart';
import '../models/dashboard_model.dart';

class DashboardService {
  final ApiClient api = ApiClient();

  Future<DashboardModel> obtenerResumen() async {
    final json = await api.get('/dashboard/resumen');

    return DashboardModel.fromJson(json['data']);
  }
}
