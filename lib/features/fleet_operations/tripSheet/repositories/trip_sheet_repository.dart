import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../models/trip_sheet_model.dart';

class TripSheetRepository {
  final ApiService _apiService;

  TripSheetRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  /// Searches and fetches paginated trip sheets as TripSheetModel
  Future<PaginationResult<TripSheetModel>> fetchTripSheets({
    required int page,
    required int limit,
    required String sortBy,
    required String sortOrder,
    required String searchQuery,
    Map<String, dynamic> activeFilters = const {},
  }) async {
    final body = <String, dynamic>{
      "page": page,
      "limit": limit,
      "sortBy": sortBy,
      "sortOrder": sortOrder,
      "include": {
        "vehicle": {"select": {"id": true, "vehicleNumber": true}},
        "driver": {"select": {"id": true, "nameCode": true}},
        "status": {"select": {"id": true, "codeValue": true}},
        "branch": {"select": {"id": true, "nameCode": true}},
        "company": {"select": {"name": true}},
      },
    };

    if (searchQuery.trim().isNotEmpty) {
      body["search"] = {"name":searchQuery.trim()};
    }

    if (activeFilters.isNotEmpty) {
      final filtersPayload = <String, dynamic>{};
      activeFilters.forEach((key, val) {
        if (val is Map && val.containsKey('value')) {
          filtersPayload[key] = val['value'];
        } else {
          filtersPayload[key] = val;
        }
      });
      if (filtersPayload.isNotEmpty) {
        body["filters"] = filtersPayload;
      }
    }

    final response = await _apiService.postJson(Endpoints.searchTripSheet(), body);
    if (response != null && response['status'] == 'success') {
      final List data = response["data"]?["data"] ?? [];
      final int totalPagesCount = response["data"]?["totalPages"] ?? 1;
      final int totalRecordsCount = response["data"]?["totalRecords"] ?? data.length;
      final items = data.map((e) => TripSheetModel.fromJson(Map<String, dynamic>.from(e))).toList();
      return PaginationResult<TripSheetModel>(
        items: items,
        totalPages: totalPagesCount,
        totalRecords: totalRecordsCount,
      );
    } else {
      throw Exception(response?['message'] ?? 'Failed to load trip sheets');
    }
  }

  /// Saves or updates a trip sheet
  Future<dynamic> saveTripSheet({
    required Map<String, dynamic> body,
    bool isEdit = false,
    String? editingId,
  }) async {
    if (isEdit && editingId != null) {
      return await _apiService.putJson(Endpoints.updateTripSheet(editingId), body);
    } else {
      return await _apiService.postJson(Endpoints.addTripSheet(), body);
    }
  }
}
