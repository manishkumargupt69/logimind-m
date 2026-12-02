import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../models/tyre_master_model.dart';

class TyreMasterRepository {
  final ApiService _apiService;

  TyreMasterRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  /// Fetches paginated tyre master records.
  Future<PaginationResult<TyreMasterModel>> fetchTyreMasterPage({
    required int page,
    required int limit,
    String? searchQuery,
    String sortBy = 'createdAt',
    String sortOrder = 'desc',
    Map<String, dynamic> activeFilters = const {},
  }) async {
    try {
      final payload = {
        "page": page,
        "limit": limit,
        "search": (searchQuery?.trim().isNotEmpty ?? false)
            ? {"name": searchQuery!.trim()}
            : "",
        "sortBy": sortBy,
        "sortOrder": sortOrder,
        "filters": activeFilters,
        "include": {
          "tyreItem": {"select": {"nameCode": true}},
          "tyreType": {"select": {"codeValue": true}},
          "status": {"select": {"codeValue": true}},
          "stockStatus": {"select": {"nameCode": true}},
          "vendor": {"select": {"nameCode": true}},
          "oemVehicle": {"select": {"vehicleNumber": true}},
          "currentVehicle": {"select": {"vehicleNumber": true}},
          "currentLocation": {"select": {"nameCode": true}},
          "currentStore": {"select": {"storeName": true}},
          "wheelPosition": {"select": {"codeValue": true}},
          "inventoryStatus": {"select": {"nameCode": true}}
        }
      };

      final response = await _apiService.postJson(
        Endpoints.searchTyreMaster(),
        payload,
      );

      if (response != null && response['status'] == 'success') {
        final tyreMasterResponse = TyreMasterResponse.fromJson(response);
        if (tyreMasterResponse.data != null) {
          return PaginationResult(
            items: tyreMasterResponse.data!.data,
            totalPages: tyreMasterResponse.data!.totalPages,
            totalRecords: tyreMasterResponse.data!.totalRecords,
          );
        }
      }

      throw Exception(response?['message'] ?? 'Failed to load tyre master data');
    } catch (e) {
      debugPrint('TyreMasterRepository.fetchTyreMasterPage error: $e');
      rethrow;
    }
  }

  /// Updates the inventory status of a tyre.
  Future<({bool isSuccess, String message})> updateInventoryStatus({
    required String tyreId,
    required String inventoryStatusId,
    required String remarks,
  }) async {
    try {
      final payload = {
        "inventoryStatusId": inventoryStatusId,
        "remarks": remarks,
      };

      final response = await _apiService.putJson(
        Endpoints.updateTyreStockStatus(tyreId),
        payload,
      );

      if (response != null && response['status'] == 'success') {
        return (
          isSuccess: true,
          message: response['message']?.toString() ??
              'Inventory status updated successfully',
        );
      }

      return (
        isSuccess: false,
        message: response?['message']?.toString() ??
            'Failed to update inventory status',
      );
    } catch (e) {
      debugPrint('TyreMasterRepository.updateInventoryStatus error: $e');
      return (isSuccess: false, message: 'An error occurred: $e');
    }
  }
}
