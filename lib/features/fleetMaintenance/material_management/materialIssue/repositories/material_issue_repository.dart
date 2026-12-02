import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../models/material_issue_model.dart';

class MaterialIssueRepository {
  final ApiService _apiService;

  MaterialIssueRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  /// Searches and fetches paginated material issue headers
  Future<PaginationResult<MaterialIssueModel>> fetchMaterials({
    required int page,
    required int limit,
    required String selectedCategory,
    required String sortBy,
    required String sortOrder,
    required String searchQuery,
    Map<String, dynamic> activeFilters = const {},
  }) async {
    final Map<String, dynamic> selectPayload = {
      "id": true,
      "mrNumber": true,
      "mrDate": true,
      "requestType": true,
      "jobSheetId": true,
      "ormId": true,
      "vehicleId": true,
      "employeeId": true,
      "storeId": true,
      "remarks": true,
      "statusId": true,
      "submit": true,
      "branchId": true,
      "totalRequestedQty": true,
      "totalApprovedQty": true,
      "totalIssuedQty": true,
      "totalConsumedQty": true,
      "totalReturnedQty": true,
      "clientId": true,
      "createdByRole": true,
      "createdBy": true,
      "createdAt": true,
      "updateBy": true,
      "updateAt": true,
      "companyId": true,
      "orm": {"select": {"ormNumber": true}},
      "jobSheet": {"select": {"jobSheetNumber": true}},
      "employee": {"select": {"fullName": true}},
      "vehicle": {
        "select": {"id": true, "vehicleNumber": true}
      },
      "store": {
        "select": {"storeName": true}
      },
      "status": {
        "select": {"codeValue": true}
      },
      "company": {
        "select": {"nameCode": true, "name": true}
      }
    };

    Map<String, dynamic> filters = {};

    if (selectedCategory == 'Issue') {
      filters = {
        "OR": [
          {
            "status": {
              "codeValue": {
                "in": ["Approved", "Partially Issued"],
                "mode": "insensitive"
              }
            }
          },
          {
            "totalIssuedQty": {"lt": "totalApprovedQty"}
          }
        ]
      };
    } else if (selectedCategory == 'Consume' || selectedCategory == 'Return') {
      filters = {
        "status": {
          "codeValue": {
            "in": ["Consumed", "Partially Consumed", "Issued", "Partially Issued", "Partially Returned"],
            "mode": "insensitive"
          }
        }
      };
    } else if (selectedCategory == 'Completed') {
      filters = {
        "status": {
          "codeValue": {
            "in": ["Returned", "Closed"],
            "mode": "insensitive"
          }
        }
      };
    }

    if (activeFilters.isNotEmpty) {
      filters.addAll(activeFilters);
    }

    final payload = {
      "page": page,
      "limit": limit,
      "sortBy": sortBy,
      "sortOrder": sortOrder,
      "search": searchQuery.trim().isNotEmpty ? {"name": searchQuery.trim()} : "",
      "select": selectPayload,
      "filters": filters
    };

    try {
      final res = await _apiService.postJson(Endpoints.searchMaterialRequest(), payload);
      if (res != null && res['status'] == 'success') {
        final dataObj = res['data'];
        final totalRecs = dataObj['totalRecords'] ?? 0;
        final totalPgs = dataObj['totalPages'] ?? 1;

        final List parentList = dataObj['data'] ?? [];
        final fetchedItems = parentList.map((e) => MaterialIssueModel.fromJson(e)).toList();

        return PaginationResult(
          items: fetchedItems,
          totalPages: totalPgs,
          totalRecords: totalRecs,
        );
      }
      throw Exception(res?['message'] ?? 'Failed to fetch materials');
    } catch (e) {
      debugPrint('MaterialIssueRepository.fetchMaterials error: $e');
      rethrow;
    }
  }

