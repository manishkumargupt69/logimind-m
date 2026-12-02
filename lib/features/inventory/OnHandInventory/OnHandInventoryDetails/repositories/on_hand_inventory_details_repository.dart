import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../model/on_hand_inventory_details_model.dart';

class OnHandInventoryRepository {
  final ApiService _apiService;

  OnHandInventoryRepository({ApiService? apiService})
      : _apiService = apiService ??
            (Get.isRegistered<ApiService>()
                ? Get.find<ApiService>()
                : ApiService());

  /// Fetches a paginated list of On-Hand Inventory records.
  Future<PaginationResult<OnHandInventoryModel>> fetchOnHandInventoryPage({
    required int page,
    required int limit,
    String? searchQuery,
    String sortBy = 'locationId',
    String sortOrder = 'desc',
    Map<String, dynamic> activeFilters = const {},
  }) async {
    try {
      final trimmedQuery = searchQuery?.trim() ?? '';
      final body = {
        "page": page,
        "limit": limit,
        "search": trimmedQuery.isNotEmpty ? {"name": trimmedQuery} : "",
        "sortBy": sortBy,
        "sortOrder": sortOrder,
        "filters": activeFilters.isNotEmpty
            ? Map<String, dynamic>.from(activeFilters)
            : {},
        "include": {
          "itemGroup": {
            "select": {"nameCode": true}
          },
          "store": {
            "select": {"storeName": true}
          },
          "itemSubGroup": {
            "select": {"nameCode": true}
          },
          "location": {
            "select": {"nameCode": true}
          },
          "stockStatus": {
            "select": {"nameCode": true}
          },
          "item": {
            "select": {"nameCode": true}
          },
          "inventoryStatus": {
            "select": {"nameCode": true}
          },
          "onHandInventorySerial": {
            "include": {
              "item": {
                "select": {"nameCode": true}
              },
              "location": {
                "select": {"nameCode": true}
              },
              "inventoryStatus": {
                "select": {"nameCode": true}
              },
              "stockStatus": {
                "select": {"nameCode": true}
              },
              "store": {
                "select": {"storeName": true}
              }
            }
          },
          "onHandInventoryLot": {
            "include": {
              "location": {
                "select": {"nameCode": true}
              },
              "stockStatus": {
                "select": {"nameCode": true}
              },
              "item": {
                "select": {"nameCode": true}
              },
              "inventoryStatus": {
                "select": {"nameCode": true}
              }
            }
          }
        }
      };

      final res =
          await _apiService.postJson(Endpoints.searchOnHandInventory(), body);

      if (res is Map && res['status'] == 'success') {
        final dataObj = res['data'];
        if (dataObj is Map) {
          final totalRecs =
              int.tryParse(dataObj['totalRecords']?.toString() ?? '') ?? 0;
          final totalPgs = dataObj['totalPages'] ?? 1;
          final listRaw = dataObj['data'];
          List<OnHandInventoryModel> fetchedItems = [];
          if (listRaw is List) {
            fetchedItems = listRaw
                .whereType<Map>()
                .map((item) => OnHandInventoryModel.fromJson(
                    Map<String, dynamic>.from(item)))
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
            'Failed to load inventory',
      );
    } catch (e) {
      debugPrint(
          'OnHandInventoryRepository.fetchOnHandInventoryPage error: $e');
      rethrow;
    }
  }

  /// Fetches detailed On-Hand Inventory data by ID.
  Future<OnHandInventoryModel?> fetchOnHandInventoryDetails(String id) async {
    try {
      final body = {
        "page": 1,
        "limit": 1,
        "sortBy": "locationId",
        "sortOrder": "desc",
        "include": {
          "itemGroup": {
            "select": {"nameCode": true}
          },
          "store": {
            "select": {"storeName": true}
          },
          "itemSubGroup": {
            "select": {"nameCode": true}
          },
          "location": {
            "select": {"nameCode": true}
          },
          "stockStatus": {
            "select": {"nameCode": true}
          },
          "item": {
            "select": {"nameCode": true}
          },
          "inventoryStatus": {
            "select": {"nameCode": true}
          },
        }
      };

      final res = await _apiService.postJson(
        Endpoints.detailsOnHandInventory(id),
        body,
      );
      if (res is Map && res['status'] == 'success') {
        final data = res['data']?['data'];
        if (data is Map) {
          return OnHandInventoryModel.fromJson(
            Map<String, dynamic>.from(data),
          );
        }
      }
      return null;
    } catch (e) {
      debugPrint(
          'OnHandInventoryRepository.fetchOnHandInventoryDetails error: $e');
      rethrow;
    }
  }
}
