import 'dart:convert';
import 'package:get/get.dart';
import '../../../../core/services/api/api_service.dart';
import '../../../../core/services/api/endpoints.dart';

/// Typed result container for API response parsing (DEP-11)
class DepsApiResponse<T> {
  final bool isSuccess;
  final String? message;
  final T? data;

  const DepsApiResponse({
    required this.isSuccess,
    this.message,
    this.data,
  });

  factory DepsApiResponse.fromResponse(
    dynamic res, {
    T Function(dynamic rawData)? parseData,
  }) {
    if (res is! Map<String, dynamic>) {
      return const DepsApiResponse(
        isSuccess: false,
        message: 'Invalid response from server',
      );
    }

    final isSuccess = res['status']?.toString().toLowerCase() == 'success' ||
        res['success'] == true ||
        res['status'] == 200;

    final msg = res['message']?.toString();
    final rawData = res['data'];

    T? parsed;
    if (rawData != null && parseData != null) {
      try {
        parsed = parseData(rawData);
      } catch (_) {}
    } else if (rawData is T) {
      parsed = rawData;
    }

    return DepsApiResponse(
      isSuccess: isSuccess,
      message: msg,
      data: parsed,
    );
  }
}

class DepsRepository {
  final ApiService _api;

  DepsRepository({ApiService? apiService})
      : _api = apiService ?? Get.find<ApiService>();

  /// Parse Map from generic endpoint response (DEP-11 helper)
  Map<String, dynamic>? parseDataMap(dynamic res) {
    if (res is Map<String, dynamic>) {
      if (res.containsKey('data') && res['data'] != null) {
        final dataObj = res['data'];
        if (dataObj is Map<String, dynamic>) {
          if (dataObj.containsKey('data') && dataObj['data'] is Map<String, dynamic>) {
            return dataObj['data'] as Map<String, dynamic>;
          }
          return dataObj;
        }
      }
      return res;
    }
    return null;
  }

  /// Fetch paginated DEPS records matching the search-deps endpoint spec
  Future<Map<String, dynamic>?> fetchDepsList({
    required int page,
    required int limit,
    String? search,
    Map<String, dynamic> activeFilters = const {},
    String sortBy = 'createdAt',
    String sortOrder = 'desc',
  }) async {
    final endpoint = Endpoints.searchDeps();
    final body = <String, dynamic>{
      'page': page,
      'limit': limit,
      'sortBy': sortBy,
      'sortOrder': sortOrder,
      if (search != null && search.trim().isNotEmpty)
        'search': {"name": search.trim()},
      if (activeFilters.isNotEmpty)
        'filters': activeFilters,
      'include': {
        'bookingRequest': {
          'select': {'bookingNo': true},
        },
        'cn': {
          'select': {'gcNumber': true},
        },
        'depsCaseStatus': {
          'select': {'codeValue': true},
        },
        'bookingBranch': {
          'select': {'nameCode': true},
        },
        'deliveryBranch': {
          'select': {'nameCode': true},
        },
        'customer': {
          'select': {'nameCode': true},
        },
        'consignor': {
          'select': {'nameCode': true},
        },
        'consignee': {
          'select': {'nameCode': true},
        },
      },
    };

    final res = await _api.postJson(endpoint, body);
    if (res is Map<String, dynamic>) {
      return res;
    }
    return null;
  }

  /// Fetch GC details after GC selection
  Future<Map<String, dynamic>?> fetchGcDetails(String gcId) async {
    final endpoint = Endpoints.detailsGc(gcId);
    final body = <String, dynamic>{
      "include": {
        "customer": {
          "select": {
            "id": true,
            "name": true,
            "code": true,
            "nameCode": true,
          }
        },
        "consignor": {
          "select": {
            "id": true,
            "name": true,
            "nameCode": true,
          }
        },
        "consignee": {
          "select": {
            "id": true,
            "name": true,
            "nameCode": true,
          }
        },
        "bookingBranch": {
          "select": {
            "id": true,
            "nameCode": true,
          }
        },
        "deliveryBranch": {
          "select": {
            "id": true,
            "nameCode": true,
          }
        },
        "shipmentDetails": {
          "select": {
            "id": true,
            "ghuName": true,
            "quantity": true,
            "serials": true,
            "labelSerials": true,
            "weight": true,
            "totalWeight": true,
            "totalPackages": true,
          }
        }
      }
    };

    final res = await _api.postJson(endpoint, body);
    final apiRes = DepsApiResponse<Map<String, dynamic>>.fromResponse(
      res,
      parseData: (rawData) {
        if (rawData is Map<String, dynamic>) {
          if (rawData.containsKey('data') && rawData['data'] is Map<String, dynamic>) {
            return rawData['data'] as Map<String, dynamic>;
          }
          return rawData;
        }
        return {};
      },
    );

    if (apiRes.isSuccess && apiRes.data != null && apiRes.data!.isNotEmpty) {
      return apiRes.data;
    }
    return parseDataMap(res);
  }

