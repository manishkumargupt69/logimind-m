import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:http_parser/http_parser.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/utils/id_utils.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../filter/trip_execution_detail_filter.dart';
import '../models/trip_execution_detail_model.dart';

class TripExecutionDetailRepository {
  final ApiService _apiService;

  TripExecutionDetailRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  /// Fetches trip details by tripId using `/trip/details-trip/{id}`.
  Future<TripExecutionDetail?> fetchTripDetails(String tripId) async {
    try {
      final payload = TripExecutionDetailFilter.buildTripDetailPayload(tripId);
      final response = await _apiService.postJson(Endpoints.detailsTrip(tripId), payload);

      if (response != null && (response['status'] == 'success' || response['data'] != null)) {
        return TripExecutionDetail.fromJson(Map<String, dynamic>.from(response));
      } else {
        final message = response?['message']?.toString() ?? 'Failed to load trip details';
        throw Exception(message);
      }
    } catch (e) {
      log('TripExecutionDetailRepository.fetchTripDetails error: $e');
      rethrow;
    }
  }

  /// Submits a route segment event (ARRIVE or DEPARTURE).
  Future<({bool isSuccess, String message})> submitRouteSegmentEvent({
    required String tripId,
    required String routeSegmentId,
    required String eventType,
    required DateTime eventDateTime,
    required String remarks,
  }) async {
    try {
      final payload = TripExecutionDetailFilter.buildSegmentEventPayload(
        tripId: tripId,
        routeSegmentId: routeSegmentId,
        eventType: eventType,
        eventDateTime: eventDateTime,
        remarks: remarks,
      );

      dynamic response;
      try {
        response = await _apiService.postMultipart(
          Endpoints.tripRouteSegment(),
          fields: {'data': jsonEncode(payload)},
          headers: {},
        );
      } catch (multipartErr) {
        debugPrint('Multipart route-segment failed, trying postJson: $multipartErr');
        response = await _apiService.postJson(
          Endpoints.tripRouteSegment(),
          payload,
        );
      }

      if (response != null &&
          (response['status'] == 'success' ||
              response['message']?.toString().toLowerCase().contains('success') == true ||
              response['data'] != null)) {
        final msg = response['message']?.toString() ?? '$eventType successfully saved';
        return (isSuccess: true, message: msg);
      } else {
        final msg = response?['message']?.toString() ?? 'Failed to submit $eventType';
        return (isSuccess: false, message: msg);
      }
    } catch (e) {
      debugPrint('TripExecutionDetailRepository.submitRouteSegmentEvent error: $e');
      return (isSuccess: false, message: 'Failed to record $eventType: ${e.toString()}');
    }
  }

  /// Submits batch consignment events (LOAD or UNLOAD).
  Future<({bool isSuccess, String message})> submitBatchCnEvents({
    required String tripId,
    required String routeSegmentId,
    required String eventType,
    required DateTime eventDateTime,
    required String remarks,
    required List<Map<String, dynamic>> items,
    String? bayId,
  }) async {
    try {
      final payload = TripExecutionDetailFilter.buildBatchCnEventsPayload(
        tripId: tripId,
        routeSegmentId: routeSegmentId,
        eventType: eventType,
        eventDateTime: eventDateTime,
        remarks: remarks,
        items: items,
        bayId: bayId,
      );

      dynamic response;
      try {
        response = await _apiService.postMultipart(
          Endpoints.tripRouteSegment(),
          fields: {'data': jsonEncode(payload)},
          headers: {},
        );
      } catch (multipartErr) {
        debugPrint('Multipart route-segment failed, trying postJson: $multipartErr');
        response = await _apiService.postJson(
          Endpoints.tripRouteSegment(),
          payload,
        );
      }

      if (response != null &&
          (response['status'] == 'success' ||
              response['message']?.toString().toLowerCase().contains('success') == true ||
              response['data'] != null)) {
        final msg = response['message']?.toString() ?? '$eventType successfully recorded';
        return (isSuccess: true, message: msg);
      } else {
        final msg = response?['message']?.toString() ?? 'Failed to submit $eventType';
        return (isSuccess: false, message: msg);
      }
    } catch (e) {
      debugPrint('TripExecutionDetailRepository.submitBatchCnEvents error: $e');
      return (isSuccess: false, message: 'Failed to record $eventType: ${e.toString()}');
    }
  }

