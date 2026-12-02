import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../models/material_request_model.dart';

class MaterialRequestRepository {
  final ApiService _apiService;

  MaterialRequestRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  /// Searches and returns paginated list of material requests
  Future<PaginationResult<MaterialRequestModel>> fetchMaterialRequests({
    required int page,
    required int limit,
    required String sortBy,
    required String sortOrder,
    required String searchQuery,
    Map<String, dynamic> activeFilters = const {},
  }) async {
    final body = <String, dynamic>{
      'page': page,
      'limit': limit,
      'sortBy': sortBy,
      'sortOrder': sortOrder,
      'filters': activeFilters.isNotEmpty ? activeFilters : {},
      'select': {
        'id': true,
        'mrNumber': true,
        'mrDate': true,
        'requestType': true,
        'jobSheetId': true,
        'ormId': true,
        'vehicleId': true,
        'employeeId': true,
        'storeId': true,
        'remarks': true,
        'statusId': true,
        'submit': true,
        'branchId': true,
        'totalRequestedQty': true,
        'totalApprovedQty': true,
        'totalIssuedQty': true,
        'totalConsumedQty': true,
        'totalReturnedQty': true,
        'clientId': true,
        'createdByRole': true,
        'createdBy': true,
        'createdAt': true,
        'updateBy': true,
        'updateAt': true,
        'companyId': true,
        'orm': {
          'select': {'ormNumber': true}
        },
        'jobSheet': {
          'select': {'jobSheetNumber': true}
        },
        'employee': {
          'select': {'fullName': true}
        },
        'vehicle': {
          'select': {'id': true, 'vehicleNumber': true}
        },
        'store': {
          'select': {'storeName': true}
        },
        'status': {
          'select': {'codeValue': true}
        },
        'company': {
          'select': {'nameCode': true, 'name': true}
        }
      }
    };

    if (searchQuery.trim().isNotEmpty) {
      body['search'] = {'name': searchQuery.trim()};
    }

    try {
      final response = await _apiService.postJson(
        Endpoints.searchMaterialRequest(),
        body,
      );

      if (response != null && response['status'] == 'success') {
        final dataObj = response['data'];
        if (dataObj is Map) {
          final totalRecs = dataObj['totalRecords'] ?? dataObj['total'] ?? 0;
          final totalPgs = dataObj['totalPages'] ?? 1;

          List<MaterialRequestModel> fetchedItems = [];
          final rawList = dataObj['data'];
          if (rawList is List) {
            for (var item in rawList) {
              if (item is Map) {
                fetchedItems.add(
                  MaterialRequestModel.fromJson(Map<String, dynamic>.from(item)),
                );
              }
            }
          }

          return PaginationResult(
            items: fetchedItems,
            totalPages: totalPgs,
            totalRecords: totalRecs,
          );
        }
      }

      throw Exception(response?['message'] ?? 'Failed to load Material Requests');
    } catch (e) {
      debugPrint('MaterialRequestRepository.fetchMaterialRequests error: $e');
      rethrow;
    }
  }

  /// Fetches detailed MR data by ID for view or edit
  Future<Map<String, dynamic>?> fetchMaterialRequestDetails(
    String id, {
    Map<String, dynamic>? customSelect,
  }) async {
    final selectPayload = customSelect ??
        {
          "select": {
            "id": true,
            "mrNumber": true,
            "mrDate": true,
            "requestType": true,
            "jobSheetId": true,
            "vehicleId": true,
            "employeeId": true,
            "ormId": true,
            "storeId": true,
            "remarks": true,
            "statusId": true,
            "submit": true,
            "branchId": true,
            "totalRequestedQty": true,
            "clientId": true,
            "createdByRole": true,
            "createdBy": true,
            "createdAt": true,
            "updateBy": true,
            "updateAt": true,
            "branch": {
              "select": {"id": true, "nameCode": true, "branchName": true}
            },
            "store": {
              "select": {"id": true, "storeName": true}
            },
            "status": {
              "select": {"codeValue": true}
            },
            "employee": {
              "select": {"id": true, "fullName": true}
            },
            "vehicle": {
              "select": {"id": true, "vehicleNumber": true}
            },
            "orm": {
              "select": {"id": true, "ormNumber": true}
            },
            "jobSheet": {
              "select": {"id": true, "jobSheetNumber": true}
            },
            "materialRequestDetails": {
              "select": {
                "id": true,
                "materialRequestId": true,
                "itemName": true,
                "itemDescription": true,
                "requestedQty": true,
                "isIssued": true,
                "totalAmount": true,
                "stockStatusId": true,
                "inventoryStatusId": true,
                "uom": true,
                "remarks": true,
                "needDate": true,
                "itemGroupId": true,
                "itemSubGroupId": true,
                "itemId": true,
                "itemGroup": {
                  "select": {"id": true, "nameCode": true, "itemGroupName": true}
                },
                "itemSubGroup": {
                  "select": {"id": true, "nameCode": true, "itemSubGroupName": true}
                },
                "item": {
                  "select": {
                    "id": true,
                    "nameCode": true,
                    "itemCode": true,
                    "uom": true,
                    "itemName": true
                  }
                },
                "stockStatus": {
                  "select": {"id": true, "nameCode": true}
                },
                "inventoryStatus": {
                  "select": {"id": true, "nameCode": true}
                }
              }
            }
          }
        };

    try {
      final response = await _apiService.postJson(
        Endpoints.detailsMaterialRequest(id),
        selectPayload,
      );

      if (response != null && response['status'] == 'success') {
        return (response['data']?['data'] ?? response['data']) as Map<String, dynamic>?;
      }
      throw Exception(response?['message'] ?? 'Failed to load details data.');
    } catch (e) {
      debugPrint('MaterialRequestRepository.fetchMaterialRequestDetails error: $e');
      rethrow;
    }
  }

  /// Adds or Updates a Material Request
  Future<dynamic> saveOrSubmitMR({
    required Map<String, dynamic> payload,
    String? editId,
  }) async {
    try {
      if (editId != null) {
        return await _apiService.putJson(
          Endpoints.updateMaterialRequest(editId),
          payload,
        );
      } else {
        return await _apiService.postJson(
          Endpoints.addMaterialRequest(),
          payload,
        );
      }
    } catch (e) {
      debugPrint('MaterialRequestRepository.saveOrSubmitMR error: $e');
      rethrow;
    }
  }
}