  /// Submit DEPS form (Create DEPS) with multipart attachments (DEP-03)
  Future<Map<String, dynamic>?> submitAddDeps({
    required Map<String, dynamic> dataPayload,
    required List<Map<String, dynamic>> filesMetaList,
    required List<MultipartFilePath> files,
  }) async {
    final endpoint = Endpoints.addDeps();

    final fields = <String, String>{
      'data': jsonEncode(dataPayload),
      'filesMeta': jsonEncode(filesMetaList), // Consistently encode as JSON Array (DEP-03)
    };

    final res = await _api.postMultipartFromPaths(
      endpoint,
      fields: fields,
      files: files,
    );

    if (res is Map<String, dynamic>) {
      return res;
    }
    return null;
  }

  /// Fetch full DEPS details for editing
  Future<Map<String, dynamic>?> fetchDepsDetails(String depsId) async {
    final endpoint = Endpoints.detailsDeps(depsId);
    final body = <String, dynamic>{
      "include": {
        "cn": {
          "select": {
            "id": true,
            "gcNumber": true,
            "gcDate": true,
            "totalPackages": true,
            "shipmentDetails": {
              "select": {
                "ghuName": true,
                "labelSerials": true,
                "serials": true
              }
            }
          }
        },
        "bookingRequest": {
          "select": {
            "bookingNo": true
          }
        },
        "bookingBranch": {
          "select": {
            "branchName": true,
            "nameCode": true
          }
        },
        "deliveryBranch": {
          "select": {
            "branchName": true,
            "nameCode": true
          }
        },
        "customer": {
          "select": {
            "name": true,
            "nameCode": true
          }
        },
        "incidents": {
          "include": {
            "depsReason": {
              "select": {
                "id": true,
                "codeValue": true
              }
            },
            "depsIncidentStatus": {
              "select": {
                "id": true,
                "codeValue": true
              }
            },
            "investigationFinding": {
              "select": {
                "id": true,
                "codeValue": true
              }
            },
            "recoverySettlementMode": {
              "select": {
                "id": true,
                "codeValue": true
              }
            },
            "responsiblePersons": true
          }
        }
      }
    };

    try {
      final res = await _api.postJson(endpoint, body);
      return parseDataMap(res);
    } catch (_) {}
    return null;
  }

  /// Submit updated DEPS record (DEP-03)
  Future<Map<String, dynamic>?> submitUpdateDeps({
    required String depsId,
    required Map<String, dynamic> dataPayload,
    required List<Map<String, dynamic>> filesMetaList,
    required List<MultipartFilePath> files,
  }) async {
    final endpoint = Endpoints.updateDeps(depsId);

    final fields = <String, String>{
      'data': jsonEncode(dataPayload),
      'filesMeta': jsonEncode(filesMetaList), // Consistently encode as JSON Array (DEP-03)
    };

    final res = await _api.postMultipartFromPaths(
      endpoint,
      fields: fields,
      files: files,
    );

    if (res is Map<String, dynamic>) {
      return res;
    }
    return null;
  }

  /// Save Investigation details for a DEPS incident
  Future<Map<String, dynamic>?> saveInvestigation({
    required String incidentId,
    required Map<String, dynamic> payload,
  }) async {
    final endpoint = Endpoints.saveInvestigation(incidentId);
    final res = await _api.putJson(endpoint, payload);

    if (res is Map<String, dynamic>) {
      return res;
    }
    return null;
  }

  /// Fetch DEPS document type categories
  Future<List<String>> fetchDocumentTypes() async {
    final endpoint = Endpoints.searchDocumentType();
    final body = {
      "sortBy": "category",
      "sortOrder": "asc",
      "filters": {
        "documentType": {
          "codeValue": {"equals": "DEPS"}
        }
      }
    };

    try {
      final response = await _api.postJson(endpoint, body);
      final rawData = response?['data']?['data'] as List?;
      if (rawData != null && rawData.isNotEmpty) {
        final Set<String> categories = {};
        for (final item in rawData) {
          if (item is Map) {
            final catObj = item['category'];
            if (catObj is List) {
              for (final c in catObj) {
                if (c != null && c.toString().trim().isNotEmpty) {
                  categories.add(c.toString().trim());
                }
              }
            } else if (catObj != null && catObj.toString().trim().isNotEmpty) {
              categories.add(catObj.toString().trim());
            }
          }
        }
        if (categories.isNotEmpty) {
          return categories.toList()..sort();
        }
      }
    } catch (_) {}
    return [];
  }
}
