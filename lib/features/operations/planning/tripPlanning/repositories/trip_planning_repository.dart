import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../models/bid_summary_model.dart';
import '../models/tripPlanningModels.dart';

class TripPlanningRepository {
  final ApiService _apiService;

  TripPlanningRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  // ---------------------------------------------------------------------------
  // TRIP PLANNING LIST & ACTIONS (TripPlanningController)
  // ---------------------------------------------------------------------------

  /// Searches and fetches paginated Trip Planning records.
  Future<TripPlanningSearchResponse> searchTrips({
    required int page,
    required int limit,
    required String sortBy,
    required String sortOrder,
    required bool showCancelled,
    Map<String, dynamic> activeFilters = const {},
  }) async {
    final filters = <String, dynamic>{
      'status': {
        'codeValue': {
          'in': [
            "Created",
            "Quotation Received",
          ]
        }
      },
      'isCancelled': showCancelled,
    };

    if (activeFilters.isNotEmpty) {
      filters.addAll(activeFilters);
    }

    final body = <String, dynamic>{
      'page': page,
      'limit': limit,
      'sortBy': sortBy,
      'sortOrder': sortOrder,
      'filters': filters,
      'include': {
        'hubLoadings': true,
        'hubReceivings': true,
        'hubScanSessions': true,
        'bookingJobs': true,
        'totalVolume': true,
        'totalWeight': true,
        'routeKm': true,
        'branch': {
          'select': {
            'id': true,
            'branchName': true,
            'branchCode': true,
          }
        },
        'tripEvents': {
          'select': {'eventName': true, 'eventDate': true}
        },
        'vehicleInfos': {
          'select': {
            'driverName': true,
            'driverCode': true,
            'vehicleNumber': true,
          }
        },
        'status': {
          'select': {'codeValue': true}
        },
        'vehicleType': {
          'select': {
            'vehicleType': true,
            'capacity': true,
            'capacityUom': true,
          }
        },
        'vendor': {
          'select': {
            'id': true,
            'name': true,
            'code': true,
            'nameCode': true,
          }
        },
        'vehicle': {
          'select': {
            'id': true,
            'vehicleNumber': true,
            'vendor': {
              'select': {'id': true, 'nameCode': true}
            }
          }
        },
        'driver': {
          'select': {'nameCode': true}
        },
        'tripHandlers': {
          'select': {
            'ownershipType': true,
            'vendor': {
              'select': {
                'id': true,
                'name': true,
                'code': true,
                'nameCode': true,
              }
            }
          },
          'include': {
            'bid': {
              'include': {
                'bidSuppliers': {
                  'include': {'vendor': true, 'bidSupplierResponses': true}
                }
              }
            },
            'details': {
              'include': {
                'role': {
                  'select': {'id': true, 'roleName': true}
                },
                'handlerInfo': {
                  'select': {
                    'employeeName': true,
                    'empCode': true,
                    'employeeContact': true,
                    'vendorEmployeeId': true,
                    'employeeId': true,
                  }
                }
              }
            }
          }
        },
        'tripEquipments': {
          'select': {
            'ownershipType': true,
            'vendor': {
              'select': {
                'id': true,
                'name': true,
                'code': true,
                'nameCode': true,
              }
            }
          },
          'include': {
            'bid': {
              'include': {
                'bidSuppliers': {
                  'include': {'vendor': true, 'bidSupplierResponses': true}
                }
              }
            },
            'details': {
              'include': {
                'equipment': {
                  'select': {'id': true, 'itemId': true, 'nameCode': true}
                },
                'equipmentInfo': {
                  'select': {
                    'operatorName': true,
                    'operatorContact': true,
                    'equipmentSrNo': true,
                  }
                }
              }
            }
          }
        },
        'bid': {
          'where': {'tripHandler': null, 'tripEquipment': null},
          'include': {
            'bidSuppliers': {
              'include': {'vendor': true, 'bidSupplierResponses': true}
            }
          }
        },
        'tripSheet': {
          'include': {
            'vehicle': {
              'select': {'id': true, 'vehicleNumber': true}
            },
            'driver': {
              'select': {'id': true, 'nameCode': true}
            }
          }
        }
      }
    };

    debugPrint("Search Trip URL: ${Endpoints.searchTrip()}");
    debugPrint("Search Trip Payload: $body");
    final response = await _apiService.postJson(
      Endpoints.searchTrip(),
      body,
    );
    debugPrint("Search Trip Response: $response");

    return TripPlanningSearchResponse.fromJson(
      Map<String, dynamic>.from(response ?? {}),
    );
  }

