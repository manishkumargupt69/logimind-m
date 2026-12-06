import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../models/mechanic_work_transfer_model.dart';

class MechanicWorkTransferRepository {
  final ApiService _apiService;

  MechanicWorkTransferRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  /// Fetches mechanics list for dropdowns (active mechanics).
  Future<List<MechanicMasterItem>> fetchMechanics({
    String? search,
    int page = 1,
    int limit = 50,
  }) async {
    try {
      final payload = {
        "sortOrder": "asc",
        "sortBy": "name",
        "limit": limit,
        "filters": {"isActive": true},
        "select": {"name": true, "id": true},
        "page": page,
        if (search != null && search.trim().isNotEmpty) "search": search.trim(),
      };

      final res = await _apiService.postJson(Endpoints.searchMechanic(), payload);

      if (res != null && res['status'] == 'success') {
        final dataObj = res['data'];
        if (dataObj is Map && dataObj['data'] is List) {
          final list = dataObj['data'] as List;
          return list
              .whereType<Map>()
              .map((item) => MechanicMasterItem.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        }
      }
      return [];
    } catch (e) {
      debugPrint('MechanicWorkTransferRepository.fetchMechanics error: $e');
      rethrow;
    }
  }

  /// Fetches tasks currently assigned to a specific mechanic.
  Future<({List<MechanicTaskItem> tasks, int total})> fetchMechanicTasks({
    required String mechanicId,
    String search = '',
    int page = 1,
    int limit = 100,
  }) async {
    try {
      final payload = {
        "mechanicId": mechanicId,
        "search": search.trim(),
        "page": page,
        "limit": limit,
      };

      final res = await _apiService.postJson(Endpoints.mechanicTasks(), payload);

      if (res != null && res['status'] == 'success') {
        final dataObj = res['data'];
        if (dataObj is Map) {
          final tasksList = (dataObj['tasks'] as List?)
                  ?.whereType<Map>()
                  .map((taskJson) => MechanicTaskItem.fromJson(Map<String, dynamic>.from(taskJson)))
                  .toList() ??
              [];
          final rawTotal = dataObj['total'] ?? tasksList.length;
          final total = rawTotal is num ? rawTotal.toInt() : (int.tryParse(rawTotal.toString()) ?? tasksList.length);

          return (tasks: tasksList, total: total);
        }
      }

      throw Exception(res?['message'] ?? 'Failed to load mechanic tasks');
    } catch (e) {
      debugPrint('MechanicWorkTransferRepository.fetchMechanicTasks error: $e');
      rethrow;
    }
  }

  /// Reassigns multiple tasks from one mechanic to another.
  Future<({bool isSuccess, String message, BulkReassignResult? data})> bulkReassignMechanic({
    required List<String> assignmentIds,
    required String newMechanicId,
    String remarks = '',
  }) async {
    try {
      final payload = {
        "assignmentIds": assignmentIds,
        "newMechanicId": newMechanicId,
        "remarks": remarks.trim(),
      };

      final res = await _apiService.postJson(Endpoints.bulkReassignMechanic(), payload);

      if (res != null && res['status'] == 'success') {
        final dataObj = res['data'];
        BulkReassignResult? resultData;
        if (dataObj is Map) {
          resultData = BulkReassignResult.fromJson(Map<String, dynamic>.from(dataObj));
        }

        return (
          isSuccess: true,
          message: res['message']?.toString() ?? 'Tasks reassigned successfully',
          data: resultData,
        );
      }

      return (
        isSuccess: false,
        message: res?['message']?.toString() ?? 'Failed to reassign tasks',
        data: null,
      );
    } catch (e) {
      debugPrint('MechanicWorkTransferRepository.bulkReassignMechanic error: $e');
      return (
        isSuccess: false,
        message: 'An error occurred: $e',
        data: null,
      );
    }
  }
}