  /// Fetches GHU options for dropdown selection from `/GHU/search-GHU`.
  Future<List<GhuOptionItem>> fetchGhuOptions() async {
    try {
      final response = await _apiService.postJson(
        Endpoints.searchGhu(),
        {
          "sortOrder": "asc",
          "sortBy": "nameCode",
          "page": 1,
          "limit": 50,
          "select": {
            "ghuCode": {
              "select": {
                "itemName": true,
                "serialNumber": true,
              }
            },
            "id": true,
            "code": true,
            "description": true,
            "nameCode": true,
            "uom": true,
          }
        },
      );
      if (response != null && response['data'] != null) {
        final data = response['data'];
        final list = (data is Map ? data['data'] : data) as List?;
        if (list != null) {
          return list
              .whereType<Map>()
              .map((e) => GhuOptionItem.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        }
      }
    } catch (e) {
      debugPrint('TripExecutionDetailRepository.fetchGhuOptions error: $e');
    }
    return [];
  }

  /// Resolves CN UUID via `/gc/search-gc` if the given identifier is not already a UUID.
  Future<String> resolveCnUuid(String effectiveCnId, String docNumber) async {
    final bool isUuid = RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$')
        .hasMatch(effectiveCnId);
    if (isUuid || effectiveCnId.isEmpty) return effectiveCnId;

    try {
      final gcRes = await _apiService.postJson(
        Endpoints.searchGc(),
        {
          "page": 1,
          "limit": 1,
          "filters": {
            "gcNumber": docNumber.isNotEmpty ? docNumber : effectiveCnId,
          },
          "select": {
            "id": true,
            "gcNumber": true,
          },
        },
      );
      if (gcRes is Map && gcRes['data'] != null) {
        final data = gcRes['data'];
        final list = (data is Map) ? data['data'] : data;
        if (list is List && list.isNotEmpty && list.first['id'] != null) {
          final resolvedId = list.first['id'].toString();
          debugPrint('[TripExecutionDetailRepository] Resolved CN UUID: $resolvedId');
          return resolvedId;
        }
      }
    } catch (err) {
      debugPrint('[TripExecutionDetailRepository] Failed to resolve CN UUID: $err');
    }
    return effectiveCnId;
  }

  /// Fetches DEPS history for a given consignment / GHU.
  Future<Map<String, dynamic>?> fetchDepsHistory(String cnId, {String? ghuSerialNo}) async {
    try {
      final effectiveCnId = await resolveCnUuid(cnId.trim(), cnId.trim());

      final payload = <String, dynamic>{};
      if (ghuSerialNo != null && ghuSerialNo.isNotEmpty && ghuSerialNo != '—') {
        payload["ghuSerialNo"] = ghuSerialNo;
      }

      final response = await _apiService.postJson(
        Endpoints.depsByCn(effectiveCnId),
        payload,
      );

      if (response is Map<String, dynamic>) {
        return response;
      }
      return null;
    } catch (e) {
      debugPrint('TripExecutionDetailRepository.fetchDepsHistory error: $e');
      return null;
    }
  }

  /// Submits a damage/DEPS incident report with optional image attachments.
  Future<({bool isSuccess, String message})> submitDamageIncident({
    required String cnId,
    required String docNumber,
    required String packageNumber,
    required String damagePurpose,
    required String depsType,
    required String damageType,
    required String damageSeverity,
    required String damageRemark,
    required DateTime incidentDateTime,
    List<File> files = const [],
  }) async {
    try {
      final effectiveCnId = await resolveCnUuid(cnId.trim(), docNumber);

      final dataMap = TripExecutionDetailFilter.buildDamageIncidentDataMap(
        effectiveCnId: effectiveCnId,
        docNumber: docNumber,
        packageNumber: packageNumber,
        damagePurpose: damagePurpose,
        depsType: depsType,
        damageType: damageType,
        damageSeverity: damageSeverity,
        damageRemark: damageRemark,
        incidentDateTime: incidentDateTime,
      );

      dynamic response;
      if (files.isNotEmpty) {
        final List<MultipartFilePath> multipartFiles = [];
        for (final file in files) {
          if (!file.existsSync()) continue;
          final fileName = file.path.split(Platform.pathSeparator).last;
          final mime = _guessMimeType(fileName);
          multipartFiles.add(
            MultipartFilePath(
              field: 'files',
              path: file.path,
              filename: fileName,
              contentType: _toMediaType(mime),
            ),
          );
        }

        response = await _apiService.putMultipartFromPaths(
          Endpoints.hubCnInvDamage(),
          fields: {'data': jsonEncode(dataMap)},
          files: multipartFiles,
        );
      } else {
        try {
          response = await _apiService.putMultipartFromPaths(
            Endpoints.hubCnInvDamage(),
            fields: {'data': jsonEncode(dataMap)},
          );
        } catch (_) {
          response = await _apiService.putJson(
            Endpoints.hubCnInvDamage(),
            dataMap,
          );
        }
      }

      if (response is Map &&
          (response['status'] == 'success' ||
              response['statusCode'] == 200 ||
              response['code'] == 200)) {
        final msg = response['message']?.toString() ?? 'Document Damage Marked successfully.';
        return (isSuccess: true, message: msg);
      } else {
        final msg = (response is Map ? response['message'] : null) ?? 'Failed to submit damage incident.';
        return (isSuccess: false, message: msg.toString());
      }
    } catch (e) {
      debugPrint('TripExecutionDetailRepository.submitDamageIncident error: $e');
      return (isSuccess: false, message: 'Error submitting damage incident: $e');
    }
  }

  /// Submits a transhipment request.
  Future<({bool isSuccess, String message})> submitTranshipment({
    required String tripId,
    required String fromCity,
    required String toCity,
    required num km,
    required String vehicleId,
    required String driverId,
    required String reason,
    required DateTime transhipmentDateTime,
    String? remarks,
    num remainingKm = 0,
    required List<Map<String, dynamic>> shiftedGhus,
  }) async {
    try {
      final payload = TripExecutionDetailFilter.buildTranshipmentPayload(
        tripId: tripId,
        fromCity: fromCity,
        toCity: toCity,
        km: km,
        vehicleId: vehicleId,
        driverId: driverId,
        reason: reason,
        transhipmentDateTime: transhipmentDateTime,
        remarks: remarks,
        remainingKm: remainingKm,
        shiftedGhus: shiftedGhus,
      );

      dynamic response;
      try {
        response = await _apiService.postJson(Endpoints.tripTranshipment(), payload);
      } catch (e) {
        debugPrint('Post to /trip/transhipment failed ($e), trying /transhipment/add-transhipment...');
        response = await _apiService.postJson(Endpoints.addTranshipment(), payload);
      }

      if (response is Map &&
          (response['status'] == 'success' ||
              response['statusCode'] == 200 ||
              response['code'] == 200 ||
              response['data'] != null)) {
        final msg = response['message']?.toString() ?? 'Transhipment submitted successfully.';
        return (isSuccess: true, message: msg);
      } else {
        final msg = (response is Map ? response['message'] : null) ?? 'Failed to submit transhipment.';
        return (isSuccess: false, message: msg.toString());
      }
    } catch (e) {
      debugPrint('TripExecutionDetailRepository.submitTranshipment error: $e');
      return (isSuccess: false, message: 'Error submitting transhipment: $e');
    }
  }

  /// Fetches document types for POD upload.
  Future<List<Map<String, dynamic>>> fetchDocumentTypes() async {
    try {
      final payload = {
        "sortBy": "category",
        "sortOrder": "asc",
        "filters": {
          "documentType": {
            "codeValue": {"equals": "CN"}
          }
        }
      };

      final response = await _apiService.postJson(Endpoints.searchDocumentType(), payload);

      if (response is Map && response['data'] != null) {
        final data = response['data'];
        List itemsList = [];
        if (data is Map && data['data'] is List) {
          itemsList = data['data'];
        } else if (data is List) {
          itemsList = data;
        }
        final List<Map<String, dynamic>> result = [];
        for (final raw in itemsList) {
          if (raw is! Map) continue;
          final id = (raw['id'] ?? '').toString();
          final docTypeId = (raw['documentTypeId'] ?? id).toString();
          final cat = raw['category'];

          if (cat is List && cat.isNotEmpty) {
            for (final c in cat) {
              final name = c.toString().trim();
              if (name.isNotEmpty) {
                result.add({
                  'id': id,
                  'documentTypeId': docTypeId,
                  'code': name,
                  'name': name,
                });
              }
            }
          } else if (cat is String && cat.trim().isNotEmpty) {
            final split = cat.split(RegExp(r'[\r\n,]+'));
            for (final s in split) {
              final name = s.trim();
              if (name.isNotEmpty) {
                result.add({
                  'id': id,
                  'documentTypeId': docTypeId,
                  'code': name,
                  'name': name,
                });
              }
            }
          } else {
            final name = (raw['name'] ?? raw['code'] ?? 'POD').toString().trim();
            result.add({
              'id': id,
              'documentTypeId': docTypeId,
              'code': name,
              'name': name,
            });
          }
        }
        return result;
      }
      return [];
    } catch (e) {
      debugPrint('TripExecutionDetailRepository.fetchDocumentTypes error: $e');
      return [];
    }
  }

  /// Submits POD status and uploads POD documents.
  Future<({bool isSuccess, String message})> submitPodStatus({
    required String cnId,
    required String cnNumber,
    required bool podOk,
    required String remarks,
    required String documentTypeId,
    required String documentTypeCode,
    required String documentNumber,
    required String description,
    required List<File> files,
  }) async {
    try {
      final filesMetaList = <Map<String, dynamic>>[];
      final multipartFiles = <MultipartFilePath>[];

      for (int i = 0; i < files.length; i++) {
        final file = files[i];
        final uniqueId = IdUtils.generateUuid();
        final rawFileName = file.path.split(Platform.pathSeparator).last;
        final prefixedFileName = '${uniqueId}_$rawFileName';
        final metaId = documentTypeId.trim().isNotEmpty ? documentTypeId : IdUtils.generate19CharId();

        filesMetaList.add({
          "id": metaId,
          "documentType": documentTypeCode.isNotEmpty ? documentTypeCode : "POD",
          "documentNumber": documentNumber,
          "description": description,
          "uniqueId": uniqueId,
          "cnNumber": cnNumber,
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
            filename: prefixedFileName,
            contentType: mediaType,
          ),
        );
      }

      final dataMap = {
        "podOk": podOk,
        "podStatus": podOk ? "OK" : "NOT OK",
        "remarks": remarks.isNotEmpty ? remarks : null,
      };

      final fields = <String, String>{
        "filesMeta": jsonEncode(filesMetaList.length == 1 ? filesMetaList.first : filesMetaList),
        "data": jsonEncode(dataMap),
      };

      final uri = Endpoints.gcPodStatus(cnId);
      final response = await _apiService.putMultipartFromPaths(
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
        final msg = response['message']?.toString() ?? 'POD uploaded successfully.';
        return (isSuccess: true, message: msg);
      } else {
        final msg = (response is Map ? response['message'] : null) ?? 'Failed to upload POD.';
        return (isSuccess: false, message: msg.toString());
      }
    } catch (e) {
      debugPrint('TripExecutionDetailRepository.submitPodStatus error: $e');
      return (isSuccess: false, message: 'Error uploading POD: $e');
    }
  }

  /// Submits a skip location request for a route segment.
  Future<({bool isSuccess, String message})> submitSkipLocation({
    required String tripId,
    required String routeSegmentId,
    required String reason,
  }) async {
    try {
      final payload = TripExecutionDetailFilter.buildSkipLocationPayload(
        tripId: tripId,
        routeSegmentId: routeSegmentId,
        reason: reason,
      );

      dynamic response;
      try {
        response = await _apiService.postJson(
          Endpoints.tripRouteSegment(),
          payload,
        );
      } catch (jsonErr) {
        debugPrint('postJson failed, trying postMultipart: $jsonErr');
        response = await _apiService.postMultipart(
          Endpoints.tripRouteSegment(),
          fields: {'data': jsonEncode(payload)},
          headers: {},
        );
      }

      if (response != null &&
          (response['status'] == 'success' ||
              response['statusCode'] == 200 ||
              response['code'] == 200 ||
              response['data'] != null ||
              response['message']?.toString().toLowerCase().contains('success') == true)) {
        final successMsg = response['message']?.toString() ?? 'Location skipped successfully.';
        return (isSuccess: true, message: successMsg);
      } else {
        final errorMsg = (response is Map ? response['message'] : null) ?? 'Failed to skip location.';
        return (isSuccess: false, message: errorMsg.toString());
      }
    } catch (e) {
      debugPrint('TripExecutionDetailRepository.submitSkipLocation error: $e');
      return (isSuccess: false, message: 'Error skipping location: $e');
    }
  }

  /// Submits a reschedule location request for a route segment with new sequence.
  Future<({bool isSuccess, String message})> submitRescheduleLocation({
    required String tripId,
    required String routeSegmentId,
    required String reason,
    required List<String> sequence,
  }) async {
    try {
      final payload = {
        "tripId": tripId,
        "routeSegmentId": routeSegmentId,
        "eventType": "RESCHEDULE",
        "data": {
          "reason": reason.trim(),
          "sequence": sequence,
        },
      };

      dynamic response;
      try {
        response = await _apiService.postJson(
          Endpoints.tripRouteSegment(),
          payload,
        );
      } catch (jsonErr) {
        debugPrint('postJson failed, trying postMultipart: $jsonErr');
        response = await _apiService.postMultipart(
          Endpoints.tripRouteSegment(),
          fields: {'data': jsonEncode(payload)},
          headers: {},
        );
      }

      if (response != null &&
          (response['status'] == 'success' ||
              response['statusCode'] == 200 ||
              response['code'] == 200 ||
              response['data'] != null ||
              response['message']?.toString().toLowerCase().contains('success') == true)) {
        final successMsg = response['message']?.toString() ?? 'Route segment rescheduled successfully.';
        return (isSuccess: true, message: successMsg);
      } else {
        final errorMsg = (response is Map ? response['message'] : null) ?? 'Failed to reschedule route segment.';
        return (isSuccess: false, message: errorMsg.toString());
      }
    } catch (e) {
      debugPrint('TripExecutionDetailRepository.submitRescheduleLocation error: $e');
      return (isSuccess: false, message: 'Error rescheduling route segment: $e');
    }
  }

  /// Adds a trip event and sub-event to a trip.
  Future<({bool isSuccess, String message})> addTripEvent({
    required String tripId,
    required String eventId,
    String? subEventId,
    required DateTime eventDate,
    String remark = '',
  }) async {
    try {
      final payload = <String, dynamic>{
        'tripId': tripId,
        'eventId': eventId,
        if (subEventId != null && subEventId.isNotEmpty) 'subEventId': subEventId,
        'eventDate': eventDate.toUtc().toIso8601String(),
        'remark': remark.trim(),
      };

      final response = await _apiService.postJson(Endpoints.addTripEvent(), payload);

      if (response != null &&
          (response['status'] == 'success' ||
              response['success'] == true ||
              response['data'] != null ||
              response['message']?.toString().toLowerCase().contains('success') == true)) {
        final msg = response['message']?.toString() ?? 'Trip event and sub-event added successfully.';
        return (isSuccess: true, message: msg);
      } else {
        final msg = response?['message']?.toString() ?? 'Failed to add trip event.';
        return (isSuccess: false, message: msg);
      }
    } catch (e) {
      debugPrint('TripExecutionDetailRepository.addTripEvent error: $e');
      return (isSuccess: false, message: 'Failed to add trip event: ${e.toString()}');
    }
  }

  String _guessMimeType(String filename) {
    final n = filename.toLowerCase();
    if (n.endsWith('.jpg') || n.endsWith('.jpeg')) return 'image/jpeg';
    if (n.endsWith('.png')) return 'image/png';
    if (n.endsWith('.pdf')) return 'application/pdf';
    return 'application/octet-stream';
  }

  MediaType _toMediaType(String mime) {
    final cleanMime = mime.split(';').first.trim();
    final parts = cleanMime.split('/');
    if (parts.length == 2) return MediaType(parts[0], parts[1]);
    return MediaType('application', 'octet-stream');
  }
}
