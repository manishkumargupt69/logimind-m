import 'dart:convert';
import 'package:get/get.dart';
import 'package:http_parser/http_parser.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../models/task_model.dart';

class TaskRepository {
  final ApiService _api;

  TaskRepository({ApiService? apiService})
      : _api = apiService ?? Get.find<ApiService>();

  /// Search/fetch page of mechanic tasks
  Future<PaginationResult<MechanicTask>> fetchTasks({
    required int page,
    required int limit,
    required String searchQuery,
  }) async {
    final payload = {
      "page": page,
      "limit": limit,
      "search": searchQuery.trim(),
      "filters": {},
      "include": {
        "status": {
          "select": {"codeValue": true}
        },
        "workSubGroup": {
          "select": {
            "itemWorkSubGroupName": true,
            "itemWorkSubGroup": {
              "select": {"id": true, "codeValue": true}
            }
          }
        },
        "workItem": {
          "select": {"id": true, "nameCode": true, "itemName": true, "itemCode": true}
        },
        "jobSheet": {
          "select": {
            "id": true,
            "jobSheetNumber": true,
            "vehicleNumber": true,
            "vehicleInDate": true,
            "locationName": true
          }
        },
        "documents": true
      }
    };

    final res = await _api.postJson(Endpoints.searchMechanicJobSheets(), payload);

    if (res != null && res['status'] == 'success') {
      final dataObj = res['data'];
      if (dataObj is Map) {
        final int totalRec = int.tryParse((dataObj['total'] ?? dataObj['totalRecords'] ?? '0').toString()) ?? 0;
        final list = dataObj['data'] as List?;
        final fetchedItems =
            list?.whereType<Map>().map((taskJson) => MechanicTask.fromJson(Map<String, dynamic>.from(taskJson))).toList() ?? [];

        return PaginationResult<MechanicTask>(
          items: fetchedItems,
          totalPages: totalRec > 0 ? (totalRec / limit).ceil() : 1,
          totalRecords: totalRec,
        );
      }
    }

    throw Exception(res?['message'] ?? 'Failed to load tasks');
  }

  /// Perform task action (start, end, hold, resume) with optional document
  Future<dynamic> executeTaskAction({
    required Uri endpoint,
    required Map<String, String> fields,
    Map<String, dynamic>? selectedFile,
  }) async {
    if (selectedFile != null) {
      final extension = selectedFile['name'].toString().split('.').last.toLowerCase();
      String mimeType = 'image/jpeg';
      if (extension == 'pdf') {
        mimeType = 'application/pdf';
      } else if (extension == 'png') {
        mimeType = 'image/png';
      }

      final fileId = DateTime.now().millisecondsSinceEpoch.toString();
      final filesMeta = {
        "id": fileId,
        "name": selectedFile['name'],
        "size": selectedFile['size'],
        "type": mimeType,
        "lastModified": DateTime.now().millisecondsSinceEpoch,
        "uniqueId": fileId,
        "documentType": "Mechanic Assignment"
      };

      return await _api.putMultipartFromPaths(
        endpoint,
        fields: {
          ...fields,
          'filesMeta': jsonEncode(filesMeta),
        },
        files: [
          MultipartFilePath(
            field: 'files',
            path: selectedFile['path'],
            filename: '${fileId}_${selectedFile['name']}',
            contentType: MediaType.parse(mimeType),
          )
        ],
      );
    } else {
      return await _api.putJson(endpoint, fields);
    }
  }

  /// Fetch job sheet details for audio recordings
  Future<TaskAudioDetails> fetchJobSheetAudioDetails({
    required String jobSheetId,
    required String workItemId,
    String? jobSheetNumber,
  }) async {
    final payload = {
      "page": 1,
      "limit": 20,
      "sortBy": "createdAt",
      "sortOrder": "desc",
      "search": "",
      "select": {
        "preventiveMaintenances": {
          "where": {"workItemId": workItemId},
          "select": {
            "attachments": {
              "select": {"id": true, "attachmentUrl": true, "signedUrl": true}
            }
          },
          "orderBy": {"lineNo": "asc"}
        },
        "driverComplaints": {
          "where": {"workItemId": workItemId, "moveToWorkList": true},
          "select": {
            "attachments": {
              "select": {"id": true, "attachmentUrl": true, "signedUrl": true}
            }
          }
        }
      },
      "filters": {
        if (jobSheetNumber != null && jobSheetNumber.isNotEmpty)
          "jobSheetNumber": jobSheetNumber
      }
    };

    final res = await _api.postJson(Endpoints.detailsJobSheet(jobSheetId), payload);

    String instructionAudioPath = '';
    String driverComplaintAudioPath = '';

    if (res != null && res['status'] == 'success') {
      final data = res['data']?['data'] ?? res['data'];
      if (data != null) {
        instructionAudioPath = _extractFirstAudioUrl(data['preventiveMaintenances'] as List?);
        driverComplaintAudioPath = _extractFirstAudioUrl(data['driverComplaints'] as List?);
      }
    }

    return TaskAudioDetails(
      instructionAudioPath: instructionAudioPath,
      driverComplaintAudioPath: driverComplaintAudioPath,
    );
  }

  String _extractFirstAudioUrl(List? list) {
    if (list == null) return '';
    for (var item in list) {
      final attachments = item['attachments'] as List? ?? [];
      for (var att in attachments) {
        final signedUrl = att['signedUrl']?.toString() ?? '';
        final attachmentUrl = att['attachmentUrl']?.toString() ?? '';
        if (signedUrl.isNotEmpty && _isAudioFile(attachmentUrl)) {
          return signedUrl;
        }
      }
    }
    return '';
  }

  bool _isAudioFile(String url) {
    if (url.isEmpty) return false;
    final cleanUrl = url.split('?').first.toLowerCase();
    return cleanUrl.endsWith('.wav') ||
        cleanUrl.endsWith('.mp3') ||
        cleanUrl.endsWith('.m4a') ||
        cleanUrl.endsWith('.webm') ||
        cleanUrl.contains('audio');
  }
}
