import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../models/gsrn_model.dart';
import '../models/tyre_order_model.dart';

class GsRnRepository {
  final ApiService _apiService;

  GsRnRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  // ---------------------------------------------------------------------------
  // LIST / SEARCH
  // ---------------------------------------------------------------------------

  /// Fetches a paginated list of GSRN records.
  Future<PaginationResult<GSRNHeader>> fetchGsrnPage({
    required int page,
    required int limit,
    required String sortBy,
    required String sortOrder,
    Map<String, dynamic> filters = const {},
    String? searchQuery,
  }) async {
    try {
      final processedFilters = _processFilters(filters);

      final requestBody = <String, dynamic>{
        "page": page,
        "limit": limit,
        "sortBy": sortBy,
        "sortOrder": sortOrder,
        "filters": processedFilters,
        "include": {
          "gsrnType": {"select": {"codeValue": true}},
          "gsrnLot": {
            "include": {
              "item": {
                "select": {"nameCode": true}
              }
            }
          },
          "status": {
            "select": {"codeValue": true}
          },
          "gsrnSerial": {
            "include": {
              "item": {
                "select": {"nameCode": true}
              }
            }
          },
          "gsrnDetails": {
            "include": {
              "tyre": {"select": {"id": true, "tyreNumber": true}},
              "item": {
                "select": {"nameCode": true}
              },
              "itemStatus": {
                "select": {"status": true, "id": true, "code": true}
              },
              "itemSubGroup": {
                "select": {"nameCode": true}
              },
              "invStatus": {
                "select": {"nameCode": true}
              }
            }
          },
          "vendor": {
            "select": {"nameCode": true}
          },
          "itemNature": {
            "select": {"codeValue": true}
          },
          "branch": {
            "select": {"nameCode": true}
          },
          "store": {
            "select": {"storeName": true}
          },
          "gsrnBasis": {
            "select": {"codeValue": true}
          },
          "po": {
            "select": {"poNumber": true}
          },
          "itemGroup": {
            "select": {"nameCode": true}
          }
        }
      };

      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        requestBody['search'] = {"name": searchQuery.trim()};
      }

      final response =
          await _apiService.postJson(Endpoints.searchgsRn(), requestBody);

      if (response is Map && response['status'] == 'success') {
        final dataObj = response['data'];
        if (dataObj is Map) {
          final gsrnList = dataObj['data'];
          final rawTotal = dataObj['totalRecords'] ??
              dataObj['total'] ??
              dataObj['totalCount'] ??
              dataObj['count'];
          final rawPages = dataObj['totalPages'] ?? dataObj['pages'];
          final totalRec = (rawTotal is num)
              ? rawTotal.toInt()
              : (int.tryParse(rawTotal?.toString() ?? '') ?? 0);
          final totalPgs = (rawPages is num)
              ? rawPages.toInt()
              : (int.tryParse(rawPages?.toString() ?? '') ?? 1);

          if (gsrnList is List) {
            final newItems = gsrnList
                .map((gsrnJson) =>
                    GSRNHeader.fromJson(Map<String, dynamic>.from(gsrnJson)))
                .toList();
            return PaginationResult(
              items: newItems,
              totalPages:
                  totalPgs > 0 ? totalPgs : (totalRec / limit).ceil(),
              totalRecords: totalRec,
            );
          }
        }
      }

      throw Exception(response?['message'] ?? 'Failed to load GSRN data');
    } catch (e) {
      debugPrint('GsRnRepository.fetchGsrnPage error: $e');
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // DETAILS
  // ---------------------------------------------------------------------------

  /// Fetches detailed GSRN data by ID.
  Future<GSRNHeader?> fetchDetails(String gsrnId) async {
    try {
      final requestBody = {
        "include": {
          "gsrnDetails": {
            "include": {
              "tyre": {"select": {"id": true, "tyreNumber": true}},
              "item": {
                "select": {"nameCode": true, "serialNumber": true}
              },
              "itemSubGroup": {
                "select": {"nameCode": true}
              },
              "itemStatus": {
                "select": {
                  "status": true,
                  "code": true,
                  "id": true,
                  "nameCode": true
                }
              },
              "gsrnSerial": true
            }
          },
          "vendor": {
            "select": {"id": true, "nameCode": true}
          },
          "itemNature": {
            "select": {"codeValue": true}
          },
          "branch": {
            "select": {"id": true, "nameCode": true}
          },
          "store": {
            "select": {"id": true, "storeName": true}
          },
          "gsrnBasis": {
            "select": {"id": true, "codeValue": true}
          },
          "gsrnType": {
            "select": {"id": true, "codeValue": true}
          },
          "tyreOrder": {
            "select": {"id": true, "billNo": true}
          },
          "po": {
            "select": {
              "poNumber": true,
              "PODetails": true,
              "vendorId": true,
              "itemGroupId": true,
              "branchId": true,
              "deliveryStoreId": true,
              "vendor": {
                "select": {"id": true, "nameCode": true}
              },
              "branch": {
                "select": {"id": true, "nameCode": true}
              },
              "deliveryStore": {
                "select": {"id": true, "storeName": true}
              }
            }
          }
        }
      };

      final response = await _apiService.postJson(
          Endpoints.detailsgsRn(gsrnId), requestBody);

      if (response is Map && response['status'] == 'success') {
        final dataObj = response['data']?['data'];
        if (dataObj is Map) {
          return GSRNHeader.fromJson(Map<String, dynamic>.from(dataObj));
        }
      }

      return null;
    } catch (e) {
      debugPrint('GsRnRepository.fetchDetails error: $e');
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // DEFAULTS (Inventory / Stock Status)
  // ---------------------------------------------------------------------------

  /// Fetches the default inventory status ("New" or "Used" depending on type).
  Future<Map<String, dynamic>?> fetchDefaultInventoryStatus({
    required bool isRemouldOrClaim,
  }) async {
    try {
      final payload = isRemouldOrClaim
          ? {
              "page": 1,
              "limit": 10,
              "sortBy": "status",
              "sortOrder": "asc",
              "select": {
                "code": true,
                "status": true,
                "id": true,
                "nameCode": true
              },
              "filters": {"status": "Used"}
            }
          : {
              "select": {"id": true, "status": true},
              "filters": {"status": "New"}
            };

      final response =
          await _apiService.postJson(Endpoints.inventoryStatus(), payload);

      if (response is Map && response['status'] == 'success') {
        final dataList = response['data']?['data'];
        if (dataList is List && dataList.isNotEmpty) {
          return Map<String, dynamic>.from(dataList.first);
        }
      }

      return null;
    } catch (e) {
      debugPrint('GsRnRepository.fetchDefaultInventoryStatus error: $e');
      rethrow;
    }
  }

  /// Fetches the default stock status ("Available").
  Future<Map<String, dynamic>?> fetchDefaultStockStatus() async {
    try {
      final payload = {
        "filters": {"status": "Available"},
        "select": {"id": true, "status": true}
      };

      final response =
          await _apiService.postJson(Endpoints.stockStatus(), payload);

      if (response is Map && response['status'] == 'success') {
        final dataList = response['data']?['data'];
        if (dataList is List && dataList.isNotEmpty) {
          return Map<String, dynamic>.from(dataList.first);
        }
      }

      return null;
    } catch (e) {
      debugPrint('GsRnRepository.fetchDefaultStockStatus error: $e');
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // TYRE ORDER
  // ---------------------------------------------------------------------------

  /// Fetches tyre order details by ID.
  Future<TyreOrderDetails?> fetchTyreOrderDetails(String orderId) async {
    try {
      final payload = {
        "include": {
          "tyres": {
            "include": {
              "tyre": {
                "select": {
                  "id": true,
                  "tyreNumber": true,
                  "make": true,
                  "model": true,
                  "size": true,
                  "totalKms": true,
                  "currentKms": true,
                  "currentDepth": true,
                  "life": true,
                  "tyreItem": {
                    "select": {
                      "id": true,
                      "itemCode": true,
                      "nameCode": true,
                      "itemSubGroup": {
                        "select": {"id": true, "nameCode": true}
                      },
                      "itemGroup": {
                        "select": {"id": true, "nameCode": true}
                      },
                      "uom": true
                    }
                  }
                }
              }
            }
          },
          "vendor": {"select": {"nameCode": true, "id": true}},
          "store": {"select": {"storeName": true, "id": true}},
          "location": {"select": {"nameCode": true, "id": true}}
        }
      };

      final response = await _apiService.postJson(
          Endpoints.detailsOrderTyre(orderId), payload);

      if (response is Map && response['status'] == 'success') {
        final dataMap = response['data']?['data'];
        if (dataMap != null) {
          return TyreOrderDetails.fromJson(Map<String, dynamic>.from(dataMap));
        }
      }

      return null;
    } catch (e) {
      debugPrint('GsRnRepository.fetchTyreOrderDetails error: $e');
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // REPAIR ORDER
  // ---------------------------------------------------------------------------

  /// Fetches repair order details by ID.
  Future<Map<String, dynamic>?> fetchRepairOrderDetails(
      String orderId) async {
    try {
      final payload = {
        "include": {
          "repairOrderSerials": {"select": {"serialNo": true}},
          "repairOrderItems": {
            "include": {
              "item": {
                "select": {
                  "id": true,
                  "itemCode": true,
                  "nameCode": true,
                  "serialNumber": true,
                  "itemSubGroupId": true,
                  "itemGroup": {
                    "select": {"id": true, "itemGroupName": true}
                  }
                }
              }
            }
          },
          "vendor": {"select": {"nameCode": true, "id": true}},
          "store": {"select": {"storeName": true, "id": true}},
          "location": {"select": {"nameCode": true, "id": true}}
        }
      };

      final response = await _apiService.postJson(
          Endpoints.detailsRepairOrder(orderId), payload);

      if (response is Map && response['status'] == 'success') {
        final dataMap = response['data']?['data'];
        if (dataMap != null) {
          return Map<String, dynamic>.from(dataMap);
        }
      }

      return null;
    } catch (e) {
      debugPrint('GsRnRepository.fetchRepairOrderDetails error: $e');
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // SUBMIT / UPDATE
  // ---------------------------------------------------------------------------

  /// Submits (create) or updates an existing GSRN.
  Future<({bool isSuccess, String message})> submitGsrn({
    required Map<String, dynamic> requestBody,
    required bool isEditMode,
    String? editId,
  }) async {
    try {
      final response = isEditMode
          ? await _apiService.putJson(
              Endpoints.updategsRn(editId!), requestBody)
          : await _apiService.postJson(Endpoints.addgsRn(), requestBody);

      if (response is Map && response['status'] == 'success') {
        return (
          isSuccess: true,
          message:
              response['message']?.toString() ?? 'GSRN saved successfully'
        );
      }

      return (
        isSuccess: false,
        message:
            response?['message']?.toString() ?? 'Failed to save GSRN'
      );
    } catch (e) {
      debugPrint('GsRnRepository.submitGsrn error: $e');
      return (isSuccess: false, message: e.toString());
    }
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  /// Processes raw active-filter map into API-ready format.
  Map<String, dynamic> _processFilters(Map<String, dynamic> activeFilters) {
    final filters = <String, dynamic>{};

    activeFilters.forEach((key, value) {
      if (value != null) {
        if (value is Map && value.containsKey('operator')) {
          final op = value['operator'];
          final val = value['value'];

          if (op == 'equals') {
            filters[key] = val;
          } else if (op == 'contains') {
            filters[key] = {"contains": val, "mode": "insensitive"};
          } else if (op == 'between' && val is List && val.length == 2) {
            filters[key] = {
              "gte": "${val[0]}T00:00:00Z",
              "lte": "${val[1]}T23:59:59Z",
            };
          }
        }
      }
    });

    return filters;
  }
}
