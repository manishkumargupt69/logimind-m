import 'package:get/get.dart';
import '../../../../core/services/api/api_service.dart';
import '../../../../core/services/api/endpoints.dart';

class DeConsolidationRepository {
  final ApiService _apiService;

  DeConsolidationRepository({ApiService? apiService})
      : _apiService = apiService ?? (Get.isRegistered<ApiService>() ? Get.find<ApiService>() : ApiService());

  Future<Map<String, dynamic>?> searchLocation(Map<String, dynamic> payload) async {
    return await _apiService.postJson(Endpoints.searchLocation(), payload);
  }

  Future<Map<String, dynamic>?> searchFc(Map<String, dynamic> payload) async {
    return await _apiService.postJson(Endpoints.searchFc(), payload);
  }

  Future<Map<String, dynamic>?> fetchFcDetails(String fcId) async {
    return await _apiService.postJson(Endpoints.detailsFc(fcId), {});
  }

  Future<Map<String, dynamic>?> scanItems(Map<String, dynamic> payload) async {
    return await _apiService.postJson(Endpoints.hubCnInvScan(), payload);
  }

  Future<Map<String, dynamic>?> submitDeConsolidation(Map<String, dynamic> payload) async {
    return await _apiService.postJson(Endpoints.hubFreightDeconsolidate(), payload);
  }
}
