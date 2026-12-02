import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../models/vendor_dashboard_model.dart';

class VendorDashboardRepository {
  final ApiService _apiService;

  VendorDashboardRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  /// Fetches vendor dashboard summary and bid status counts.
  Future<VendorDashboardModel> fetchDashboardData() async {
    final response = await _apiService.postJson(Endpoints.bidStatusCount(), {});
    if (response != null && response['status'] == 'success') {
      final data = response['data'];
      if (data is Map) {
        return VendorDashboardModel.fromJson(Map<String, dynamic>.from(data));
      }
      throw Exception('No dashboard data available.');
    }
    throw Exception(response?['message'] ?? 'Failed to load dashboard data.');
  }
}