  /// Sets the start date of a trip.
  Future<dynamic> startTrip({
    required String tripId,
    required DateTime startDate,
    required String remark,
  }) async {
    final body = {
      "startDate": startDate.toUtc().toIso8601String(),
      "remark": remark,
    };
    debugPrint("Start Trip URL: ${Endpoints.setTripStartDate(tripId)}");
    debugPrint("Start Trip Payload: $body");
    final response =
        await _apiService.putJson(Endpoints.setTripStartDate(tripId), body);
    debugPrint("Start Trip Response: $response");
    return response;
  }

  /// Sets the end date of a trip.
  Future<dynamic> endTrip({
    required String tripId,
    required DateTime endDate,
    required String remark,
  }) async {
    final body = {
      "endDate": endDate.toUtc().toIso8601String(),
      "remark": remark,
    };
    debugPrint("End Trip URL: ${Endpoints.setTripEndDate(tripId)}");
    debugPrint("End Trip Payload: $body");
    final response =
        await _apiService.putJson(Endpoints.setTripEndDate(tripId), body);
    debugPrint("End Trip Response: $response");
    return response;
  }

  /// Cancels an empty trip.
  Future<dynamic> cancelTrip({
    required String tripId,
    required String reason,
  }) async {
    final body = {
      "reason": reason,
    };
    debugPrint("Cancel Trip URL: ${Endpoints.cancelEmptyTrip(tripId)}");
    debugPrint("Cancel Trip Payload: $body");
    final response =
        await _apiService.putJson(Endpoints.cancelEmptyTrip(tripId), body);
    debugPrint("Cancel Trip Response: $response");
    return response;
  }

  /// Releases a trip.
  Future<dynamic> releaseTrip(String tripId) async {
    final body = <String, dynamic>{};
    final uri = Endpoints.releaseTrip(tripId);
    debugPrint("Release Trip URL: $uri");
    debugPrint("Release Trip Payload: $body");
    dynamic response;
    try {
      response = await _apiService.putJson(uri, body);
    } catch (e) {
      debugPrint("putJson releaseTrip failed: $e, trying postJson...");
      response = await _apiService.postJson(uri, body);
    }
    debugPrint("Release Trip Response: $response");
    return response;
  }

  /// Fetches bid summary for a trip.
  Future<({BidSummaryModel? model, String? message})> fetchBidSummary(
    String tripId,
  ) async {
    try {
      final uri = Endpoints.bidSummary(tripId);
      debugPrint("Bid Summary URL: $uri");
      dynamic response;
      try {
        response = await _apiService.putJson(uri, {});
      } catch (e) {
        debugPrint("putJson bidSummary failed: $e, trying postJson...");
        try {
          response = await _apiService.postJson(uri, {});
        } catch (e2) {
          debugPrint("postJson bidSummary failed: $e2, trying getJson...");
          try {
            response = await _apiService.getJson(uri);
          } catch (e3) {
            debugPrint("getJson bidSummary also failed: $e3");
            return (model: null, message: e.toString());
          }
        }
      }

      debugPrint("Bid Summary Response: $response");
      if (response is Map) {
        final status = response['status']?.toString().toLowerCase();
        final message = response['message']?.toString();
        if (status == 'success') {
          final data = response['data'];
          if (data is Map) {
            final model =
                BidSummaryModel.fromJson(Map<String, dynamic>.from(data));
            return (model: model, message: message);
          } else {
            return (
              model: null,
              message: message ?? 'No bid summary data available for this trip.'
            );
          }
        } else {
          return (
            model: null,
            message: message ?? 'No bids found for this trip.'
          );
        }
      }
      return (model: null, message: 'Invalid response from server.');
    } catch (e) {
      debugPrint("Bid Summary Error: $e");
      return (model: null, message: e.toString());
    }
  }

