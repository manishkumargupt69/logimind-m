import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:transportation/core/utils/id_utils.dart';
import 'package:http_parser/http_parser.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/features/operations/planning/tripPlanning/models/tripPlanningModels.dart';
import '../filter/cn_filter.dart';
import '../models/cn_deps_model.dart';
import '../models/cn_model.dart';

class CnRepository {
  final ApiService _apiService;

  CnRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  /// Fetches paginated Consignment Notes (CN / GC) matching criteria.
  Future<PaginationResult<CnModel>> fetchCnList({
    required int page,
    required int limit,
    String? searchQuery,
    String? sortBy,
    String? sortOrder,
    Map<String, dynamic>? activeFilters,
  }) async {
    try {
      final body = <String, dynamic>{
        "page": page,
        "limit": limit,
        "sortBy": (sortBy != null && sortBy.isNotEmpty) ? sortBy : "createdAt",
        "sortOrder": (sortOrder != null && sortOrder.isNotEmpty) ? sortOrder : "desc",
        "include": Map<String, dynamic>.from(CNManagementFilter.fetchGcList['include'] as Map),
      };

      if (activeFilters != null && activeFilters.isNotEmpty) {
        body['filters'] = activeFilters;
      }

      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        body['search'] = {
          "name": searchQuery.trim(),
        };
      }

      final uri = Endpoints.searchGc();
      final response = await _apiService.postJson(uri, body);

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
            .map((e) => CnModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();

        return PaginationResult<CnModel>(
          items: items,
          totalPages: totalPages,
          totalRecords: totalRecords,
        );
      }

      return const PaginationResult<CnModel>(
        items: [],
        totalPages: 1,
        totalRecords: 0,
      );
    } catch (e) {
      log('CnRepository.fetchCnList error: $e');
      rethrow;
    }
  }

  /// Confirms a Consignment Note (GC) by ID.
  Future<({bool isSuccess, String message})> confirmGc(String id, {String? gcNumber}) async {
    try {
      final uri = Endpoints.confirmGc(id);
      final body = (gcNumber != null && gcNumber.trim().isNotEmpty)
          ? {"gcNumber": gcNumber.trim()}
          : <String, dynamic>{};
      final response = await _apiService.putJson(uri, body);

      if (response != null && (response['status'] == 'success' || response['success'] == true)) {
        final msg = response['message']?.toString() ?? 'CN confirmed successfully';
        return (isSuccess: true, message: msg);
      } else {
        final msg = response?['message']?.toString() ?? 'Failed to confirm CN';
        return (isSuccess: false, message: msg);
      }
    } catch (e) {
      log('CnRepository.confirmGc error: $e');
      return (isSuccess: false, message: e.toString());
    }
  }

  static String _formatDate(dynamic dt) {
    if (dt == null) return '—';
    final s = dt.toString().trim();
    if (s.isEmpty) return '—';
    try {
      final d = DateTime.parse(s);
      return DateFormat('dd-MMM-yyyy hh:mm a').format(d.isUtc ? d.toLocal() : d);
    } catch (_) {
      return s;
    }
  }

  /// Fetches GC shipment serials and DEPS history for a given Consignment Note.
  Future<CnDepsDetailsResult> fetchCnDepsDetails(
    String cnId, [
    String fallbackGcNumber = '',
  ]) async {
    try {
      final gcDetailsFuture = _apiService
          .postJson(
            Endpoints.detailsGc(cnId),
            CNManagementFilter.fetchPrintLabelDetails,
          )
          .catchError((_) => null);

      final depsFuture = _apiService
          .postJson(
            Endpoints.depsByCn(cnId),
            const <String, dynamic>{},
          )
          .catchError((_) => null);

      final results = await Future.wait([gcDetailsFuture, depsFuture]);
      final gcResponse = results[0];
      final depsResponse = results[1];

      String gcNumber = fallbackGcNumber;
      final List<CnDepsSerialItem> serials = [];
      if (gcResponse is Map && (gcResponse['status'] == 'success' || gcResponse['success'] == true)) {
        final rawData = gcResponse['data'];
        final data = (rawData is Map && rawData['data'] is Map)
            ? rawData['data'] as Map<String, dynamic>
            : (rawData is Map ? rawData as Map<String, dynamic> : <String, dynamic>{});

        final fetchedNo = data['gcNumber']?.toString().trim();
        if (fetchedNo != null && fetchedNo.isNotEmpty) {
          gcNumber = fetchedNo;
        }

        final shipmentDetails = data['shipmentDetails'];
        if (shipmentDetails is List) {
          int sl = 1;
          for (final s in shipmentDetails.whereType<Map>()) {
            final ghuName = (s['ghuName'] ?? s['ghuCode'] ?? s['name'] ?? '—').toString();
            final labelSerials = s['labelSerials'];
            final rawSerials = s['serials'];
            if (labelSerials is List && labelSerials.isNotEmpty) {
              for (final ls in labelSerials) {
                final sn = (ls is Map ? ls['serialNo'] : ls)?.toString().trim() ?? '';
                final count = (ls is Map ? ls['depsCount'] : null);
                if (sn.isNotEmpty) {
                  serials.add(CnDepsSerialItem(
                    slNo: sl++,
                    ghuName: ghuName,
                    serialNo: sn,
                    depsCount: count is num ? count.toInt() : (int.tryParse('$count') ?? 0),
                  ));
                }
              }
            } else if (rawSerials is List && rawSerials.isNotEmpty) {
              for (final ser in rawSerials) {
                final sn = (ser is Map ? ser['serialNo'] : ser)?.toString().trim() ?? '';
                final count = (ser is Map ? ser['depsCount'] : null);
                if (sn.isNotEmpty) {
                  serials.add(CnDepsSerialItem(
                    slNo: sl++,
                    ghuName: ghuName,
                    serialNo: sn,
                    depsCount: count is num ? count.toInt() : (int.tryParse('$count') ?? 0),
                  ));
                }
              }
            }
          }
        }
      }

      final List<CnDepsIncidentItem> incidents = [];
      if (depsResponse is Map && (depsResponse['status'] == 'success' || depsResponse['success'] == true)) {
        final data = depsResponse['data'];
        if (data is Map) {
          final defaultCaseNumber = data['depsCaseNumber']?.toString() ?? '—';
          final rawIncidents = data['incidents'] ?? data['depsIncidents'];
          if (rawIncidents is List) {
            int seq = 1;
            for (final inc in rawIncidents.whereType<Map>()) {
              final loc = inc['incidentLocation']?.toString().trim() ?? '';
              final evt = inc['incidentEvent']?.toString().trim() ?? '';
              String locEvt = loc;
              if (evt.isNotEmpty) {
                locEvt = loc.isNotEmpty ? '$evt @ $loc' : evt;
              }
              if (locEvt.isEmpty) locEvt = '—';

              String pkgNo = inc['packageNumber']?.toString().trim() ?? '';
              if (pkgNo.isEmpty && inc['packageNumbers'] is List) {
                pkgNo = (inc['packageNumbers'] as List)
                    .map((e) => e.toString().trim())
                    .where((e) => e.isNotEmpty)
                    .join(', ');
              }
              if (pkgNo.isEmpty) pkgNo = '—';

              incidents.add(CnDepsIncidentItem(
                seq: seq++,
                caseNumber: inc['depsCaseNumber']?.toString() ?? defaultCaseNumber,
                incidentNumber: inc['depsIncidentNumber']?.toString() ?? '—',
                ghuSerial: pkgNo,
                locationEvent: locEvt,
                incidentDate: _formatDate(inc['incidentDateTime'] ?? inc['incidentDate']),
                reportedDate: _formatDate(inc['incidentReportingDateTime'] ?? inc['reportDate'] ?? inc['createdAt']),
                depsType: (inc['depsType'] ?? 'Damage').toString(),
                damageType: (inc['damageType'] ?? '—').toString(),
                damageSeverity: (inc['damageSeverity'] ?? '—').toString(),
              ));
            }
          }
        }
      }

      return CnDepsDetailsResult(
        gcNumber: gcNumber,
        serials: serials,
        incidents: incidents,
      );
    } catch (e) {
      log('CnRepository.fetchCnDepsDetails error: $e');
      rethrow;
    }
  }

  /// Fetches POD details & attachments for a Consignment Note (CN).
  Future<Map<String, dynamic>?> fetchCnPodDetails(String cnId) async {
    try {
      final response = await _apiService.postJson(
        Endpoints.detailsGc(cnId),
        {
          "select": {
            "attachments": true,
            "gcNumber": true,
            "gcDate": true,
          }
        },
      );
      if (response is Map && (response['status'] == 'success' || response['success'] == true)) {
        final rawData = response['data'];
        final data = (rawData is Map && rawData['data'] is Map)
            ? rawData['data'] as Map<String, dynamic>
            : (rawData is Map ? rawData as Map<String, dynamic> : <String, dynamic>{});
        return data;
      }
    } catch (e) {
      log('CnRepository.fetchCnPodDetails error: $e');
      rethrow;
    }
    return null;
  }

  /// Fetches booking jobs associated with a CN for Add Trip.
  Future<List<TripBookingJob>> fetchJobsForCn(String cnId) async {
    try {
      final response = await _apiService.postJson(
        Endpoints.fetchJobs(),
        {
          "cnIds": [cnId]
        },
      );
      if (response != null && response['status'] == 'success') {
        final List rawJobs = response['data'] ?? [];
        return rawJobs
            .map((e) => TripBookingJob.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    } catch (e) {
      log('CnRepository.fetchJobsForCn error: $e');
      rethrow;
    }
    return [];
  }

  /// Saves POD for a Consignment Note (CN).
  Future<({bool isSuccess, String message})> saveCnPod({
    required String cnId,
    required String cnNumber,
    required bool podOk,
    required String remarks,
    required String documentType,
    required String documentNumber,
    required String description,
    required List<File> files,
  }) async {
    try {
      final filesMetaList = <Map<String, dynamic>>[];
      final multipartFiles = <MultipartFilePath>[];

      for (int i = 0; i < files.length; i++) {
        final file = files[i];
        final uniqueId = IdUtils.generate19CharId();
        final rawFileName = file.path.split(Platform.pathSeparator).last;

        filesMetaList.add({
          "uniqueId": uniqueId,
          "cnId": cnId,
          "cnNumber": cnNumber,
          "documentType": documentType,
          "documentNumber": documentNumber,
          "description": description,
        });

        final ext = rawFileName.split('.').last.toLowerCase();
        MediaType? mediaType;
        if (ext == 'jpg' || ext == 'jpeg') {
          mediaType = MediaType('image', 'jpeg');
        } else if (ext == 'png') {
          mediaType = MediaType('image', 'png');
        } else if (ext == 'pdf') {
          mediaType = MediaType('application', 'pdf');
        }

        multipartFiles.add(
          MultipartFilePath(
            field: 'files',
            path: file.path,
            filename: rawFileName,
            contentType: mediaType,
          ),
        );
      }

      final dataMap = {
        "cnId": cnId,
        "cnNumber": cnNumber,
        "podStatus": podOk ? "OK" : "NOT OK",
        "remarks": remarks,
      };

      final fields = <String, String>{
        "filesMeta": jsonEncode(filesMetaList),
        "data": jsonEncode(dataMap),
      };

      final uri = Endpoints.saveCnPod();
      final response = await _apiService.postMultipartFromPaths(
        uri,
        fields: fields,
        files: multipartFiles,
      );

      if (response is Map &&
          (response['success'] == true ||
              response['status'] == 'success' ||
              response['statusCode'] == 200 ||
              response['code'] == 200 ||
              response['data'] != null)) {
        final msg = response['message']?.toString() ?? 'CN POD status updated successfully.';
        return (isSuccess: true, message: msg);
      } else {
        final msg = (response is Map ? response['message'] : null) ?? 'Failed to update CN POD status.';
        return (isSuccess: false, message: msg.toString());
      }
    } catch (e) {
      log('CnRepository.saveCnPod error: $e');
      return (isSuccess: false, message: 'Error updating CN POD: $e');
    }
  }
}
