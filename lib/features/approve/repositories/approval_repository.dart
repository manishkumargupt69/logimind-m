import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/local_storage/storage_helper.dart';
import '../models/approval_model.dart';
import '../models/details_model.dart';

class ApprovalRepository {
  final ApiService _apiService;

  ApprovalRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  /// Fetches paginated approvals for either Pending or Workflow History
  Future<PaginationResult<ApprovalModel>> fetchApprovals({
    required int page,
    required int limit,
    required bool isPending,
    String? searchQuery,
    String sortBy = 'createdAt',
    String sortOrder = 'desc',
    Map<String, dynamic> activeFilters = const {},
  }) async {
    try {
      final roleId = await StorageHelper.getSelectedRoleId();
      final statusFilter = isPending ? "Pending" : {"not": "Pending"};

      final payload = {
        "page": page,
        "limit": limit,
        "search": (searchQuery?.trim().isNotEmpty ?? false) ? {"name": searchQuery!.trim()} : "",
        "sortBy": sortBy,
        "sortOrder": sortOrder,
        "filters": {
          "status": statusFilter,
          "role.roleId": roleId ?? "",
          ...activeFilters,
        },
        "include": {
          "department": {
            "select": {"nameCode": true}
          },
          "documentType": {
            "select": {"codeValue": true}
          },
          "role": {
            "include": {
              "role": {
                "select": {"nameCode": true}
              }
            }
          }
        }
      };

      final response = await _apiService.postJson(Endpoints.searchApproval(), payload);

      if (response != null && response['status'] == 'success') {
        final data = response['data'];
        if (data != null) {
          final List list = data['data'] ?? [];
          final items = list
              .whereType<Map<String, dynamic>>()
              .map((e) => ApprovalModel.fromJson(e))
              .toList();

          return PaginationResult<ApprovalModel>(
            items: items,
            totalPages: data['totalPages'] ?? 1,
            totalRecords: data['totalRecords'] ?? 0,
          );
        }
      }

      throw Exception(response?['message'] ?? 'Failed to load approvals');
    } catch (e) {
      debugPrint('ApprovalRepository.fetchApprovals error: $e');
      rethrow;
    }
  }

  /// Fetches detailed approval data by ID
  Future<ApprovalModel?> fetchApprovalDetails(String id, {bool isWorkflowLog = false}) async {
    try {
      final roleId = await StorageHelper.getSelectedRoleId();
      final statusFilter = isWorkflowLog ? {"not": "Pending"} : "Pending";

      final payload = {
        "page": 1,
        "limit": 25,
        "filters": {"status": statusFilter, "role.roleId": roleId ?? ""},
        "select": {
          "id": true,
          "status": true,
          "level": true,
          "createdByRole": true,
          "documentName": true,
          "amount": true,
          "approvedAmount": true,
          "approvedBy": true,
          "approvedAt": true,
          "rejectedBy": true,
          "rejectedAt": true,
          "remarks": true,
          "jobSheetId": true,
          "materialRequestId": true,
          "clientId": true,
          "createdBy": true,
          "createdAt": true,
          "department": {
            "select": {"nameCode": true}
          },
          "documentType": {
            "select": {"codeValue": true}
          },
          "role": {
            "select": {
              "role": {
                "select": {"nameCode": true}
              }
            }
          }
        }
      };

      final response = await _apiService.postJson(Endpoints.detailsApproval(id), payload);

      if (response != null && response['status'] == 'success') {
        final data = response['data']?['data'];
        if (data != null) {
          if (data is List && data.isNotEmpty) {
            return ApprovalModel.fromJson(data[0] as Map<String, dynamic>);
          } else if (data is Map<String, dynamic>) {
            return ApprovalModel.fromJson(data);
          }
        }
      }
      return null;
    } catch (e) {
      debugPrint('ApprovalRepository.fetchApprovalDetails error: $e');
      rethrow;
    }
  }