  /// Confirms supplier selection for a trip bid.
  Future<({bool success, String message})> confirmSupplierSelection({
    required String tripId,
    required Map<String, dynamic> payload,
  }) async {
    try {
      final uri = Endpoints.selectSupplier(tripId);
      debugPrint("Select Supplier URL: $uri");
      debugPrint("Select Supplier Payload: ${jsonEncode(payload)}");

      final response = await _apiService.putJson(uri, payload);
      debugPrint("Select Supplier Response: $response");

      if (response is Map) {
        final status = response['status']?.toString().toLowerCase();
        final message =
            response['message']?.toString() ?? 'Supplier selected successfully.';
        if (status == 'success') {
          return (success: true, message: message);
        } else {
          return (success: false, message: message);
        }
      }
      return (success: false, message: 'Invalid response from server.');
    } catch (e) {
      debugPrint("Select Supplier Error: $e");
      return (success: false, message: e.toString());
    }
  }

  // ---------------------------------------------------------------------------
  // TRIP PLANNING FORM (TripPlanningFormController)
  // ---------------------------------------------------------------------------

  /// Fetches detailed trip data by ID for prefilling the form in edit mode.
  Future<Map<String, dynamic>?> fetchTripDetails(String id) async {
    final body = {
      "include": {
        "vehicleType": {
          "select": {"id": true, "vehicleType": true}
        },
        "vehicle": {
          "select": {"id": true, "vehicleNumber": true}
        },
        "driver": {
          "select": {"id": true, "nameCode": true}
        },
        "bookingJobs": true
      }
    };

    final response = await _apiService.postJson(
      Endpoints.detailsTrip(id),
      body,
    );

    if (response != null && response['status'] == 'success') {
      final tripData = response['data']?['data'] ?? response['data'];
      if (tripData is Map) {
        return Map<String, dynamic>.from(tripData);
      }
    }
    return null;
  }

  /// Fetches locations for the trip planning form.
  Future<List<Map<String, dynamic>>> fetchLocations() async {
    final response = await _apiService.postJson(
      Endpoints.searchLocation(),
      {
        "page": 1,
        "limit": 500,
        "sortBy": "nameCode",
        "sortOrder": "asc",
      },
    );
    if (response != null && response['data'] != null) {
      final list = response['data']['data'] as List;
      return List<Map<String, dynamic>>.from(list);
    }
    return [];
  }

  /// Fetches all vehicle types across pages.
  Future<List<Map<String, dynamic>>> fetchVehicleTypes() async {
    final uri = Endpoints.searchVehicleType();
    const baseBody = {
      "limit": 100,
      "sortBy": "vehicleType",
      "sortOrder": "asc",
      "filters": <String, dynamic>{},
    };

    final first = await _apiService.postJson(uri, {...baseBody, "page": 1});
    if (first == null || first['data'] == null) return [];

    final dataObj = first['data'] as Map;
    final totalPages = (dataObj['totalPages'] as num?)?.toInt() ?? 1;
    final all = List<dynamic>.from((dataObj['data'] as List?) ?? []);

    if (totalPages > 1) {
      final rest = await Future.wait(
        List.generate(
          totalPages - 1,
          (i) => _apiService.postJson(uri, {...baseBody, "page": i + 2}),
        ),
      );
      for (final r in rest) {
        if (r is Map && r['data'] is Map) {
          final d = r['data']['data'];
          if (d is List) all.addAll(d);
        }
      }
    }

    return List<Map<String, dynamic>>.from(all);
  }

  /// Fetches ownership types from general codes.
  Future<List<Map<String, dynamic>>> fetchOwnershipTypes() async {
    final response = await _apiService.postJson(
      Endpoints.searchGeneralCode(),
      {
        "page": 1,
        "limit": 100,
        "sortBy": "codeValue",
        "sortOrder": "asc",
        "filters": {"codeType": "OwnershipType"},
      },
    );
    if (response != null &&
        response['data'] != null &&
        (response['data']['data'] as List).isNotEmpty) {
      final list = response['data']['data'] as List;
      return List<Map<String, dynamic>>.from(list);
    }
    return [];
  }

  /// Fetches leg behaviours from general codes.
  Future<List<Map<String, dynamic>>> fetchLegBehaviours() async {
    final payload = {
      "page": 1,
      "limit": 100,
      "sortBy": "codeValue",
      "sortOrder": "asc",
      "filters": {"codeType": "LegBehaviour"},
    };
    debugPrint('=== [fetchLegBehaviours Payload] ===');
    debugPrint(payload.toString());

    final response = await _apiService.postJson(
      Endpoints.searchGeneralCode(),
      payload,
    );
    debugPrint('=== [fetchLegBehaviours Response] ===');
    debugPrint(response.toString());

    if (response != null &&
        response['data'] != null &&
        (response['data']['data'] as List).isNotEmpty) {
      final list = response['data']['data'] as List;
      return List<Map<String, dynamic>>.from(list);
    }
    return [];
  }

