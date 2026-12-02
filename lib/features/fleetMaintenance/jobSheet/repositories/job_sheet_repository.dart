import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/local_storage/storage_helper.dart';
import '../models/job_sheet_models.dart';

/// Repository for the Job Sheet module.
/// Encapsulates data layer operations and network requests.
class JobSheetRepository {
  final ApiService _apiService;

  JobSheetRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  ApiService get apiService => _apiService;

  // ---------------------------------------------------------------------------
  // LIST & SEARCH
  // ---------------------------------------------------------------------------

  /// Fetches paginated Job Sheet records with search, filters, and includes.
  Future<PaginationResult<JobSheetRecord>> searchJobSheets({
    required int page,
    required int limit,
    String sortBy = 'createdAt',
    String sortOrder = 'desc',
    String? searchQuery,
    Map<String, dynamic> activeFilters = const {},
  }) async {
    final body = <String, dynamic>{
      'page': page,
      'limit': limit,
      'sortBy': sortBy,
      'sortOrder': sortOrder,
      'search': (searchQuery != null && searchQuery.isNotEmpty) ? {'name': searchQuery} : '',
      'filters': activeFilters.isNotEmpty ? activeFilters : {},
      'include': {
        'status': {
          'select': {'codeValue': true}
        },
        'tyreSupervisor': {
          'select': {'name': true, 'nameCode': true}
        },
        'vehicle': {
          'select': {
            'model': {
              'select': {'modelName': true}
            },
            'totalTyres': true
          }
        }
      },
    };

    final response = await _apiService.postJson(
      Endpoints.searchJobSheet(),
      body,
    );

    final parsed = JobSheetSearchResponse.fromJson(
      Map<String, dynamic>.from(response ?? {}),
    );

    if (parsed.status?.toLowerCase() != 'success') {
      final msg = parsed.message ?? 'Failed to load Job Sheets';
      throw Exception(msg);
    }

    final data = parsed.data;
    return PaginationResult(
      items: data?.data ?? [],
      totalPages: data?.totalPages ?? 1,
      totalRecords: data?.totalRecords ?? 0,
    );
  }

  // ---------------------------------------------------------------------------
  // DETAILS
  // ---------------------------------------------------------------------------

