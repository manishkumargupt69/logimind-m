import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/features/inventory/stockTransfer/core/models/stn_shared_models.dart';

class ReceivedStnRepository {
  final ApiService _api;

  ReceivedStnRepository({ApiService? apiService})
      : _api = apiService ?? Get.find<ApiService>();

  /// Fetch page of received STNs using search-receive-internalStockTransfer endpoint
  Future<({List<StnItem> items, int totalRecords, int totalPages})> fetchReceivedStns({
    required int page,
    required int limit,
    Map<String, dynamic>? queryFilters,
  }) async {
    try {
      final andList = <Map<String, dynamic>>[
        {
          'receiveDate': {'not': null},
        },
        {
          'status': {'codeValue': 'Received'},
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
          'InventoryTransaction': {
            'select': {
              'docType': true,
              'inventoryTransactionSerial': {
                'select': {
                  'serialNo': true,
                },
              },
            },
          },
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
              'internalStockSerial': true,
              'dispatchSerials': true,
              'receiveSerials': true,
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
            },
          },
        },
      };

      final res = await _api.postJson(Endpoints.searchReceiveStockTransfer(), body);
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
      debugPrint('[ReceivedStnRepository] fetchReceivedStns error: $e');
      return (items: <StnItem>[], totalRecords: 0, totalPages: 1);
    }
  }

  /// Fetch details of a received STN by ID
  Future<StnItem?> fetchStnDetails(String id) async {
    try {
      final body = <String, dynamic>{
        'page': 1,
        'limit': 25,
        'filters': {
          'AND': [
            {
              'id': id,
            },
            {
              'receiveDate': {'not': null},
            },
            {
              'status': {'codeValue': 'Received'},
            },
          ],
        },
        'include': {
          'InventoryTransaction': {
            'select': {
              'docType': true,
              'inventoryTransactionSerial': {
                'select': {
                  'serialNo': true,
                },
              },
            },
          },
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
              'internalStockSerial': true,
              'dispatchSerials': true,
              'receiveSerials': true,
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
            },
          },
        },
      };

      final res = await _api.postJson(Endpoints.searchReceiveStockTransfer(), body);
      if (res is Map && res['status'] == 'success') {
        final dataObj = res['data'];
        if (dataObj is Map) {
          final listRaw = dataObj['data'];
          if (listRaw is List && listRaw.isNotEmpty && listRaw.first is Map) {
            return StnItem.fromJson(Map<String, dynamic>.from(listRaw.first));
          }
        }
      }
      return null;
    } catch (e) {
      debugPrint('[ReceivedStnRepository] fetchStnDetails error: $e');
      return null;
    }
  }
}
