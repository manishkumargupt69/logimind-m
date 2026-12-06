import 'dart:developer';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../filter/booking_request_filter.dart';
import '../models/booking_request_model.dart';

class BookingRequestRepository {
  final ApiService _apiService;

  BookingRequestRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  /// Fetches paginated booking requests matching search, filter, and sorting criteria.
  Future<PaginationResult<BookingRequestModel>> fetchBookingList({
    required int page,
    required int limit,
    String? searchQuery,
    String? sortBy,
    String? sortOrder,
    Map<String, dynamic>? activeFilters,
  }) async {
    try {
      final payload = BookingRequestFilter.buildFetchPayload(
        page: page,
        limit: limit,
        searchQuery: searchQuery,
        sortBy: sortBy,
        sortOrder: sortOrder,
        activeFilters: activeFilters,
      );

      final uri = Endpoints.searchBooking();
      final response = await _apiService.postJson(uri, payload);

      dynamic rawList;
      int totalPages = 1;
      int totalRecords = 0;

      if (response is Map) {
        final dataField = response['data'];
        if (dataField is List) {
          rawList = dataField;
          totalRecords = rawList.length;
        } else if (dataField is Map) {
          rawList = dataField['data'];
          totalPages = dataField['totalPages'] ?? 1;
          totalRecords = dataField['totalRecords'] ?? (rawList is List ? rawList.length : 0);
        }
      }

      if (rawList is List) {
        final items = rawList
            .whereType<Map>()
            .map((e) => BookingRequestModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();

        return PaginationResult<BookingRequestModel>(
          items: items,
          totalPages: totalPages,
          totalRecords: totalRecords,
        );
      }

      return const PaginationResult<BookingRequestModel>(
        items: [],
        totalPages: 1,
        totalRecords: 0,
      );
    } catch (e) {
      log('BookingRequestRepository.fetchBookingList error: $e');
      rethrow;
    }
  }

  /// Confirms a booking request by ID.
  Future<({bool isSuccess, String message})> confirmBooking(String id) async {
    try {
      final uri = Uri.parse('${Endpoints.baseUrl}/booking/confirm/$id');
      final response = await _apiService.putJson(uri, {});

      if (response != null && response['status'] == 'success') {
        final msg = response['message']?.toString() ?? 'Booking confirmed successfully';
        return (isSuccess: true, message: msg);
      } else {
        final msg = response?['message']?.toString() ?? 'Failed to confirm booking';
        return (isSuccess: false, message: msg);
      }
    } catch (e) {
      log('BookingRequestRepository.confirmBooking error: $e');
      return (isSuccess: false, message: e.toString());
    }
  }

  /// Fetches detailed booking information including GCs, trips, and jobs.
  Future<Map<String, dynamic>?> fetchBookingDetails(String bookingId) async {
    try {
      final uri = Endpoints.detailsBooking(bookingId);
      final payload = {
        "include": {
          "gcs": {
            "select": {
              "id": true,
              "gcNumber": true,
              "gcDate": true,
              "totalPackages": true,
              "totalWeight": true,
              "createdAt": true,
              "gcStatus": {
                "select": {
                  "codeValue": true,
                }
              },
              "attachments": true,
            }
          },
          "trips": true,
          "attachments": true,
          "bookingJobs": {
            "include": {
              "bookingTask": {
                "include": {
                  "taskActions": true,
                  "taskInstructions": true,
                }
              }
            }
          }
        }
      };

      final response = await _apiService.postJson(uri, payload);
      if (response is Map) {
        final data = response['data'];
        if (data is Map) {
          if (data['data'] is Map) {
            return Map<String, dynamic>.from(data['data']);
          }
          return Map<String, dynamic>.from(data);
        }
      }
      return null;
    } catch (e) {
      log('BookingRequestRepository.fetchBookingDetails error: $e');
      return null;
    }
  }

  /// Fetches DEPS incident cases by GC ID.
  Future<Map<String, dynamic>?> fetchDepsByCn(String gcId) async {
    try {
      final uri = Endpoints.depsByCn(gcId);
      final response = await _apiService.postJson(uri, {});
      if (response is Map) {
        final data = response['data'];
        if (data is Map) {
          return Map<String, dynamic>.from(data);
        }
      }
      return null;
    } catch (e) {
      log('BookingRequestRepository.fetchDepsByCn error: $e');
      return null;
    }
  }
}