  /// Fetches material requirements for a Job Sheet
  Future<List<MaterialRequirement>> fetchJobSheetMaterials(String jobSheetId) async {
    try {
      final payload = {
        "select": {
          "locationId": true,
          "locationName": true,
          "materialRequirements": {
            "where": {"status": "Pending"},
            "include": {
              "itemGroup": {
                "select": {"id": true, "itemGroupName": true, "nameCode": true}
              },
              "itemSubGroup": {
                "select": {"id": true, "nameCode": true}
              },
              "item": {
                "select": {"nameCode": true, "itemName": true, "id": true}
              }
            },
            "orderBy": {"lineNo": "asc"}
          }
        }
      };

      final response = await _apiService.postJson(Endpoints.detailsJobSheet(jobSheetId), payload);

      if (response != null && response['status'] == 'success') {
        final detailData = DetailModel.fromJson(response).data;
        return detailData.materialRequirements;
      }
      return [];
    } catch (e) {
      debugPrint('ApprovalRepository.fetchJobSheetMaterials error: $e');
      return [];
    }
  }

  /// Fetches material request details for a Material Request
  Future<List<MaterialRequirement>> fetchMaterialRequestDetails(String mrId) async {
    try {
      final payload = {
        "include": {
          "department": {
            "select": {"id": true, "nameCode": true, "name": true}
          },
          "store": {
            "select": {"id": true, "storeName": true}
          },
          "itemGroup": {
            "select": {"id": true, "nameCode": true, "itemGroupName": true}
          },
          "materialRequestDetails": {
            "include": {
              "itemSubGroup": {
                "select": {"id": true, "nameCode": true, "itemSubGroupName": true}
              },
              "item": {
                "select": {"id": true, "nameCode": true, "itemCode": true, "uom": true, "itemName": true, "itemDescription": true}
              }
            }
          }
        }
      };

      final response = await _apiService.postJson(Endpoints.detailsMaterialRequest(mrId), payload);

      if (response != null && response['status'] == 'success') {
        final mrDetails = response['data']?['data']?['materialRequestDetails'] as List? ?? [];
        return mrDetails.whereType<Map<String, dynamic>>().map((e) {
          return MaterialRequirement(
            id: e['id']?.toString(),
            requiredQty: (e['requestedQty'] is num) ? (e['requestedQty'] as num).toDouble() : double.tryParse(e['requestedQty']?.toString() ?? '0'),
            availableQty: 0,
            item: Item(nameCode: e['item']?['nameCode']?.toString()),
          );
        }).toList();
      }
      return [];
    } catch (e) {
      debugPrint('ApprovalRepository.fetchMaterialRequestDetails error: $e');
      return [];
    }
  }

  /// Submits an approval or rejection
  Future<({bool isSuccess, String message})> processApproval({
    required String id,
    required String status,
    required String remarks,
    double? approvedAmount,
    List<Map<String, dynamic>>? materialApprovals,
  }) async {
    try {
      final Map<String, dynamic> payload = {
        "remarks": remarks,
      };

      if (approvedAmount != null) {
        payload["approvedAmount"] = approvedAmount;
      }

      if (materialApprovals != null && materialApprovals.isNotEmpty) {
        payload["materialApprovals"] = materialApprovals;
      }

      final Uri endpoint = status.toLowerCase() == 'approved'
          ? Endpoints.approveApproval(id)
          : Endpoints.rejectApproval(id);

      final response = await _apiService.putJson(endpoint, payload);

      if (response != null) {
        final statusVal = response['status']?.toString().toLowerCase();
        final isSuccess = statusVal == 'success';
        final message = response['message']?.toString() ??
            (isSuccess ? 'Status updated successfully' : 'Failed to update status');

        return (isSuccess: isSuccess, message: message);
      }

      return (isSuccess: false, message: 'No response from server');
    } catch (e) {
      debugPrint('ApprovalRepository.processApproval error: $e');
      return (isSuccess: false, message: e.toString());
    }
  }
}