  /// Fetches eligible booking jobs for the selected trip parameters.
  Future<dynamic> fetchEligibleJobs(Map<String, dynamic> payload) async {
    final String fetchUrl = '${Endpoints.baseUrl}/trip/fetch-jobs';

    debugPrint("=== [DEBUG] FETCH JOBS API URL ===");
    debugPrint(fetchUrl);
    debugPrint("=== [DEBUG] FETCH JOBS PAYLOAD ===");
    debugPrint(const JsonEncoder.withIndent('  ').convert(payload));
    debugPrint("=================================");

    final response = await _apiService.postJson(
      Uri.parse(fetchUrl),
      payload,
    );

    debugPrint("=== [DEBUG] FETCH JOBS API RESPONSE ===");
    debugPrint(const JsonEncoder.withIndent('  ').convert(response));
    debugPrint("=================================");

    return response;
  }

  /// Calls the AI Route Optimize endpoint for intermediate stops.
  Future<List> optimizeRoute(Map<String, dynamic> optimizePayload) async {
    debugPrint("Optimizing Route payload: ${jsonEncode(optimizePayload)}");
    try {
      final optimizeRes = await _apiService.postJson(
        Uri.parse('${Endpoints.baseUrl}/ai/route-optimize'),
        optimizePayload,
      );
      debugPrint("Route Optimize Response: ${jsonEncode(optimizeRes)}");
      if (optimizeRes != null && optimizeRes['status'] == 'success') {
        final data = optimizeRes['data'];
        final candidateArrays = [
          data?['optimized_route'],
          data?['locations'],
          data?['route'],
          data?['optimized_locations'],
          optimizeRes['locations'],
          optimizeRes['optimized_route'],
        ].whereType<List>().toList();

        if (candidateArrays.isNotEmpty) {
          return candidateArrays.first;
        }
      }
    } catch (e) {
      debugPrint("DevLoginetra Route Optimize API call failed: $e");
    }
    return [];
  }

  /// Calls the Ola Maps Directions API.
  Future<dynamic> fetchOlaDirections({
    required String origin,
    required String destination,
    required String waypointsParam,
  }) async {
    final apiKey = Endpoints.olaMapsApiKey.isNotEmpty
        ? Endpoints.olaMapsApiKey
        : '4x7VDkY21b4pOhhG6EPkljSQ5AnpptLGIrsRvE36';

    final String olaUrl = 'https://api.olamaps.io/routing/v1/directions/basic'
        '?api_key=$apiKey'
        '&origin=$origin'
        '&destination=$destination'
        '${waypointsParam.isNotEmpty ? "&waypoints=$waypointsParam" : ""}'
        '&alternatives=false'
        '&steps=true'
        '&overview=full'
        '&language=en'
        '&route_preference=fastest';

    debugPrint("Ola Maps URL: $olaUrl");

    final olaRes = await _apiService.postJson(
      Uri.parse(olaUrl),
      {},
    );

    debugPrint("=== [DEBUG] OLA MAPS RESPONSE ===");
    debugPrint(jsonEncode(olaRes));
    debugPrint("===============================");

    return olaRes;
  }

  /// Allocates a new trip or edits an existing trip.
  Future<dynamic> saveTripPlanning({
    required Map<String, dynamic> body,
    required bool isEditing,
    String? editingTripId,
  }) async {
    debugPrint("=== [DEBUG] ALLOCATE TRIP PAYLOAD ===");
    debugPrint(const JsonEncoder.withIndent('  ').convert(body));
    debugPrint("=================================");

    return isEditing
        ? await _apiService.putJson(Endpoints.editTrip(editingTripId!), body)
        : await _apiService.postJson(
            Uri.parse('${Endpoints.baseUrl}/trip/allocateTrip'),
            body,
          );
  }

  /// Fetches paginated items for lazy selection bottom sheets.
  Future<dynamic> fetchLazySelectionData({
    required Uri endpoint,
    required Map<String, dynamic> payload,
  }) async {
    return _apiService.postJson(endpoint, payload);
  }

