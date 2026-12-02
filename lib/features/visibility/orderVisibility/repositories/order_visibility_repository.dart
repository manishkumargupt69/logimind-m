import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../models/order_visibility_model.dart';

class OrderVisibilityRepository {
  final ApiService _apiService;

  OrderVisibilityRepository({ApiService? apiService})
      : _apiService = apiService ??
            (Get.isRegistered<ApiService>()
                ? Get.find<ApiService>()
                : ApiService());

  // Search Endpoints
  dynamic get customerSearchEndpoint => Endpoints.searchCustomer();
  dynamic get bookingSearchEndpoint => Endpoints.searchBooking();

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
        },
        "page": 1,
        "limit": 10,
      };

  Future<OrderTrackingDataModel?> fetchOrderTrackingDetails(String bookingNumber) async {
    final endpoint = Endpoints.searchOrderTracking();
    final cleanBooking = bookingNumber.replaceAll('#', '').trim();
    final payload = {
      "bookingNumber": cleanBooking,
    };

    try {
      final response = await _apiService.postJson(endpoint, payload);
      if (response != null &&
          (response['status'] == 'success' || response['success'] == true)) {
        final dataMap = response['data'];
        if (dataMap != null && dataMap is Map) {
          return OrderTrackingDataModel.fromJson(Map<String, dynamic>.from(dataMap));
        }
      } else if (response != null && response is Map) {
        final serverMsg = response['message'] ?? response['error'] ?? response['msg'];
        if (serverMsg != null && serverMsg.toString().isNotEmpty) {
          throw Exception(serverMsg.toString());
        }
      }
    } catch (e) {
      Get.log("Error fetching Order tracking details: $e");
      rethrow;
    }
    return null;
  }
}