  /// Fetches material request details for issue/consume/return dialog/action screen
  Future<List<MaterialIssueDetailModel>> fetchMaterialDetails(String mrHeaderId) async {
    final payload = {
      "select": {
        "id": true,
        "mrNumber": true,
        "mrDate": true,
        "requestType": true,
        "jobSheetId": true,
        "ormId": true,
        "vehicleId": true,
        "employeeId": true,
        "storeId": true,
        "remarks": true,
        "statusId": true,
        "submit": true,
        "branchId": true,
        "totalRequestedQty": true,
        "totalApprovedQty": true,
        "totalIssuedQty": true,
        "totalConsumedQty": true,
        "totalReturnedQty": true,
        "materialRequestDetails": {
          "select": {
            "id": true,
            "itemName": true,
            "itemDescription": true,
            "requestedQty": true,
            "approvedQty": true,
            "issuedQty": true,
            "consumedQty": true,
            "returnedQty": true,
            "isIssued": true,
            "totalAmount": true,
            "stockStatus": {"select": {"id": true, "status": true}},
            "inventoryStatus": {"select": {"id": true, "status": true}},
            "uom": true,
            "remarks": true,
            "needDate": true,
            "issuedBy": true,
            "item": {"select": {"id": true, "serialNumber": true, "itemCode": true}}
          }
        },
        "orm": {"select": {"ormNumber": true}},
        "jobSheet": {"select": {"jobSheetNumber": true}},
        "employee": {"select": {"fullName": true}},
        "vehicle": {"select": {"id": true, "vehicleNumber": true}},
        "store": {"select": {"storeName": true}},
        "status": {"select": {"codeValue": true}},
        "company": {"select": {"nameCode": true, "name": true}}
      },
      "filters": {
        "status": {
          "codeValue": {
            "in": ["Approved", "Partially Issued", "Issued", "Partially Consumed", "Partially Returned"],
            "mode": "insensitive"
          }
        }
      }
    };

    try {
      final res = await _apiService.postJson(Endpoints.detailsMaterialRequest(mrHeaderId), payload);
      if (res != null && res['status'] == 'success') {
        final parentData = res['data']?['data'] ?? res['data'];
        final List details = parentData['materialRequestDetails'] as List? ?? [];
        return details.map((d) => MaterialIssueDetailModel.fromJson(d, parentData)).toList();
      }
      throw Exception(res?['message'] ?? 'Failed to fetch items');
    } catch (e) {
      debugPrint('MaterialIssueRepository.fetchMaterialDetails error: $e');
      rethrow;
    }
  }

  /// Fetches on-hand inventory stock quantities for given detail items
  Future<Map<String, double>> fetchOnHandInventory({
    required List<MaterialIssueDetailModel> items,
    required String storeId,
  }) async {
    final Map<String, double> stockMap = {};

    final List<Map<String, dynamic>> orFilters = items
        .where((i) => i.itemId != null && i.stockStatusId != null && i.inventoryStatusId != null)
        .map((i) => {
              "itemId": i.itemId,
              "stockStatusId": i.stockStatusId,
              "inventoryStatusId": i.inventoryStatusId,
            })
        .toList();

    if (orFilters.isEmpty) return stockMap;

    final int dynamicLimit = items.length * 2;

    final inventoryPayload = {
      "page": 1,
      "limit": dynamicLimit,
      "sortBy": "locationId",
      "sortOrder": "desc",
      "select": {
        "itemId": true,
        "stockStatusId": true,
        "inventoryStatusId": true,
        "stockQty": true,
      },
      "filters": {"storeId": storeId, "OR": orFilters}
    };

    try {
      final invRes = await _apiService.postJson(Endpoints.searchOnHandInventory(), inventoryPayload);
      if (invRes != null && invRes['status'] == 'success') {
        final List invData = invRes['data']?['data'] ?? [];
        for (var inv in invData) {
          final matchingItem = items.firstWhereOrNull((i) =>
              i.itemId == inv['itemId'] &&
              i.stockStatusId == inv['stockStatusId'] &&
              i.inventoryStatusId == inv['inventoryStatusId']);
          if (matchingItem != null) {
            final rawQty = inv['stockQty']?.toString() ?? '';
            stockMap[matchingItem.id] = double.tryParse(rawQty) ?? 0.0;
          }
        }
      }
      return stockMap;
    } catch (e) {
      debugPrint('MaterialIssueRepository.fetchOnHandInventory error: $e');
      return stockMap;
    }
  }

  /// Issue Material
  Future<dynamic> issueMaterial(Map<String, dynamic> payload) async {
    try {
      return await _apiService.postJson(Endpoints.issueMrMaterial(), payload);
    } catch (e) {
      debugPrint('MaterialIssueRepository.issueMaterial error: $e');
      rethrow;
    }
  }

  /// Return Material
  Future<dynamic> returnMaterial(Map<String, dynamic> payload) async {
    try {
      return await _apiService.postJson(Endpoints.returnMrMaterial(), payload);
    } catch (e) {
      debugPrint('MaterialIssueRepository.returnMaterial error: $e');
      rethrow;
    }
  }

  /// Consume Material
  Future<dynamic> consumeMaterial(Map<String, dynamic> payload) async {
    try {
      return await _apiService.postJson(Endpoints.consumeMrMaterial(), payload);
    } catch (e) {
      debugPrint('MaterialIssueRepository.consumeMaterial error: $e');
      rethrow;
    }
  }
}
