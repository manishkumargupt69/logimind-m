import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/features/inventory/stockTransfer/core/models/stn_shared_models.dart';

class ReceiveStnRepository {
  final ApiService _api;

  ReceiveStnRepository({ApiService? apiService})
      : _api = apiService ?? Get.find<ApiService>();

  /// Fetch page of receive STNs (pending receipt stock transfers)
  Future<({List<StnItem> items, int totalRecords, int totalPages})> fetchReceiveStns({
    required int page,
    required int limit,
    Map<String, dynamic>? queryFilters,
  }) async {
    try {
      final endpoint = Endpoints.searchReceiveStockTransfer();

      final andList = <Map<String, dynamic>>[
        {'receiveDate': null},
        {
          'dispatchDate': {'not': null},
        },
      ];

      if (queryFilters != null && queryFilters.isNotEmpty) {
        queryFilters.forEach((key, value) {
          andList.add({key: value});
        });
      }

      final body = <String, dynamic>{
        'page': page,
        'limit': limit,
        'sortBy': 'createdAt',
        'sortOrder': 'desc',
        'filters': {
          'AND': andList,
        },
        'include': {
          'itemGroup': {
            'select': {'nameCode': true},
          },
          'fromStore': {
            'select': {'storeName': true},
          },
          'toStore': {
            'select': {'storeName': true},
          },
          'fromLocation': {
            'select': {'nameCode': true},
          },
          'toLocation': {
            'select': {'nameCode': true},
          },
          'status': {
            'select': {'codeValue': true},
          },
          'lines': {
            'include': {
              'stockStatus': {
                'select': {'nameCode': true},
              },
              'inventoryStatus': {
                'select': {'nameCode': true},
              },
              'item': {
                'select': {
                  'itemName': true,
                  'nameCode': true,
                  'serialNumber': true,
                },
              },
              'itemSubGroup': {
                'select': {'nameCode': true},
              },
              'internalStockSerial': true,
            },
          },
        },
      };

      debugPrint("===> [searchReceiveStockTransfer URL]: $endpoint");
      debugPrint("===> [searchReceiveStockTransfer Payload]: ${jsonEncode(body)}");

      final res = await _api.postJson(endpoint, body);
      debugPrint("===> [searchReceiveStockTransfer Response]: ${jsonEncode(res)}");

      if (res is Map && res['status'] == 'success') {
        final dataObj = res['data'];
        if (dataObj is Map) {
          final totalRec = int.tryParse(dataObj['totalRecords']?.toString() ?? '') ?? 0;
          final totalPgs = int.tryParse(dataObj['totalPages']?.toString() ?? '') ?? 1;
          final listRaw = dataObj['data'];
          if (listRaw is List) {
            final parsed = listRaw
                .whereType<Map>()
                .map((e) => StnItem.fromJson(Map<String, dynamic>.from(e)))
                .where((e) => e.id.isNotEmpty)
                .toList();

            return (items: parsed, totalRecords: totalRec, totalPages: totalPgs);
          }
        }
      }
      return (items: <StnItem>[], totalRecords: 0, totalPages: 1);
    } catch (e) {
      debugPrint('[ReceiveStnRepository] fetchReceiveStns error: $e');
      return (items: <StnItem>[], totalRecords: 0, totalPages: 1);
    }
  }

  /// Fetch STN details by ID for Receive view
  Future<StnItem?> fetchReceiveDetails(String stnId) async {
    try {
      final endpoint = Endpoints.detailsReceiveStockTransfer(stnId);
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
      };

      debugPrint("===> [detailsReceiveStockTransfer URL]: $endpoint");
      debugPrint("===> [detailsReceiveStockTransfer Payload]: ${jsonEncode(requestBody)}");

      final response = await _api.postJson(
        endpoint,
        requestBody,
      );

      debugPrint("===> [detailsReceiveStockTransfer Response]: ${jsonEncode(response)}");

      if (response is Map && response['status'] == 'success') {
        final dataObj = response['data']?['data'];
        if (dataObj is Map) {
          return StnItem.fromJson(Map<String, dynamic>.from(dataObj));
        }
      }

      return null;
    } catch (e) {
      debugPrint('[ReceiveStnRepository] fetchReceiveDetails error: $e');
      rethrow;
    }
  }

  /// Receives a Stock Transfer.
  Future<({bool isSuccess, String message})> receiveStockTransfer({
    required String stnId,
    required Map<String, dynamic> requestBody,
  }) async {
    try {
      final endpoint = Endpoints.receiveStockTransfer(stnId);
      debugPrint("===> [receiveStockTransfer URL]: $endpoint");
      debugPrint("===> [receiveStockTransfer Payload]: ${jsonEncode(requestBody)}");

      final response = await _api.putJson(
        endpoint,
        requestBody,
      );

      debugPrint("===> [receiveStockTransfer Response]: ${jsonEncode(response)}");

      if (response is Map && response['status'] == 'success') {
        return (
          isSuccess: true,
          message: response['message']?.toString() ?? 'Stock Transfer received successfully',
        );
      }

      return (
        isSuccess: false,
        message: response?['message']?.toString() ?? 'Failed to receive Stock Transfer',
      );
    } catch (e) {
      debugPrint('[ReceiveStnRepository] receiveStockTransfer error: $e');
      return (isSuccess: false, message: e.toString());
    }
  }
}
