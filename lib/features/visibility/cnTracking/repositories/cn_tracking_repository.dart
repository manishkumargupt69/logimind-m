import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../models/cn_tracking_model.dart';

class CnTrackingRepository {
  final ApiService _apiService;

  CnTrackingRepository({ApiService? apiService})
      : _apiService = apiService ??
            (Get.isRegistered<ApiService>()
                ? Get.find<ApiService>()
                : ApiService());

  // Search Endpoints
  dynamic get customerSearchEndpoint => Endpoints.searchCustomer();
  dynamic get bookingSearchEndpoint => Endpoints.searchBooking();
  dynamic get gcSearchEndpoint => Endpoints.searchGc();

  // Search Payloads
  Map<String, dynamic> get customerSearchPayload => const {
        "sortOrder": "asc",
        "sortBy": "nameCode",
        "select": {"nameCode": true, "id": true},
        "page": 1,
        "limit": 10,
      };

  Map<String, dynamic> get bookingSearchPayload => const {
        "sortOrder": "desc",
        "sortBy": "brDateTime",
        "select": {
          "id": true,
          "bookingNo": true,
          "gcs": {
            "select": {"id": true, "gcNumber": true}
          }
        },
        "page": 1,
        "limit": 10,
      };

  Map<String, dynamic> getBookingSearchPayloadForCustomer(String customerId) => {
        "sortOrder": "desc",
        "sortBy": "brDateTime",
        "filters": {"customerId": customerId},
        "select": {
          "id": true,
          "bookingNo": true,
          "gcs": {
            "select": {"id": true, "gcNumber": true}
          }
        },
        "page": 1,
        "limit": 10,
      };

  Map<String, dynamic> get gcSearchPayload => const {
        "page": 1,
        "limit": 25,
        "select": {"id": true, "gcNumber": true},
        "sortBy": "createdAt",
        "sortOrder": "desc",
      };

  Map<String, dynamic> getGcSearchPayloadForBooking(String bookingId) => {
        "page": 1,
        "limit": 25,
        "filters": {"bookingId": bookingId},
        "select": {"id": true, "gcNumber": true},
        "sortBy": "createdAt",
        "sortOrder": "desc",
      };

  Future<CnTrackingDataModel?> fetchCnTrackingDetails(String cnNumber) async {
    final endpoint = Endpoints.searchCnTracking();
    final payload = {
      "cnNumber": cnNumber,
    };

    try {
      final response = await _apiService.postJson(endpoint, payload);
      if (response != null &&
          (response['status'] == 'success' || response['success'] == true)) {
        final dataMap = response['data'];
        if (dataMap != null && dataMap is Map) {
          return CnTrackingDataModel.fromJson(Map<String, dynamic>.from(dataMap));
        }
      } else if (response != null && response is Map) {
        final serverMsg = response['message'] ?? response['error'] ?? response['msg'];
        if (serverMsg != null && serverMsg.toString().isNotEmpty) {
          throw Exception(serverMsg.toString());
        }
      }
    } catch (e) {
      Get.log("Error fetching CN tracking details: $e");
      rethrow;
    }
    return null;
  }
}
