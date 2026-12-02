import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../models/vendor_equipment_search_response.dart';

class VendorEquipmentRepository {
  final ApiService _apiService;

  VendorEquipmentRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  /// Fetches paginated vendor equipment with search and filters.
  Future<PaginationResult<VendorEquipment>> fetchVendorEquipmentPage({
    required int page,
    required int limit,
    required String sortBy,
    required String sortOrder,
    String? searchQuery,
    Map<String, dynamic>? activeFilters,
  }) async {
    final body = <String, dynamic>{
      'page': page,
      'limit': limit,
      'sortBy': sortBy,
      'sortOrder': sortOrder,
      if (searchQuery != null && searchQuery.trim().isNotEmpty)
        'search': {'name': searchQuery.trim()},
      if (activeFilters != null && activeFilters.isNotEmpty)
        'filters': activeFilters,
      'include': {
        'vendor': {
          'select': {'nameCode': true},
        },
        'serials': true,
        'equipment': true,
      },
    };

    final response = await _apiService.postJson(Endpoints.searchVendorEquipment(), body);
    final parsed = VendorEquipmentSearchResponse.fromJson(Map<String, dynamic>.from(response ?? {}));

    if (parsed.status?.toLowerCase() != 'success') {
      final msg = parsed.message ?? 'Failed to load vendor equipment';
      throw Exception(msg);
    }

    final data = parsed.data;
    return PaginationResult(
      items: data?.data ?? [],
      totalPages: data?.totalPages ?? 1,
      totalRecords: data?.totalRecords ?? 0,
    );
  }

  /// Updates vendor equipment by ID.
  Future<Map<String, dynamic>?> updateVendorEquipment({
    required String id,
    required Map<String, dynamic> data,
  }) async {
    final response = await _apiService.putJson(
      Endpoints.updateVendorEquipment(id),
      data,
    );
    if (response is Map) {
      return Map<String, dynamic>.from(response);
    }
    return null;
  }

  /// Adds new vendor equipment.
  Future<Map<String, dynamic>?> addVendorEquipment(Map<String, dynamic> data) async {
    final response = await _apiService.postJson(
      Endpoints.addVendorEquipment(),
      data,
    );
    if (response is Map) {
      return Map<String, dynamic>.from(response);
    }
    return null;
  }

  /// Fetches equipment name by ID.
  Future<String?> fetchEquipmentName(String equipmentId) async {
    final response = await _apiService.postJson(
      Endpoints.searchItem(),
      {
        "page": 1,
        "limit": 1,
        "filters": {
          "id": {"equals": equipmentId}
        },
        "select": {
          "id": true,
          "nameCode": true,
          "itemName": true,
          "itemCode": true
        }
      },
    );

    if (response != null && response['data'] != null) {
      final list = response['data']['data'] as List?;
      if (list != null && list.isNotEmpty) {
        final first = list.first as Map;
        return first['nameCode']?.toString() ??
            first['itemName']?.toString() ??
            first['itemCode']?.toString();
      }
    }
    return null;
  }
}
