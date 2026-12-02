/// Defines filter templates and static queries for Support Tickets.
class TicketFilter {
  /// Standard include payload for fetching ticket lists and details.
  static const Map<String, dynamic> defaultInclude = {
    "attachments": true,
    "application": {
      "select": {"applicationName": true},
    },
    "process": {
      "select": {"nameCode": true},
    },
    "subProcess": {
      "select": {"nameCode": true},
    },
    "reportedBy": {
      "select": {"nameCode": true},
    },
    "resolvedBy": {
      "select": {"nameCode": true},
    },
    "assignedTo": {
      "select": {"nameCode": true},
    },
    "severity": {
      "select": {"codeValue": true},
    },
    "priority": {
      "select": {"codeValue": true},
    },
    "status": {
      "select": {"codeValue": true, "id": true},
    },
    "appEnvironment": {
      "select": {"codeValue": true},
    },
    "department": {
      "select": {"nameCode": true},
    },
    "history": {
      "include": {
        "changedByUser": {
          "select": {"nameCode": true},
        },
      },
    },
  };

  /// Builds query payload for searchTicket API
  static Map<String, dynamic> buildSearchPayload({
    required int page,
    required int limit,
    String? sortBy,
    String? sortOrder,
    String? searchQuery,
    String? createdById,
    String? statusId,
    Map<String, dynamic>? additionalFilters,
  }) {
    final filters = <String, dynamic>{};

    if (createdById != null && createdById.isNotEmpty) {
      filters["createdById"] = createdById;
    }

    if (statusId != null && statusId.isNotEmpty) {
      filters["statusId"] = statusId;
    }

    if (additionalFilters != null && additionalFilters.isNotEmpty) {
      filters.addAll(additionalFilters);
    }

    return {
      "page": page,
      "limit": limit,
      "sortBy": (sortBy != null && sortBy.isNotEmpty) ? sortBy : "createdAt",
      "sortOrder": (sortOrder != null && sortOrder.isNotEmpty) ? sortOrder : "desc",
      if (searchQuery != null && searchQuery.trim().isNotEmpty)
        "search": searchQuery.trim(),
      "filters": filters,
      "include": defaultInclude,
    };
  }

  /// Builds query payload for fetchAssignedTickets
  static Map<String, dynamic> buildAssignedSearchPayload({
    required int page,
    required int limit,
    String? sortBy,
    String? sortOrder,
    String? searchQuery,
    String? statusId,
    Map<String, dynamic>? additionalFilters,
  }) {
    final filters = <String, dynamic>{};

    if (statusId != null && statusId.isNotEmpty) {
      filters["statusId"] = statusId;
    }

    if (additionalFilters != null && additionalFilters.isNotEmpty) {
      filters.addAll(additionalFilters);
    }

    return {
      "page": page,
      "limit": limit,
      "sortBy": (sortBy != null && sortBy.isNotEmpty) ? sortBy : "createdAt",
      "sortOrder": (sortOrder != null && sortOrder.isNotEmpty) ? sortOrder : "desc",
      if (searchQuery != null && searchQuery.trim().isNotEmpty)
        "search": searchQuery.trim(),
      "filters": filters,
      "include": defaultInclude,
    };
  }
}
