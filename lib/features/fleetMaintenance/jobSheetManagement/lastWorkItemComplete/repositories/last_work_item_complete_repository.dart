import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../models/last_work_item_complete_model.dart';

class LastWorkItemCompleteRepository {
  final ApiService _apiService;

  LastWorkItemCompleteRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  /// Fetches paginated completed work items for a given vehicle.
  Future<PaginationResult<LastWorkItemCompleteModel>> fetchWorkItems({
    required int page,
    required int limit,
    required String vehicleId,
    String? searchQuery,
    String sortBy = 'currentDate',
    String sortOrder = 'desc',
    Map<String, dynamic> activeFilters = const {},
  }) async {
    if (vehicleId.isEmpty) {
      return const PaginationResult(
        items: [],
        totalPages: 1,
        totalRecords: 0,
      );
    }

    try {
      final payload = {
        "page": page,
        "limit": limit,
        "sortBy": sortBy,
        "sortOrder": sortOrder,
        "search": (searchQuery?.trim().isNotEmpty ?? false) ? {"name": searchQuery!.trim()} : "",
        "include": {
          "jobSheet": {"select": {"jobSheetNumber": true}},
          "workItem": {"select": {"itemName": true}}
        },
        "filters": {
          "vehicleId": vehicleId,
          ...activeFilters
        }
      };

      final response = await _apiService.postJson(
        Endpoints.searchWorkItems(),
        payload,
      );

      if (response != null && response['status'] == 'success') {
        final apiResponse = LastWorkItemCompleteResponse.fromJson(response);
        if (apiResponse.data != null) {
          return PaginationResult(
            items: apiResponse.data!.data,
            totalPages: (apiResponse.data!.total / limit).ceil(),
            totalRecords: apiResponse.data!.total,
          );
        }
      }

      throw Exception(response?['message'] ?? 'Failed to fetch work items');
    } catch (e) {
      debugPrint('LastWorkItemCompleteRepository.fetchWorkItems error: $e');
      rethrow;
    }
  }
}
