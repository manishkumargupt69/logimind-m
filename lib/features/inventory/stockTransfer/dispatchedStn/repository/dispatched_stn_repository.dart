import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/features/inventory/stockTransfer/core/models/stn_shared_models.dart';

class DispatchedStnRepository {
  final ApiService _apiService;

  DispatchedStnRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  /// Fetches a paginated list of Dispatched Stock Transfers.
  Future<({List<StnItem> items, int totalRecords, int totalPages})> fetchDispatchedStnPage({
    required int page,
    required int limit,
    required String sortBy,
    required String sortOrder,
    Map<String, dynamic> filters = const {},
  }) async {
    try {
      final andList = <Map<String, dynamic>>[
        {"dispatchDate": {"not": null}},
        {
          "status": {
            "codeValue": "In-Transit"
          }
        },
      ];

      if (filters.isNotEmpty) {
        filters.forEach((key, value) {
          andList.add({key: value});
        });
      }

      final requestBody = <String, dynamic>{
        "page": page,
        "limit": limit,
        "sortBy": sortBy,
        "sortOrder": sortOrder,
        "filters": {
    "AND": andList,
    },
        "include": {
          "fromLocation": {
            "select": {"nameCode": true}
          },
          "toLocation": {
            "select": {"nameCode": true}
          },
          "status": {
            "select": {"codeValue": true}
          },
          "fromStore": {
            "select": {"storeName": true}
          },
          "toStore": {
            "select": {"storeName": true}
          },
          "itemGroup": {
            "select": {"nameCode": true}
          },
          "lines": {
            "include": {
              "stockStatus": {
                "select": {"nameCode": true}
              },
              "inventoryStatus": {
                "select": {"nameCode": true}
              },
              "item": {
                "select": {"nameCode": true}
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
            final parsedItems = listRaw
                .whereType<Map>()
                .map((e) => StnItem.fromJson(Map<String, dynamic>.from(e)))
                .where((e) => e.id.isNotEmpty)
                .toList();

            return (
              items: parsedItems,
              totalRecords: totalRecords,
              totalPages: totalPages,
            );
          }
        }
      }

      return (items: <StnItem>[], totalRecords: 0, totalPages: 0);
    } catch (e) {
      debugPrint('[DispatchedStnRepository] fetchDispatchedStnPage error: $e');
      rethrow;
    }
  }

  /// Fetches detailed Stock Transfer data by ID.
  Future<StnItem?> fetchDetails(String stnId) async {
    try {
      final requestBody = {
        "include": {
          "internalStockSerial": true,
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
                "select": {"nameCode": true, "id": true, "status": true}
              },
              "inventoryStatus": {
                "select": {"status": true, "code": true, "id": true, "nameCode": true}
              },
              "item": {
                "select": {"itemName": true, "serialNumber": true, "id": true, "nameCode": true}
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
          return StnItem.fromJson(Map<String, dynamic>.from(dataObj));
        }
      }

      return null;
    } catch (e) {
      debugPrint('[DispatchedStnRepository] fetchDetails error: $e');
      rethrow;
    }
  }
}