  /// Fetches comprehensive Job Sheet details by ID.
  Future<Map<String, dynamic>?> fetchJobSheetDetails(String id) async {
    try {
      final response = await _apiService.postJson(
        Endpoints.detailsJobSheet(id),
        {
          "include": {
            "ormDetails": true,
            "attachments": true,
            "status": {"select": {"codeValue": true}},
            "tyreSupervisor": true,
            "supervisor": true,
            "store": {"select": {"id": true, "storeName": true}},
            "type": {"select": {"codeValue": true}},
            "driverComplaints": {
              "include": {
                "attachments": {
                  "select": {
                    "id": true,
                    "moduleName": true,
                    "documentType": true,
                    "documentNumber": true,
                    "attachmentUrl": true,
                    "signedUrl": true
                  }
                },
                "workGroup": {
                  "select": {
                    "id": true,
                    "itemWorkSubGroup": {
                      "select": {"id": true, "codeValue": true}
                    }
                  }
                },
                "workItem": {
                  "select": {"nameCode": true, "id": true}
                }
              },
              "orderBy": {"lineNo": "asc"}
            },
            "preventiveMaintenances": {
              "include": {
                "attachments": {
                  "select": {
                    "id": true,
                    "moduleName": true,
                    "documentType": true,
                    "documentNumber": true,
                    "attachmentUrl": true,
                    "signedUrl": true
                  }
                },
                "workGroup": {
                  "select": {
                    "id": true,
                    "itemWorkSubGroup": {
                      "select": {"id": true, "codeValue": true}
                    }
                  }
                },
                "workItem": {
                  "select": {"nameCode": true, "id": true}
                },
                "scheduleDetail": true
              },
              "orderBy": {"lineNo": "asc"}
            },
            "materialRequirements": {
              "include": {
                "itemGroup": true,
                "itemSubGroup": true,
                "item": true,
                "stockStatus": true,
                "inventoryStatus": true
              },
              "orderBy": {"lineNo": "asc"}
            },
            "mechanics": {
              "include": {
                "mechanic": true,
                "workSubGroup": true,
                "workItem": true,
                "status": {"select": {"codeValue": true}}
              }
            }
          }
        },
      );
      if (response != null && response['status'] == 'success') {
        return response['data']?['data'] as Map<String, dynamic>?;
      }
    } catch (e) {
      debugPrint('JobSheetRepository.fetchJobSheetDetails error: $e');
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // OPERATIONAL ACTIONS (CLOSE & CANCEL)
  // ---------------------------------------------------------------------------

  /// Operationally closes a Job Sheet with material items.
  Future<Map<String, dynamic>> closeJobSheetOperationally(
    String id,
    List<Map<String, dynamic>> materials, {
    String? branchId,
  }) async {
    final String urlString = '${Endpoints.baseUrl}/jobSheet/close-jobSheet/$id';
    final Map<String, dynamic> payload = {"materials": materials};

    final token = await StorageHelper.getToken();
    final companyId = await StorageHelper.getSelectedCompanyId();
    final roleId = await StorageHelper.getSelectedRoleId();
    final branchIdHeader = (branchId != null && branchId.isNotEmpty)
        ? branchId
        : await StorageHelper.getSelectedBranchId();

    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json, text/plain, */*',
      'x-platform': 'MOBILE',
    };

    if (token != null) headers['Authorization'] = token;
    if (companyId != null) {
      headers['Company'] = companyId;
      headers['company'] = companyId;
    }
    if (branchIdHeader != null) {
      headers['Branch'] = branchIdHeader;
      headers['branch'] = branchIdHeader;
    }
    if (roleId != null) {
      headers['Role'] = roleId;
      headers['role'] = roleId;
    }

    final response = await http.put(
      Uri.parse(urlString),
      headers: headers,
      body: jsonEncode(payload),
    ).timeout(const Duration(seconds: 15));

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  /// Cancels a Job Sheet with remarks.
  Future<Map<String, dynamic>> cancelJobSheet(
    String id,
    String remarks, {
    String? branchId,
  }) async {
    final String urlString = '${Endpoints.baseUrl}/jobSheet/cancel-jobSheet/$id';
    final Map<String, dynamic> payload = {"remarks": remarks};

    final token = await StorageHelper.getToken();
    final companyId = await StorageHelper.getSelectedCompanyId();
    final roleId = await StorageHelper.getSelectedRoleId();
    final branchIdHeader = (branchId != null && branchId.isNotEmpty)
        ? branchId
        : await StorageHelper.getSelectedBranchId();

    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json, text/plain, */*',
      'x-platform': 'MOBILE',
    };

    if (token != null) headers['Authorization'] = token;
    if (companyId != null) {
      headers['Company'] = companyId;
      headers['company'] = companyId;
    }
    if (branchIdHeader != null) {
      headers['Branch'] = branchIdHeader;
      headers['branch'] = branchIdHeader;
    }
    if (roleId != null) {
      headers['Role'] = roleId;
      headers['role'] = roleId;
    }

    final response = await http.put(
      Uri.parse(urlString),
      headers: headers,
      body: jsonEncode(payload),
    ).timeout(const Duration(seconds: 15));

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  // ---------------------------------------------------------------------------
  // LOOKUPS & DROPDOWNS
  // ---------------------------------------------------------------------------

  Future<dynamic> searchVendors(Map<String, dynamic> payload) {
    return _apiService.postJson(Endpoints.searchVendor(), payload);
  }

  Future<dynamic> searchGeneralCodes(Map<String, dynamic> payload) {
    return _apiService.postJson(Endpoints.searchGeneralCode(), payload);
  }

  Future<dynamic> searchStores(Map<String, dynamic> payload) {
    return _apiService.postJson(Endpoints.searchStore(), payload);
  }

  Future<dynamic> searchLocations(Map<String, dynamic> payload) {
    return _apiService.postJson(Endpoints.searchLocation(), payload);
  }

  Future<dynamic> searchUsers(Map<String, dynamic> payload) {
    return _apiService.postJson(Endpoints.searchUser(), payload);
  }

  Future<dynamic> searchProcessLevels(Map<String, dynamic> payload) {
    return _apiService.postJson(Endpoints.searchProcessLevel(), payload);
  }

  Future<dynamic> searchTripSheets(Map<String, dynamic> payload) {
    return _apiService.postJson(Endpoints.searchTripSheet(), payload);
  }

  Future<dynamic> searchEmployees(Map<String, dynamic> payload) {
    return _apiService.postJson(Endpoints.searchEmployee(), payload);
  }

  Future<dynamic> searchVehicles(Map<String, dynamic> payload) {
    return _apiService.postJson(Endpoints.searchVehicle(), payload);
  }

  Future<dynamic> searchVehicleDailyKilometer(Map<String, dynamic> payload) {
    return _apiService.postJson(Endpoints.searchVehicleDailyKilometer(), payload);
  }

  // ---------------------------------------------------------------------------
  // PARTS, WORK ITEMS & INVENTORY
  // ---------------------------------------------------------------------------

  Future<dynamic> searchItemWorkSubGroups(Map<String, dynamic> payload) {
    return _apiService.postJson(Endpoints.searchItemWorkSubGroup(), payload);
  }

  Future<dynamic> searchItemGroups(Map<String, dynamic> payload) {
    return _apiService.postJson(Endpoints.searchItemGroup(), payload);
  }

  Future<dynamic> searchItemSubGroups(Map<String, dynamic> payload) {
    return _apiService.postJson(Endpoints.searchItemSubGroup(), payload);
  }

  Future<dynamic> searchItems(Map<String, dynamic> payload) {
    return _apiService.postJson(Endpoints.searchItem(), payload);
  }

  Future<dynamic> searchOnHandInventory(Map<String, dynamic> payload) {
    return _apiService.postJson(Endpoints.searchOnHandInventory(), payload);
  }

  Future<dynamic> searchWorkItems(Map<String, dynamic> payload) {
    return _apiService.postJson(
      Uri.parse('${Endpoints.baseUrl}/jobSheet/search-work-items'),
      payload,
    );
  }

  Future<dynamic> searchMaterialsAgainstJobSheet(Map<String, dynamic> payload) {
    return _apiService.postJson(
      Uri.parse('${Endpoints.baseUrl}/materialAgainstJobsheet/search-material-against-jobSheet'),
      payload,
    );
  }

  Future<dynamic> searchMechanicMaster(Map<String, dynamic> payload) {
    return _apiService.postJson(
      Uri.parse('${Endpoints.baseUrl}/mechanicMaster/search-mechanicMaster'),
      payload,
    );
  }

  Future<dynamic> searchDriverCounselling(Map<String, dynamic> payload) {
    return _apiService.postJson(
      Uri.parse('${Endpoints.baseUrl}/driverCounselling/search-driverCounselling'),
      payload,
    );
  }

  Future<dynamic> searchPreventiveWorkItems(Map<String, dynamic> payload) {
    return _apiService.postJson(
      Uri.parse('${Endpoints.baseUrl}/jobSheet/preventive-work-items'),
      payload,
    );
  }

  // ---------------------------------------------------------------------------
  // VEHICLE TOOLS & ORM VERIFICATION
  // ---------------------------------------------------------------------------

  Future<dynamic> searchOnRoadMaintenance(Map<String, dynamic> payload) {
    return _apiService.postJson(Endpoints.searchOnRoadMaintenance(), payload);
  }

  Future<dynamic> fetchActiveToolsByVehicle(String vehicleId) {
    return _apiService.postJson(
      Endpoints.activeToolsByVehicle(),
      {'vehicleId': vehicleId},
    );
  }

  Future<dynamic> fetchVehicleToolsFromJobSheet(String id, Map<String, dynamic> payload) {
    return _apiService.postJson(Endpoints.detailsJobSheet(id), payload);
  }

  Future<dynamic> verifyTools(Map<String, dynamic> payload) {
    return _apiService.postJson(Endpoints.verifyTools(), payload);
  }

  Future<dynamic> fetchOrmDetails(String ormId, Map<String, dynamic> payload) {
    return _apiService.postJson(
      Uri.parse('${Endpoints.baseUrl}/onRoadMaintenance/details-onRoadMaintenance/$ormId'),
      payload,
    );
  }

  Future<dynamic> searchDocumentTypes(Map<String, dynamic> payload) {
    return _apiService.postJson(
      Uri.parse('${Endpoints.baseUrl}/documentType/search-documentType'),
      payload,
    );
  }

  Future<dynamic> verifyOrm(String ormId) {
    return _apiService.putJson(
      Uri.parse('${Endpoints.baseUrl}/onRoadMaintenance/verify-onRoadMaintenance/$ormId'),
      {},
    );
  }

  Future<dynamic> updateJobSheetJson(String id, Map<String, dynamic> payload) {
    return _apiService.putJson(Endpoints.updateJobSheet(id), payload);
  }

  // ---------------------------------------------------------------------------
  // DRAFT SAVING, DOCUMENT UPLOADS & SUBMISSIONS
  // ---------------------------------------------------------------------------

  /// Fetches Job Sheet details with a custom payload (e.g. for attachments or step data).
  Future<dynamic> fetchJobSheetDetailsCustom(String id, Map<String, dynamic> payload) {
    return _apiService.postJson(Endpoints.detailsJobSheet(id), payload);
  }

  /// Adds a new JobSheet via JSON.
  Future<dynamic> addJobSheetJson(Map<String, dynamic> payload) {
    return _apiService.postJson(Endpoints.addJobSheet(), payload);
  }

  /// Adds a new JobSheet via multipart (with files/audio).
  Future<dynamic> addJobSheetMultipart({
    required Map<String, String> fields,
    List<MultipartFilePath>? files,
  }) {
    return _apiService.postMultipartFromPaths(
      Endpoints.addJobSheet(),
      fields: fields,
      files: files,
    );
  }

  /// Updates an existing JobSheet via multipart (with files/audio/documents).
  Future<dynamic> updateJobSheetMultipart(
    String id, {
    required Map<String, String> fields,
    List<MultipartFilePath>? files,
  }) {
    return _apiService.putMultipartFromPaths(
      Endpoints.updateJobSheet(id),
      fields: fields,
      files: files,
    );
  }
}
