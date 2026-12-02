import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/features/inventory/stockTransfer/core/repositories/stn_repository_utils.dart';
import 'package:transportation/features/inventory/stockTransfer/core/models/stn_shared_models.dart';

class DispatchStnRepository {
  final ApiService _apiService;

  DispatchStnRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  /// Fetches a paginated list of pending dispatch Stock Transfers.
  Future<({List<StnItem> items, int totalRecords, int totalPages})> fetchDispatchStnPage({
    required int page,
    required int limit,
    required String sortBy,
    required String sortOrder,
    Map<String, dynamic> filters = const {},
  }) async {
    try {
      final andList = <Map<String, dynamic>>[
        {"dispatchDate": null},
        {
          "status": {
            "codeValue": "Submitted"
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
            "include": {
              "stockStatus": {
                "select": {"nameCode": true, "status": true}
              },
              "item": {
                "select": {"itemName": true, "nameCode": true, "serialNumber": true}
              },
              "itemSubGroup": {
                "select": {"nameCode": true}
              },
              "internalStockSerial": true
            }
          }
        }
      };

      final response = await _apiService.postJson(
        Endpoints.searchDispatchStockTransfer(),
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
      debugPrint('[DispatchStnRepository] fetchDispatchStnPage error: $e');
      rethrow;
    }
  }

  /// Fetches detailed Stock Transfer data by ID.
  Future<StnItem?> fetchDetails(String stnId) async {
    try {
      final endpoint = Endpoints.detailsStockTransfer(stnId);
      final requestBody = {
          "include": {
            "internalStockSerial": true,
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
              "select": {
                "branchName": true,
                "id": true,
                "nameCode": true
              }
            },
            "toLocation": {
              "select": {
                "branchName": true,
                "id": true,
                "nameCode": true
              }
            },
            "fromStore": {
              "select": {
                "storeName": true,
                "id": true
              }
            },
            "toStore": {
              "select": {
                "storeName": true,
                "id": true
              }
            },
            "itemGroup": {
              "select": {
                "nameCode": true,
                "id": true
              }
            },
            "status": {
              "select": {
                "codeValue": true
              }
            },
            "lines": {
              "include": {
                "internalStockSerial": true,
                "dispatchSerials": true,
                "receiveSerials": true,
                "stockStatus": {
                  "select": {
                    "nameCode": true,
                    "id": true
                  }
                },
                "inventoryStatus": {
                  "select": {
                    "status": true,
                    "code": true,
                    "id": true,
                    "nameCode": true
                  }
                },
                "item": {
                  "select": {
                    "itemName": true,
                    "serialNumber": true,
                    "id": true
                  }
                },
                "itemSubGroup": {
                  "select": {
                    "nameCode": true,
                    "id": true
                  }
                }
              }
            }
          }
        }
      ;

      debugPrint("===> [detailsDispatchStockTransfer URL]: $endpoint");
      debugPrint("===> [detailsDispatchStockTransfer Payload]: ${jsonEncode(requestBody)}");

      final response = await _apiService.postJson(
        endpoint,
        requestBody,
      );

      debugPrint("===> [detailsDispatchStockTransfer Response]: ${jsonEncode(response)}");

      if (response is Map && response['status'] == 'success') {
        final dataObj = response['data']?['data'];
        if (dataObj is Map) {
          return StnItem.fromJson(Map<String, dynamic>.from(dataObj));
        }
      }

      return null;
    } catch (e) {
      debugPrint('[DispatchStnRepository] fetchDetails error: $e');
      rethrow;
    }
  }

  /// Dispatches a Stock Transfer.
  Future<({bool isSuccess, String message})> dispatchStockTransfer({
    required String stnId,
    required Map<String, dynamic> requestBody,
  }) async {
    try {
      final endpoint = Endpoints.dispatchStockTransfer(stnId);
      debugPrint("===> [dispatchStockTransfer URL]: $endpoint");
      debugPrint("===> [dispatchStockTransfer Payload]: ${jsonEncode(requestBody)}");

      final response = await _apiService.putJson(
        endpoint,
        requestBody,
      );

      debugPrint("===> [dispatchStockTransfer Response]: ${jsonEncode(response)}");

      if (response is Map && response['status'] == 'success') {
        return (
          isSuccess: true,
          message: response['message']?.toString() ?? 'Stock Transfer dispatched successfully',
        );
      }

      return (
        isSuccess: false,
        message: response?['message']?.toString() ?? 'Failed to dispatch Stock Transfer',
      );
    } catch (e) {
      debugPrint('[DispatchStnRepository] dispatchStockTransfer error: $e');
      return (isSuccess: false, message: e.toString());
    }
  }

  /// Fetches real-time available quantity from On-Hand Inventory.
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
}
