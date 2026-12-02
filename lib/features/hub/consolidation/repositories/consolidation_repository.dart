import 'package:get/get.dart';
import '../../../../core/services/api/api_service.dart';
import '../../../../core/services/api/endpoints.dart';

class ConsolidationRepository {
  final ApiService _apiService;

  ConsolidationRepository({ApiService? apiService})
      : _apiService = apiService ?? (Get.isRegistered<ApiService>() ? Get.find<ApiService>() : ApiService());

  Future<Map<String, dynamic>?> searchLocation(Map<String, dynamic> payload) async {
    return await _apiService.postJson(Endpoints.searchLocation(), payload);
  }

  Future<Map<String, dynamic>?> fetchBranchGcs(Map<String, dynamic> payload) async {
    return await _apiService.postJson(Endpoints.hubFreightConsolidateBranchGcs(), payload);
  }

  Future<Map<String, dynamic>?> scanItems(Map<String, dynamic> payload) async {
    return await _apiService.postJson(Endpoints.hubCnInvScan(), payload);
  }

  Future<Map<String, dynamic>?> submitConsolidation(Map<String, dynamic> payload) async {
    return await _apiService.postJson(Endpoints.hubFreightConsolidateSave(), payload);
  }
}
