import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../models/bid_detail_model.dart';

class BidCompletedRepository {
  final ApiService _apiService;

  BidCompletedRepository({ApiService? apiService})
      : _apiService = apiService ?? (Get.isRegistered<ApiService>() ? Get.find<ApiService>() : ApiService());

  /// Fetches paginated responded (completed) bids.
  Future<Map<String, dynamic>?> fetchCompletedBids({
    required int page,
    required int limit,
    required String sortBy,
    required String sortOrder,
    String? vendorId,
    Map<String, dynamic>? activeFilters,
  }) async {
    final body = <String, dynamic>{
      'page': page,
      'limit': limit,
      'sortBy': sortBy,
      'sortOrder': sortOrder,
      if (vendorId != null && vendorId.isNotEmpty) 'vendorId': vendorId,
      'responded': true,
      if (activeFilters != null && activeFilters.isNotEmpty) 'filters': activeFilters,
      'include': {'rfq': true},
    };

    final response = await _apiService.postJson(Endpoints.listBids(), body);
    if (response is Map) {
      return Map<String, dynamic>.from(response);
    }
    return null;
  }

  /// Fetches single bid details.
  Future<BidDetailModel?> fetchBidDetails(String bidId, {String? vendorId}) async {
    final body = <String, dynamic>{
      if (vendorId != null && vendorId.isNotEmpty) 'vendorId': vendorId,
    };
    final response = await _apiService.putJson(
      Endpoints.bidDetails(bidId),
      body,
    );
    if (response is Map && response['status'] == 'success') {
      final data = response['data'];
      if (data is Map) {
        return BidDetailModel.fromJson(Map<String, dynamic>.from(data));
      }
    }
    return null;
  }

  /// Updates supplier response with handler details.
  Future<Map<String, dynamic>?> submitHandlerResponse({
    required String bidId,
    required bool interested,
    required String remark,
    required List<Map<String, dynamic>> response,
  }) async {
    final body = <String, dynamic>{
      'interested': interested,
      'remark': remark,
      'response': response,
    };
    final res = await _apiService.putJson(
      Endpoints.updateSupplierResponse(bidId),
      body,
    );
    return res is Map ? Map<String, dynamic>.from(res) : null;
  }

  /// Updates supplier response with equipment details.
  Future<Map<String, dynamic>?> submitEquipmentResponse({
    required String bidId,
    required bool interested,
    required String remark,
    required List<Map<String, dynamic>> response,
  }) async {
    final body = <String, dynamic>{
      'interested': interested,
      'remark': remark,
      'response': response,
    };
    final res = await _apiService.putJson(
      Endpoints.updateSupplierResponse(bidId),
      body,
    );
    return res is Map ? Map<String, dynamic>.from(res) : null;
  }

  /// Updates supplier response with vehicle details.
  Future<Map<String, dynamic>?> submitVehicleDetails({
    required String bidId,
    required bool interested,
    required String vehicleNumber,
    required String driverName,
    required String driverCode,
    required String driverContact,
    String remark = '',
    num? price,
  }) async {
    final body = <String, dynamic>{
      'interested': interested,
      'remark': remark,
      'vehicleNumber': vehicleNumber,
      'driverName': driverName,
      'driverContact': driverContact,
      'driverCode': driverCode,
      if (price != null) 'price': price,
    };
    final res = await _apiService.putJson(
      Endpoints.updateSupplierResponse(bidId),
      body,
    );
    return res is Map ? Map<String, dynamic>.from(res) : null;
  }
}
