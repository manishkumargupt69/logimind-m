import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/features/operations/planning/tripPlanning/models/tripPlanningModels.dart';
import '../filter/trip_execution_filter.dart';

class TripExecutionRepository {
  final ApiService _apiService;

  TripExecutionRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  /// Fetches paginated trip records for trip execution.
  Future<PaginationResult<TripPlanningRecord>> fetchTrips({
    required int page,
    required int limit,
    required String sortBy,
    required String sortOrder,
    required String selectedStatusTab,
    required bool showCancelled,
    Map<String, dynamic>? activeFilters,
  }) async {
    try {
      final payload = TripExecutionFilter.buildFetchPayload(
        page: page,
        limit: limit,
        sortBy: sortBy,
        sortOrder: sortOrder,
        selectedStatusTab: selectedStatusTab,
        showCancelled: showCancelled,
        activeFilters: activeFilters,
      );

      final response = await _apiService.postJson(Endpoints.searchTrip(), payload);

      if (response != null && response['status'] == 'success') {
        final searchResponse = TripPlanningSearchResponse.fromJson(response);
        final data = searchResponse.data;

        if (data != null) {
          return PaginationResult<TripPlanningRecord>(
            items: data.data,
            totalPages: data.totalPages,
            totalRecords: data.totalRecords,
          );
        }
        return const PaginationResult<TripPlanningRecord>(
          items: [],
          totalPages: 1,
          totalRecords: 0,
        );
      } else {
        final msg = response?['message'] ?? 'Failed to load execution trips';
        throw Exception(msg);
      }
    } catch (e) {
      log('TripExecutionRepository.fetchTrips error: $e');
      rethrow;
    }
  }

  /// Starts a trip with start date and remark.
  Future<({bool isSuccess, String message})> startTrip({
    required String tripId,
    required DateTime startDate,
    required String remark,
  }) async {
    try {
      final body = {
        'startDate': startDate.toUtc().toIso8601String(),
        'remark': remark,
      };
      final response = await _apiService.putJson(Endpoints.setTripStartDate(tripId), body);
      if (response != null && response['status'] == 'success') {
        final msg = response['message']?.toString() ?? 'Trip started successfully';
        return (isSuccess: true, message: msg);
      } else {
        final msg = response?['message']?.toString() ?? 'Failed to start trip';
        return (isSuccess: false, message: msg);
      }
    } catch (e) {
      debugPrint('TripExecutionRepository.startTrip error: $e');
      return (isSuccess: false, message: 'Network Error: ${e.toString()}');
    }
  }

  /// Ends a trip with end date and remark.
  Future<({bool isSuccess, String message})> endTrip({
    required String tripId,
    required DateTime endDate,
    required String remark,
  }) async {
    try {
      final body = {
        'endDate': endDate.toUtc().toIso8601String(),
        'remark': remark,
      };
      final response = await _apiService.putJson(Endpoints.setTripEndDate(tripId), body);
      if (response != null && response['status'] == 'success') {
        final msg = response['message']?.toString() ?? 'Trip ended successfully';
        return (isSuccess: true, message: msg);
      } else {
        final msg = response?['message']?.toString() ?? 'Failed to end trip';
        return (isSuccess: false, message: msg);
      }
    } catch (e) {
      debugPrint('TripExecutionRepository.endTrip error: $e');
      return (isSuccess: false, message: 'Network Error: ${e.toString()}');
    }
  }

  /// Cancels a trip with a cancellation reason.
  Future<({bool isSuccess, String message})> cancelTrip({
    required String tripId,
    required String reason,
  }) async {
    try {
      final body = {
        'reason': reason,
      };
      final response = await _apiService.putJson(Endpoints.cancelEmptyTrip(tripId), body);
      if (response != null && response['status'] == 'success') {
        final msg = response['message']?.toString() ?? 'Trip cancelled successfully';
        return (isSuccess: true, message: msg);
      } else {
        final msg = response?['message']?.toString() ?? 'Failed to cancel trip';
        return (isSuccess: false, message: msg);
      }
    } catch (e) {
      debugPrint('TripExecutionRepository.cancelTrip error: $e');
      return (isSuccess: false, message: 'Network Error: ${e.toString()}');
    }
  }

  /// Releases a trip.
  Future<({bool isSuccess, String message})> releaseTrip(String tripId) async {
    try {
      final body = <String, dynamic>{};
      final uri = Endpoints.releaseTrip(tripId);
      dynamic response;
      try {
        response = await _apiService.putJson(uri, body);
      } catch (_) {
        response = await _apiService.postJson(uri, body);
      }
      if (response != null && (response['status'] == 'success' || response['status'] == true)) {
        final msg = response['message']?.toString() ?? 'Trip released successfully';
        return (isSuccess: true, message: msg);
      } else {
        final msg = response?['message']?.toString() ?? 'Failed to release trip';
        return (isSuccess: false, message: msg);
      }
    } catch (e) {
      debugPrint('TripExecutionRepository.releaseTrip error: $e');
      return (isSuccess: false, message: 'Network Error: ${e.toString()}');
    }
  }
}
