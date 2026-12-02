import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import 'package:http_parser/http_parser.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../models/vendor_team_models.dart';

class VendorTeamRepository {
  final ApiService _apiService;

  VendorTeamRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  /// Fetches paginated vendor team members with optional search and filters.
  Future<PaginationResult<VendorTeamMember>> fetchVendorTeamPage({
    required int page,
    required int limit,
    required String sortBy,
    required String sortOrder,
    Map<String, dynamic>? activeFilters,
    String? searchQuery,
  }) async {
    final body = <String, dynamic>{
      'page': page,
      'limit': limit,
      'sortBy': sortBy,
      'sortOrder': sortOrder,
      'include': {
        'attachments': true,
        'role': {
          'select': {'nameCode': true},
        },
        'vendor': {
          'select': {'id': true, 'nameCode': true},
        },
      },
    };

    final Map<String, dynamic> combinedFilters = {};
    if (activeFilters != null && activeFilters.isNotEmpty) {
      combinedFilters.addAll(activeFilters);
    }
    final trimmedQuery = searchQuery?.trim() ?? '';
    if (trimmedQuery.isNotEmpty) {
      combinedFilters['OR'] = [
        {
          'firstName': {
            'contains': trimmedQuery,
          }
        },
        {
          'lastName': {
            'contains': trimmedQuery,
          }
        },
        {
          'teamMember': {
            'contains': trimmedQuery,
          }
        }
      ];
    }
    if (combinedFilters.isNotEmpty) {
      body['filters'] = combinedFilters;
    }

    final response = await _apiService.postJson(Endpoints.searchVendorTeam(), body);
    final parsed = VendorTeamSearchResponse.fromJson(Map<String, dynamic>.from(response ?? {}));

    if (parsed.status?.toLowerCase() != 'success') {
      final msg = parsed.message ?? 'Failed to load vendor team';
      throw Exception(msg);
    }

    final data = parsed.data;
    return PaginationResult(
      items: data?.data ?? [],
      totalPages: data?.totalPages ?? 1,
      totalRecords: data?.totalRecords ?? 0,
    );
  }

  /// Updates vendor team member basic details (e.g., status/toggle).
  Future<Map<String, dynamic>?> updateVendorTeamStatus({
    required String id,
    required Map<String, dynamic> data,
  }) async {
    final response = await _apiService.putMultipartFromPaths(
      Endpoints.updateVendorTeam(id),
      fields: {'data': jsonEncode(data)},
      headers: {'accept': 'application/json'},
      files: const [],
    );

    if (response is Map) {
      return Map<String, dynamic>.from(response);
    }
    return null;
  }

  /// Fetches single member details by ID.
  Future<VendorTeamMember?> fetchMemberDetails(String id) async {
    final response = await _apiService.postJson(
      Endpoints.searchVendorTeam(),
      {
        "page": 1,
        "limit": 1,
        "filters": {
          "id": {"equals": id}
        },
        "include": {
          "attachments": true,
          "role": {"select": {"nameCode": true}},
          "vendor": {"select": {"id": true, "nameCode": true}},
        },
      },
    );

    if (response != null && response['data'] != null) {
      final list = response['data']['data'] as List?;
      if (list != null && list.isNotEmpty) {
        return VendorTeamMember.fromJson(Map<String, dynamic>.from(list.first as Map));
      }
    }
    return null;
  }

  /// Fetches available roles.
  Future<List<Map<String, String>>> fetchRoles() async {
    final response = await _apiService.postJson(Endpoints.searchRole(), {"page": 1, "limit": 200});
    if (response != null && response['data'] != null) {
      final list = response['data']['data'] as List;
      return list
          .map<Map<String, String>>(
            (e) => {
              "id": e['id'].toString(),
              "name": e['roleName']?.toString() ?? e['nameCode']?.toString() ?? '',
            },
          )
          .toList();
    }
    return [];
  }

  /// Fetches available document types.
  Future<List<Map<String, String>>> fetchDocumentTypes() async {
    final response = await _apiService.postJson(
      Endpoints.searchGeneralCode(),
      {
        "page": 1,
        "limit": 200,
        "filters": {"codeType": "DocumentType"},
        "sortBy": "codeValue",
        "sortOrder": "asc",
      },
    );

    if (response != null && response['data'] != null) {
      final list = response['data']['data'] as List;
      return list
          .map<Map<String, String>>(
            (e) => {
              "value": e['codeValue']?.toString() ?? '',
              "label": e['description']?.toString() ?? e['codeValue']?.toString() ?? '',
            },
          )
          .toList();
    }
    return [];
  }

  /// Submits (creates or updates) a vendor team member with attachments.
  Future<Map<String, dynamic>?> submitVendorTeamMember({
    required Map<String, dynamic> data,
    required List<File> attachments,
    required String documentType,
    String? documentNumber,
    String? description,
    String? editingMemberId,
  }) async {
    final filesMetaList = <Map<String, dynamic>>[];
    final files = <MultipartFilePath>[];

    for (int i = 0; i < attachments.length; i++) {
      final f = attachments[i];
      final filename = _basename(f.path);
      final size = await f.length();
      final lastModified = (await f.lastModified()).millisecondsSinceEpoch;
      final mime = _guessMimeType(filename);
      final uniqueId = '${DateTime.now().millisecondsSinceEpoch}_$i';

      files.add(
        MultipartFilePath(
          field: 'files',
          path: f.path,
          filename: filename,
          contentType: _toMediaType(mime),
        ),
      );

      filesMetaList.add({
        "id": uniqueId,
        "uniqueId": uniqueId,
        "name": filename,
        "size": size,
        "type": mime,
        "lastModified": lastModified,
        "objectURL": "",
        "originalFile": {},
        "documentType": documentType,
        if (documentNumber != null && documentNumber.isNotEmpty) "documentNumber": documentNumber,
        if (description != null && description.isNotEmpty) "description": description,
      });
    }

    final isEditing = editingMemberId != null;
    final endpoint = isEditing ? Endpoints.updateVendorTeam(editingMemberId) : Endpoints.addVendorTeam();

    final fields = <String, String>{
      'data': jsonEncode(data),
    };
    if (filesMetaList.isNotEmpty) {
      fields['filesMeta'] = jsonEncode(
        filesMetaList.length == 1 ? filesMetaList.first : filesMetaList,
      );
    }

    final response = isEditing
        ? await _apiService.putMultipartFromPaths(
            endpoint,
            fields: fields,
            headers: {'accept': 'application/json'},
            files: files,
          )
        : await _apiService.postMultipartFromPaths(
            endpoint,
            fields: fields,
            headers: {'accept': 'application/json'},
            files: files,
          );

    if (response is Map) {
      return Map<String, dynamic>.from(response);
    }
    return null;
  }

  static String _basename(String path) {
    final normalized = path.replaceAll('\\', Platform.pathSeparator);
    final parts = normalized.split(Platform.pathSeparator);
    return parts.isEmpty ? path : parts.last;
  }

  static String _guessMimeType(String filename) {
    final n = filename.toLowerCase();
    if (n.endsWith('.jpg') || n.endsWith('.jpeg')) return 'image/jpeg';
    if (n.endsWith('.png')) return 'image/png';
    if (n.endsWith('.pdf')) return 'application/pdf';
    return 'application/octet-stream';
  }

  static MediaType _toMediaType(String mime) {
    final parts = mime.split('/');
    if (parts.length == 2) return MediaType(parts[0], parts[1]);
    return MediaType('application', 'octet-stream');
  }
}
