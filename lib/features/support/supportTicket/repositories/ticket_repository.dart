import 'dart:convert';
import 'dart:developer';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../filter/ticket_filter.dart';
import '../models/ticket_model.dart';

class TicketRepository {
  final ApiService _apiService;

  TicketRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  /// Fetches paginated support tickets created by the user or matching filter criteria.
  Future<PaginationResult<TicketModel>> fetchTickets({
    required int page,
    required int limit,
    String? searchQuery,
    String? sortBy,
    String? sortOrder,
    String? createdById,
    String? statusId,
    Map<String, dynamic>? activeFilters,
  }) async {
    try {
      final body = TicketFilter.buildSearchPayload(
        page: page,
        limit: limit,
        searchQuery: searchQuery,
        sortBy: sortBy,
        sortOrder: sortOrder,
        createdById: createdById,
        statusId: statusId,
        additionalFilters: activeFilters,
      );

      final uri = Endpoints.searchTicket();
      final response = await _apiService.postJson(uri, body);

      dynamic rawList;
      int totalPages = 1;
      int totalRecords = 0;

      if (response is Map && response['data'] != null) {
        final dataObj = response['data'];
        final dynamic container = (dataObj is Map && dataObj['data'] != null)
            ? dataObj['data']
            : dataObj;

        if (container is Map && container['data'] is List) {
          rawList = container['data'];
          totalPages = container['totalPages'] ?? 1;
          totalRecords = container['totalRecords'] ?? rawList.length;
        } else if (container is List) {
          rawList = container;
          totalRecords = container.length;
        } else if (dataObj is Map && dataObj['data'] is List) {
          rawList = dataObj['data'];
          totalPages = dataObj['totalPages'] ?? 1;
          totalRecords = dataObj['totalRecords'] ?? rawList.length;
        }
      }

      final List<TicketModel> items = [];
      if (rawList is List) {
        for (var item in rawList) {
          if (item is Map<String, dynamic>) {
            items.add(TicketModel.fromJson(item));
          } else if (item is Map) {
            items.add(TicketModel.fromJson(Map<String, dynamic>.from(item)));
          }
        }
      }

      return PaginationResult(
        items: items,
        totalPages: totalPages,
        totalRecords: totalRecords,
      );
    } catch (e, stack) {
      log('TicketRepository.fetchTickets error: $e\n$stack');
      return const PaginationResult(
        items: [],
        totalPages: 1,
        totalRecords: 0,
      );
    }
  }

  /// Fetches paginated assigned tickets for actionable screens.
  Future<PaginationResult<TicketModel>> fetchAssignedTickets({
    required int page,
    required int limit,
    String? searchQuery,
    String? sortBy,
    String? sortOrder,
    String? statusId,
    Map<String, dynamic>? activeFilters,
  }) async {
    try {
      final body = TicketFilter.buildAssignedSearchPayload(
        page: page,
        limit: limit,
        searchQuery: searchQuery,
        sortBy: sortBy,
        sortOrder: sortOrder,
        statusId: statusId,
        additionalFilters: activeFilters,
      );

      final uri = Endpoints.searchTicket();
      final response = await _apiService.postJson(uri, body);

      dynamic rawList;
      int totalPages = 1;
      int totalRecords = 0;

      if (response is Map && response['data'] != null) {
        final dataObj = response['data'];
        if (dataObj is List) {
          rawList = dataObj;
          totalRecords = dataObj.length;
        } else if (dataObj is Map) {
          if (dataObj['data'] is List) {
            rawList = dataObj['data'];
            totalPages = dataObj['totalPages'] ?? 1;
            totalRecords = dataObj['totalRecords'] ?? rawList.length;
          } else if (dataObj['data'] is Map && dataObj['data']['data'] is List) {
            rawList = dataObj['data']['data'];
            totalPages = dataObj['data']['totalPages'] ?? 1;
            totalRecords = dataObj['data']['totalRecords'] ?? rawList.length;
          }
        }
      }

      final List<TicketModel> items = [];
      if (rawList is List) {
        for (var item in rawList) {
          if (item is Map<String, dynamic>) {
            items.add(TicketModel.fromJson(item));
          } else if (item is Map) {
            items.add(TicketModel.fromJson(Map<String, dynamic>.from(item)));
          }
        }
      }

      return PaginationResult(
        items: items,
        totalPages: totalPages,
        totalRecords: totalRecords,
      );
    } catch (e, stack) {
      log('TicketRepository.fetchAssignedTickets error: $e\n$stack');
      return const PaginationResult(
        items: [],
        totalPages: 1,
        totalRecords: 0,
      );
    }
  }

  /// Fetches single ticket details by ID.
  Future<TicketModel?> fetchTicketDetails(String ticketId) async {
    try {
      final uri = Endpoints.ticketDetails(ticketId);
      final body = {
        "include": TicketFilter.defaultInclude,
      };
      final response = await _apiService.postJson(uri, body);
      if (response is Map && response['status'] == 'success' && response['data'] != null) {
        return TicketModel.fromJson(Map<String, dynamic>.from(response['data'] as Map));
      }
      return null;
    } catch (e, stack) {
      log('TicketRepository.fetchTicketDetails error: $e\n$stack');
      return null;
    }
  }

  /// Updates ticket status (using multipart PUT endpoint as required by the backend).
  Future<dynamic> updateTicketStatus({
    required String ticketId,
    required String statusId,
    String? assignedToId,
    String? remarks,
    String? rca,
    String? solutionProvide,
  }) async {
    final uri = Endpoints.updateTicket(ticketId);
    final Map<String, dynamic> dataMap = {
      "statusId": statusId,
      if (assignedToId != null) "assignedToId": assignedToId,
      "remarks": remarks ?? "",
      "RCA": rca ?? "",
      "solutionProvide": solutionProvide ?? "",
    };
    final fields = {"data": jsonEncode(dataMap)};
    return await _apiService.putMultipart(uri, fields: fields, headers: const {});
  }

  /// Assigns ticket to an owner/user (using multipart PUT endpoint as required by the backend).
  Future<dynamic> assignTicket({
    required String ticketId,
    required String assignedToId,
    String? remarks,
    String? rca,
    String? solutionProvide,
    bool repeat = false,
  }) async {
    final uri = Endpoints.updateTicket(ticketId);
    final Map<String, dynamic> dataMap = {
      "assignedToId": assignedToId,
      "remarks": remarks ?? "",
      "RCA": rca ?? "",
      "solutionProvide": solutionProvide ?? "",
      "repeat": repeat,
    };
    final fields = {"data": jsonEncode(dataMap)};
    return await _apiService.putMultipart(uri, fields: fields, headers: const {});
  }
}
