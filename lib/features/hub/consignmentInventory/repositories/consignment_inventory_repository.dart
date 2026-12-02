import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/features/hub/consignmentInventory/models/consignment_inventory_model.dart';

/// Repository for the Consignment Inventory module.
/// Encapsulates data layer operations and network requests.
class ConsignmentInventoryRepository {
  final ApiService _apiService;

  ConsignmentInventoryRepository({ApiService? apiService})
      : _apiService = apiService ??
            (Get.isRegistered<ApiService>()
                ? Get.find<ApiService>()
                : ApiService());

  /// Fetches a paginated list of Consignment Inventory records.
  Future<PaginationResult<ConsignmentData>> fetchConsignmentInventoryPage({
    required int page,
    required int limit,
    String sortBy = 'createdAt',
    String sortOrder = 'desc',
    String? searchQuery,
    Map<String, dynamic> activeFilters = const {},
  }) async {
    try {
      final trimmedQuery = searchQuery?.trim() ?? '';
      final body = <String, dynamic>{
        "page": page,
        "limit": limit,
        "sortBy": sortBy,
        "sortOrder": sortOrder,
        "search": trimmedQuery.isNotEmpty ? {"name": trimmedQuery} : "",
        "filters": activeFilters.isNotEmpty ? Map<String, dynamic>.from(activeFilters) : {},
        "select": {
          "id": true,
          "docType": true,
          "docNumber": true,
          "status": true,
          "receiptDate": true,
          "sourceBranchName": true,
          "destinationBranchName": true,
          "damage": true,
          "damageRemarks": true,
          "totalPackages": true,
          "totalWeight": true,
          "totalVolume": true,
          "customerName": true,
          "customerCode": true,
          "consignorName": true,
          "consignorMobile": true,
          "consignorEmail": true,
          "consignorAddress": true,
          "consigneeName": true,
          "consigneeMobile": true,
          "consigneeEmail": true,
          "consigneeAddress": true
        }
      };

      final res = await _apiService.postJson(Endpoints.searchHubCnInv(), body);

      if (res is Map && res['status'] == 'success') {
        final dataObj = res['data'];
        if (dataObj is Map) {
          final rawTotal = dataObj['totalRecords'] ?? dataObj['total'] ?? 0;
          final rawPages = dataObj['totalPages'] ?? 1;
          final totalRecs = (rawTotal is num)
              ? rawTotal.toInt()
              : (int.tryParse(rawTotal.toString()) ?? 0);
          final totalPgs = (rawPages is num)
              ? rawPages.toInt()
              : (int.tryParse(rawPages.toString()) ?? 1);

          final listRaw = dataObj['data'];
          List<ConsignmentData> fetchedItems = [];
          if (listRaw is List) {
            fetchedItems = listRaw
                .whereType<Map>()
                .map((e) => ConsignmentData.fromJson(Map<String, dynamic>.from(e)))
                .toList();
          }
          return PaginationResult(
            items: fetchedItems,
            totalPages: totalPgs,
            totalRecords: totalRecs,
          );
        }
      }

      throw Exception(
        (res is Map ? res['message'] : null)?.toString() ??
            'Failed to load consignment inventory',
      );
    } catch (e) {
      debugPrint(
          'ConsignmentInventoryRepository.fetchConsignmentInventoryPage error: $e');
      rethrow;
    }
  }
}
