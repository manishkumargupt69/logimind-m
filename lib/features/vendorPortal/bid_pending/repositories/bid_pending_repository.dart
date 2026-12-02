import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';

class BidPendingRepository {
  final ApiService _apiService;

  BidPendingRepository({ApiService? apiService})
      : _apiService = apiService ?? (Get.isRegistered<ApiService>() ? Get.find<ApiService>() : ApiService());

  /// Lists bids with filters and pagination.
  Future<Map<String, dynamic>?> listBids({
    required int page,
    required int limit,
    required String sortBy,
    required String sortOrder,
    String? vendorId,
    bool? responded,
    Map<String, dynamic>? activeFilters,
  }) async {
    final body = <String, dynamic>{
      'page': page,
      'limit': limit,
      'sortBy': sortBy,
      'sortOrder': sortOrder,
      if (vendorId != null && vendorId.isNotEmpty) 'vendorId': vendorId,
      if (responded != null) 'responded': responded,
      if (activeFilters != null && activeFilters.isNotEmpty) 'filters': activeFilters,
      'include': {'rfq': true},
    };

    final response = await _apiService.postJson(Endpoints.listBids(), body);
    if (response is Map) {
      return Map<String, dynamic>.from(response);
    }
    return null;
  }

  /// Submits response for a bid.
  Future<Map<String, dynamic>?> updateSupplierResponse({
    required String bidId,
    required Map<String, dynamic> body,
  }) async {
    final response = await _apiService.putJson(
      Endpoints.updateSupplierResponse(bidId),
      body,
    );
    if (response is Map) {
      return Map<String, dynamic>.from(response);
    }
    return null;
  }

  /// Fetches raw bid details map.
  Future<Map<String, dynamic>?> fetchBidDetails({
    required String bidId,
    required String vendorId,
  }) async {
    final body = <String, dynamic>{
      if (vendorId.isNotEmpty) 'vendorId': vendorId,
    };
    final response = await _apiService.putJson(
      Endpoints.bidDetails(bidId),
      body,
    );
    if (response is Map && response['status'] == 'success') {
      final data = response['data'];
      if (data is Map) {
        return Map<String, dynamic>.from(data);
      }
    }
    return null;
  }
}
