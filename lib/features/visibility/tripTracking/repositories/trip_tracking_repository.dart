import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../models/trip_tracking_model.dart';

class TripTrackingRepository {
  final ApiService _apiService;

  TripTrackingRepository({ApiService? apiService})
      : _apiService = apiService ??
            (Get.isRegistered<ApiService>()
                ? Get.find<ApiService>()
                : ApiService());

  dynamic get tripSearchEndpoint => Endpoints.searchTrip();

  Map<String, dynamic> get tripSearchPayload => const {
        "page": 1,
        "limit": 25,
        "select": {"id": true, "tripNumber": true},
        "sortBy": "createdAt",
        "sortOrder": "desc",
      };

  Future<TripTrackingDataModel?> fetchTripTrackingDetails(String tripNumber) async {
    final endpoint = Endpoints.searchTripTracking();
    final payload = {
      "tripNumber": tripNumber,
    };

    try {
      final response = await _apiService.postJson(endpoint, payload);
      if (response != null &&
          (response['status'] == 'success' || response['success'] == true)) {
        final dataMap = response['data'];
        if (dataMap != null && dataMap is Map) {
          return TripTrackingDataModel.fromJson(Map<String, dynamic>.from(dataMap));
        }
      } else if (response != null && response is Map) {
        final serverMsg = response['message'] ?? response['error'] ?? response['msg'];
        if (serverMsg != null && serverMsg.toString().isNotEmpty) {
          throw Exception(serverMsg.toString());
        }
      }
    } catch (e) {
      Get.log("Error fetching Trip tracking details: $e");
      rethrow;
    }
    return null;
  }
}
