class BookingRequestFilter {
  BookingRequestFilter._();

  /// The relational include map required by the backend API for booking requests.
  static const Map<String, dynamic> defaultInclude = {
    "customer": {
      "select": {
        "nameCode": true,
      },
    },
    "serviceNetwork": {
      "select": {
        "name": true,
      },
    },
    "vehicleType": {
      "select": {
        "vehicleType": true,
      },
    },
    "shipmentDetails": {
      "select": {
        "ghuName": true,
        "ghuDescription": true,
        "quantity": true,
        "goodsValue": true,
        "weight": true,
      },
    },
    "invoice": {
      "select": {
        "invoiceNumber": true,
        "invoiceDate": true,
        "value": true,
        "eWaybill": true,
      },
    },
    "Charge": {
      "select": {
        "chargeName": true,
        "isAutoPopulated": true,
        "chargeRate": true,
        "chargeValue": true,
        "taxRate": true,
        "taxValue": true,
        "totalAmount": true,
      },
    },
    "instructions": {
      "select": {
        "instructionName": true,
        "isAutoPopulated": true,
        "instructionType": true,
        "description": true,
      },
    },
    "articles": {
      "select": {
        "articleName": true,
        "quantity": true,
        "unitPrice": true,
        "totalPrice": true,
      },
    },
    "brStatus": {
      "select": {
        "codeValue": true,
      },
    },
    "riskCover": {
      "select": {
        "codeValue": true,
      },
    },
    "bookingBranch": {
      "select": {
        "branchName": true,
      },
    },
    "servingBranch": {
      "select": {
        "branchName": true,
      },
    },
    "deliveryBranch": {
      "select": {
        "branchName": true,
      },
    },
    "customerContract": {
      "select": {
        "contractName": true,
      },
    },
    "transportServiceType": {
      "select": {
        "serviceName": {
          "select": {
            "nameCode": true,
          },
        },
      },
    },
    "transportSubService": {
      "select": {
        "subService": {
          "select": {
            "name": true,
            "id": true,
          },
        },
      },
    },
  };

  /// Constructs the standard search and filter request payload.
  static Map<String, dynamic> buildFetchPayload({
    required int page,
    required int limit,
    String? searchQuery,
    String? sortBy,
    String? sortOrder,
    Map<String, dynamic>? activeFilters,
  }) {
    final payload = <String, dynamic>{
      "page": page,
      "limit": limit,
      "filters": (activeFilters != null && activeFilters.isNotEmpty)
          ? activeFilters
          : <String, dynamic>{},
      "include": defaultInclude,
    };

    final trimmedSearch = searchQuery?.trim();
    if (trimmedSearch != null && trimmedSearch.isNotEmpty) {
      payload["search"] = {
        "name": trimmedSearch,
      };
    }

    final trimmedSortBy = sortBy?.trim();
    if (trimmedSortBy != null && trimmedSortBy.isNotEmpty) {
      payload["sortBy"] = trimmedSortBy;
    }

    final trimmedSortOrder = sortOrder?.trim();
    if (trimmedSortOrder != null && trimmedSortOrder.isNotEmpty) {
      payload["sortOrder"] = trimmedSortOrder;
    }

    return payload;
  }
}
