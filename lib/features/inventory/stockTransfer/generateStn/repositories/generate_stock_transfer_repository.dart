import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/features/inventory/stockTransfer/core/repositories/stn_repository_utils.dart';
import 'package:transportation/features/inventory/stockTransfer/core/models/stn_shared_models.dart';

class GenerateStockTransferRepository {
  final ApiService _apiService;

  GenerateStockTransferRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  // ---------------------------------------------------------------------------
  // LIST / SEARCH
  // ---------------------------------------------------------------------------

  /// Fetches a paginated list of Stock Transfers.
  Future<({List<StnItem> items, int totalRecords, int totalPages})> fetchStockTransferPage({
    required int page,
    required int limit,
    required String sortBy,
    required String sortOrder,
    String searchQuery = '',
    Map<String, dynamic> filters = const {},
  }) async {
    try {
      final requestBody = <String, dynamic>{
        "page": page,
        "limit": limit,
        "sortBy": sortBy,
        "sortOrder": sortOrder,
        "search": searchQuery.trim().isNotEmpty ? {"name": searchQuery.trim()} : "",
        "filters": filters,
        "include": {
          "itemGroup": {
            "select": {"nameCode": true}
          },
          "fromStore": {
            "select": {"storeName": true}
          },
          "toStore": {
            "select": {"storeName": true}
          },
          "fromLocation": {
            "select": {"nameCode": true}
          },
          "toLocation": {
            "select": {"nameCode": true}
          },
          "status": {
            "select": {"codeValue": true}
          },
          "lines": {
            "select": {
              "stockStatus": {
                "select": {"status": true, "codeValue": true}
              },
              "inventoryStatus": {
                "select": {"status": true, "nameCode": true}
              },
              "item": {
                "select": {"itemName": true, "nameCode": true, "id": true}
              },
              "itemSubGroup": {
                "select": {"nameCode": true}
              }
            }
          }
        }
      };

      final response = await _apiService.postJson(
        Endpoints.searchStockTransfer(),
        requestBody,
      );

      if (response is Map && response['status'] == 'success') {
        final dataObj = response['data'];
        if (dataObj is Map) {
          final listRaw = dataObj['data'];
          final totalRecords = int.tryParse(dataObj['totalRecords']?.toString() ?? '') ?? 0;
          final totalPages = int.tryParse(dataObj['totalPages']?.toString() ?? '') ?? 0;

          if (listRaw is List) {
            final newItems = listRaw
                .whereType<Map>()
                .map((e) => StnItem.fromJson(Map<String, dynamic>.from(e)))
                .where((e) => e.id.isNotEmpty)
                .toList();

            return (
              items: newItems,
              totalRecords: totalRecords,
              totalPages: totalPages,
            );
          }
        }
      }

      throw Exception(response?['message'] ?? 'Failed to load Stock Transfers');
    } catch (e) {
      debugPrint('StockTransferRepository.fetchStockTransferPage error: $e');
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // DETAILS
  // ---------------------------------------------------------------------------

  /// Fetches raw detailed Stock Transfer map data by ID.
  Future<Map<String, dynamic>?> fetchDetailsRaw(String stnId) async {
    try {
      final requestBody = {
        "include": {
          "internalStockSerial": {"select": {"serialNo": true}},
          "InventoryTransaction": {
            "select": {
              "docType": true,
              "inventoryTransactionSerial": {
                "select": {
                  "serialNo": true
                }
              }
            }
          },
          "fromLocation": {
            "select": {"branchName": true, "id": true, "nameCode": true}
          },
          "toLocation": {
            "select": {"branchName": true, "id": true, "nameCode": true}
          },
          "fromStore": {
            "select": {"storeName": true, "id": true}
          },
          "toStore": {
            "select": {"storeName": true, "id": true}
          },
          "itemGroup": {
            "select": {"nameCode": true, "id": true}
          },
          "status": {
            "select": {"codeValue": true}
          },
          "lines": {
            "include": {
              "internalStockSerial": true,
              "dispatchSerials": true,
              "receiveSerials": true,
              "stockStatus": {
                "select": {"nameCode": true, "id": true}
              },
              "inventoryStatus": {
                "select": {"status": true, "code": true, "id": true, "nameCode": true}
              },
              "item": {
                "select": {"itemName": true, "serialNumber": true, "id": true}
              },
              "itemSubGroup": {
                "select": {"nameCode": true, "id": true}
              }
            }
          }
        }
      };

      final response = await _apiService.postJson(
        Endpoints.detailsStockTransfer(stnId),
        requestBody,
      );

      if (response is Map && response['status'] == 'success') {
        final dataObj = response['data']?['data'];
        if (dataObj is Map) {
          return Map<String, dynamic>.from(dataObj);
        }
      }

      return null;
    } catch (e) {
      debugPrint('StockTransferRepository.fetchDetailsRaw error: $e');
      rethrow;
    }
  }

  /// Fetches detailed Stock Transfer data by ID.
  Future<StnItem?> fetchDetails(String stnId) async {
    try {
      final dataObj = await fetchDetailsRaw(stnId);
      if (dataObj != null) {
        return StnItem.fromJson(dataObj);
      }
      return null;
    } catch (e) {
      debugPrint('StockTransferRepository.fetchDetails error: $e');
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // AVAILABLE QTY (On Hand Inventory)
  // ---------------------------------------------------------------------------

  /// Fetches available stock quantity for an item with specific statuses and locations.
  Future<int> fetchAvailableQty({
    required String stockStatusId,
    required String inventoryStatusId,
    required String locationId,
    required String storeId,
    required String itemId,
  }) =>
      StnRepositoryUtils.fetchAvailableQty(
        apiService: _apiService,
        stockStatusId: stockStatusId,
        inventoryStatusId: inventoryStatusId,
        locationId: locationId,
        storeId: storeId,
        itemId: itemId,
      );

  // ---------------------------------------------------------------------------
  // CREATE / UPDATE
  // ---------------------------------------------------------------------------

  /// Creates a new Stock Transfer or updates an existing draft.
  Future<({bool isSuccess, String message})> saveStockTransfer({
    required Map<String, dynamic> requestBody,
    required bool isEditMode,
    String? stnId,
  }) async {
    try {
      final endpoint = isEditMode
          ? Endpoints.updateStockTransfer(stnId!)
          : Endpoints.addStockTransfer();
      debugPrint("===> [add-internalStockTransfer Endpoint]: $endpoint");
      debugPrint("===> [add-internalStockTransfer Payload]: ${jsonEncode(requestBody)}");

      final response = isEditMode
          ? await _apiService.putJson(
              endpoint,
              requestBody,
            )
          : await _apiService.postJson(
              endpoint,
              requestBody,
            );

      if (response is Map && response['status'] == 'success') {
        return (
          isSuccess: true,
          message: response['message']?.toString() ??
              (isEditMode ? 'Stock transfer updated' : 'Stock transfer created'),
        );
      }

      return (
        isSuccess: false,
        message: response?['message']?.toString() ?? 'Failed to save Stock Transfer',
      );
    } catch (e) {
      debugPrint('StockTransferRepository.saveStockTransfer error: $e');
      return (isSuccess: false, message: e.toString());
    }
  }
}