  // ---------------------------------------------------------------------------
  // RESOURCE ALLOCATION (ResourceAllocationScreen & ResourceAllocationDialog)
  // ---------------------------------------------------------------------------

  /// Fetches approved vendors associated with a branch.
  Future<List<dynamic>> fetchApprovedVendors(String? branchId) async {
    final payload = {
      "page": 1,
      "limit": 1000,
      "sortBy": "nameCode",
      "sortOrder": "asc",
      "include": {
        "status": {
          "select": {"codeValue": true}
        },
        "associatedBranches": {
          "select": {"branchId": true}
        }
      },
      "filters": {
        "associatedBranches": {
          "some": {
            "branchId": {
              "equals": branchId ?? "13706e85-3ac2-473a-a4a0-d62534cf0fe4"
            }
          }
        },
        "vendorTypes": {
          "some": {
            "type": {
              "codeValue": {
                "in": [
                  "Market Vehicle",
                  "Transporter",
                  "Contracted",
                  "Dedicated"
                ]
              }
            }
          }
        },
        "status": {"codeValue": "Approved"}
      }
    };

    debugPrint("Fetch Vendors URL: ${Endpoints.searchVendor()}");
    debugPrint("Fetch Vendors Payload: $payload");

    final response = await _apiService.postJson(
      Endpoints.searchVendor(),
      payload,
    );

    debugPrint("Fetch Vendors Response: $response");

    if (response != null && response['status'] == 'success') {
      final data = response['data']?['data'] as List?;
      if (data != null) {
        return List.from(data);
      }
    }
    return [];
  }

  /// Fetches equipments belonging to a specific vendor.
  Future<List<dynamic>> fetchVendorEquipments(String vendorId) async {
    final payload = {
      "page": 1,
      "limit": 200,
      "sortBy": "createdAt",
      "sortOrder": "asc",
      "filters": {
        "vendorId": {"equals": vendorId}
      },
      "include": {
        "serials": true,
        "equipment": {
          "select": {"nameCode": true, "itemId": true, "id": true}
        }
      }
    };

    debugPrint("Fetch Vendor Equipments URL: ${Endpoints.searchVendorEquipment()}");
    debugPrint("Fetch Vendor Equipments Payload: $payload");

    final response = await _apiService.postJson(
      Endpoints.searchVendorEquipment(),
      payload,
    );

    debugPrint("Fetch Vendor Equipments Response: $response");

    if (response != null && response['status'] == 'success') {
      final data = response['data']?['data'] as List?;
      if (data != null) {
        return List.from(data);
      }
    }
    return [];
  }

  /// Fetches serial numbers from on-hand inventory for an item.
  Future<List<String>> fetchOwnInventorySerials(String itemId) async {
    final payload = {
      "page": 1,
      "limit": 200,
      "sortBy": "createdAt",
      "sortOrder": "asc",
      "filters": {
        "itemId": {"equals": itemId}
      },
      "include": {
        "onHandInventorySerial": {
          "select": {"serialNo": true, "itemId": true}
        }
      }
    };

    final response = await _apiService.postJson(
      Endpoints.searchOnHandInventory(),
      payload,
    );

    final List<String> serials = [];
    if (response != null && response['status'] == 'success') {
      final dataList = response['data']?['data'] as List?;
      if (dataList != null) {
        for (var record in dataList) {
          final serialsArray = record['onHandInventorySerial'] as List?;
          if (serialsArray != null) {
            for (var s in serialsArray) {
              final sNo = s['serialNo']?.toString();
              if (sNo != null && sNo.isNotEmpty) {
                serials.add(sNo);
              }
            }
          }
        }
      }
    }
    return serials;
  }

  /// Submits resource allocation for a trip.
  Future<dynamic> submitResourceAllocation({
    required String tripId,
    required Map<String, dynamic> payload,
  }) async {
    debugPrint("Submit Resource Allocation API: ${Endpoints.allocateResource(tripId)}");
    debugPrint("Submit Resource Allocation Payload:");
    debugPrint(const JsonEncoder.withIndent('  ').convert(payload));

    final response = await _apiService.putJson(
      Endpoints.allocateResource(tripId),
      payload,
    );

    debugPrint("Submit Resource Allocation Response:");
    debugPrint(
      response != null
          ? const JsonEncoder.withIndent('  ').convert(response)
          : "null",
    );

    return response;
  }
}
