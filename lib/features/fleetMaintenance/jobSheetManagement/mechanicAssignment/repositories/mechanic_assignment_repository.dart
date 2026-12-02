import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../models/mechanic_assignment_model.dart';

class MechanicAssignmentRepository {
  final ApiService _apiService;

  MechanicAssignmentRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  /// Fetches job sheet work items for mechanic assignment or reassignment.
  Future<({List<JobSheetWorkItem> items, int totalRecords, int totalPages})> fetchJobSheetWorkItems({
    required int page,
    required int limit,
    required String workItemId,
    String searchQuery = '',
    String sortBy = 'createdAt',
    String sortOrder = 'desc',
    Map<String, dynamic> activeFilters = const {},
    bool isReassignMode = false,
  }) async {
    try {
      final Map<String, dynamic> payload = {
        "page": page,
        "limit": limit,
        "sortBy": sortBy,
        "sortOrder": sortOrder,
        "search": searchQuery.trim().isNotEmpty ? searchQuery.trim() : "",
        "workItemId": workItemId,
        "filters": activeFilters,
        "include": {
          "workGroup": {
            "select": {
              "itemWorkSubGroup": {
                "select": {"codeValue": true}
              }
            }
          },
          "jobSheet": {
            "select": {
              "id": true,
              "jobSheetNumber": true,
              "vehicleNumber": true,
            }
          },
          "workItem": {
            "select": {"itemName": true}
          }
        }
      };

      if (isReassignMode) {
        payload["reAssign"] = true;
      }

      final res = await _apiService.postJson(Endpoints.jobSheetByWorkItem(), payload);

      if (res != null && res['status'] == 'success') {
        final dataObj = res['data'];
        if (dataObj is Map) {
          final rawTotal = dataObj['total'] ?? dataObj['totalRecords'] ?? 0;
          final totalRecords = (rawTotal is num)
              ? rawTotal.toInt()
              : (int.tryParse(rawTotal?.toString() ?? '') ?? 0);
          final totalPages = (totalRecords > 0) ? (totalRecords / limit).ceil() : 1;
          final list = dataObj['data'] as List?;
          final items = list?.map((jobSheetJson) => JobSheetWorkItem.fromJson(jobSheetJson)).toList() ?? [];

          return (
            items: items,
            totalRecords: totalRecords,
            totalPages: totalPages,
          );
        }
      }

      throw Exception(res?['message'] ?? 'Failed to load job sheets');
    } catch (e) {
      debugPrint('MechanicAssignmentRepository.fetchJobSheetWorkItems error: $e');
      rethrow;
    }
  }

  /// Assigns mechanics to job sheets.
  Future<({bool isSuccess, String message})> assignMechanics({
    required List<String> jobSheetIds,
    required String? workItemId,
    required List<String> mechanicIds,
  }) async {
    try {
      final payload = {
        "assignments": jobSheetIds.map((sheetId) {
          return {
            "jobSheetId": sheetId,
            "workItemId": workItemId,
            "mechanics": mechanicIds.map((mechanicId) {
              return {
                "mechanicId": mechanicId,
              };
            }).toList(),
          };
        }).toList(),
      };

      final res = await _apiService.postJson(Endpoints.assignMechanic(), payload);

      if (res != null && res['status'] == 'success') {
        return (
          isSuccess: true,
          message: res['message']?.toString() ?? "Mechanic assigned successfully",
        );
      }

      return (
        isSuccess: false,
        message: res?['message']?.toString() ?? "Failed to assign mechanic",
      );
    } catch (e) {
      debugPrint('MechanicAssignmentRepository.assignMechanics error: $e');
      return (isSuccess: false, message: 'An error occurred: $e');
    }
  }

  /// Submits FAB reassignment of mechanics.
  Future<({bool isSuccess, String message})> submitFABReassignment({
    required String? jobSheetId,
    required String? workItemId,
    required List<String> mechanicIds,
    String? remark,
  }) async {
    try {
      final payload = {
        "jobSheetId": jobSheetId,
        "workItemId": workItemId,
        "mechanics": mechanicIds.map((id) => {"mechanicId": id}).toList(),
        if (remark != null && remark.trim().isNotEmpty) "remark": remark.trim(),
      };

      final res = await _apiService.postJson(Endpoints.addMechanic(), payload);

      if (res != null && res['status'] == 'success') {
        return (
          isSuccess: true,
          message: res['message']?.toString() ?? "Mechanics assigned successfully",
        );
      }

      return (
        isSuccess: false,
        message: res?['message']?.toString() ?? "Failed to assign mechanics",
      );
    } catch (e) {
      debugPrint('MechanicAssignmentRepository.submitFABReassignment error: $e');
      return (isSuccess: false, message: 'An error occurred: $e');
    }
  }

  /// Submits single mechanic reassignment.
  Future<({bool isSuccess, String message})> submitReassignment({
    required String assignmentId,
    required String mechanicId,
    required String reason,
  }) async {
    try {
      final payload = {
        "assignmentId": assignmentId,
        "mechanicId": mechanicId,
        "reason": reason,
      };

      final res = await _apiService.postJson(Endpoints.reassignMechanic(), payload);

      if (res != null && res['status'] == 'success') {
        return (
          isSuccess: true,
          message: res['message']?.toString() ?? "Mechanic reassigned successfully",
        );
      }

      return (
        isSuccess: false,
        message: res?['message']?.toString() ?? "Failed to reassign mechanic",
      );
    } catch (e) {
      debugPrint('MechanicAssignmentRepository.submitReassignment error: $e');
      return (isSuccess: false, message: 'An error occurred: $e');
    }
  }
}
