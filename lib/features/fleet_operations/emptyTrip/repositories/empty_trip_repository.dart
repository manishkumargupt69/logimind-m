import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../models/empty_trip_model.dart';

class EmptyTripRepository {
  final ApiService _apiService;

  EmptyTripRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  /// Searches and fetches paginated empty trips using the exact specified JSON payload
  Future<PaginationResult<EmptyTripModel>> fetchEmptyTrips({
    required int page,
    required int limit,
    required String sortBy,
    required String sortOrder,
    String searchQuery = '',
    Map<String, dynamic> activeFilters = const {},
  }) async {
    final filters = <String, dynamic>{"loadStatus": "EMPTY"};

    if (activeFilters.isNotEmpty) {
      activeFilters.forEach((key, val) {
        if (val is Map && val.containsKey('value')) {
          filters[key] = val['value'];
        } else {
          filters[key] = val;
        }
      });
    }

    final body = {
      "page": page,
      "limit": limit,
      "sortBy": sortBy,
      "sortOrder": sortOrder,
      "filters": filters,
      if (searchQuery.trim().isNotEmpty) "search": {"name": searchQuery.trim()},
      "include": {
        "vehicle": {"select": {"id": true, "vehicleNumber": true, "vehicleTypeId": true}},
        "driver": {"select": {"id": true, "nameCode": true}},
        "status": {"select": {"id": true, "codeValue": true}},
        "route": {"select": {"id": true, "name": true}},
        "tripSheet": {"select": {"id": true, "tripSheetNumber": true}},
        "company": {"select": {"name": true}}
      }
    };

    final response = await _apiService.postJson(Endpoints.searchTrip(), body);
    if (response != null && response['status'] == 'success') {
      final List data = response["data"]?["data"] ?? [];
      final int totalPg = response["data"]?["totalPages"] ?? 1;
      final int totalRec = response["data"]?["totalRecords"] ?? (totalPg * limit);
      final items = data.map((i) => EmptyTripModel.fromJson(i)).toList();
      return PaginationResult<EmptyTripModel>(
        items: items,
        totalPages: totalPg,
        totalRecords: totalRec,
      );
    }
    return const PaginationResult(items: [], totalPages: 1, totalRecords: 0);
  }

  /// Fetches form data: vehicle types
  Future<List<Map<String, dynamic>>> fetchFormData() async {
    try {
      final response = await _apiService.postJson(Endpoints.searchVehicleType(), {
        "sortBy": "vehicleType",
        "sortOrder": "asc",
        "select": {"vehicleType": true, "id": true}
      });

      if (response != null && response['status'] == 'success') {
        return List<Map<String, dynamic>>.from(response['data']['data'] ?? []);
      }
    } catch (e) {
      debugPrint("Error fetching empty trip form data: $e");
    }
    return [];
  }

  /// Saves or updates an empty trip
  Future<dynamic> saveEmptyTrip({
    required Map<String, dynamic> body,
    bool isEdit = false,
    String? editingId,
  }) async {
    if (isEdit && editingId != null) {
      return await _apiService.putJson(Endpoints.updateEmptyTrip(editingId), body);
    } else {
      return await _apiService.postJson(Endpoints.allocateEmptyTrip(), body);
    }
  }

  /// Cancels an empty trip
  Future<dynamic> cancelTrip(String id, {String reason = "cancel"}) async {
    return await _apiService.putJson(Endpoints.cancelEmptyTrip(id), {"reason": reason});
  }

  /// Releases an empty trip
  Future<dynamic> releaseTrip(String id) async {
    return await _apiService.putJson(Endpoints.releaseEmptyTrip(id), {});
  }

  /// Sets start date for an empty trip
  Future<dynamic> setTripStartDate(String id, DateTime date, String remark) async {
    final body = {
      "startDate": date.toUtc().toIso8601String(),
      "remark": remark,
    };
    return await _apiService.putJson(Endpoints.setTripStartDate(id), body);
  }

  /// Sets end date for an empty trip
  Future<dynamic> setTripEndDate(String id, DateTime date, String remark) async {
    final body = {
      "endDate": date.toUtc().toIso8601String(),
      "remark": remark,
    };
    return await _apiService.putJson(Endpoints.setTripEndDate(id), body);
  }

  /// Fetches trip details by ID
  Future<EmptyTripModel?> fetchTripDetails(String id) async {
    final body = {
      "include": {
        "vehicle": {"select": {"vehicleNumber": true, "id": true, "vehicleTypeId": true, "vehicleTypeName": true}},
        "driver": {"select": {"nameCode": true, "id": true}},
        "status": {"select": {"codeValue": true, "id": true}},
        "route": {"select": {"name": true, "id": true}},
        "tripSheet": {"select": {"tripSheetNumber": true, "id": true}},
        "company": {"select": {"name": true}}
      }
    };
    final response = await _apiService.postJson(Endpoints.detailsTrip(id), body);
    if (response != null && response['status'] == 'success') {
      final Map<String, dynamic> data = response['data']['data'] ?? response['data'] ?? {};
      return EmptyTripModel.fromJson(data);
    }
    return null;
  }
}
