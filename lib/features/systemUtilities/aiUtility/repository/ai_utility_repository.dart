import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http_parser/http_parser.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/features/systemUtilities/aiUtility/models/ai_utility_model.dart';

class AiUtilityRepository {
  final ApiService _apiService;

  AiUtilityRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  /// Check Duplicate Image API
  Future<DuplicateCheckResult> checkDuplicateImage({
    required File file,
    required String folderName,
    String bucketName = 'backup_ap',
  }) async {
    try {
      final response = await _postMultipart(
        endpoint: Endpoints.checkDuplicateImage(),
        file: file,
        fileFieldName: 'image',
        fields: {
          'folderName': folderName,
          'bucketName': bucketName,
        },
      );

      if (response is Map) {
        final isSuccess = response['status'] == 'success';
        final data = response['data'];
        final isDuplicate = (data is Map) ? (data['isDuplicate'] == true) : false;
        final msg = (response['message'] ?? 'Check duplicate image completed').toString();

        return DuplicateCheckResult(
          isSuccess: isSuccess,
          isDuplicate: isDuplicate,
          message: msg,
        );
      }

      return const DuplicateCheckResult(
        isSuccess: false,
        isDuplicate: false,
        message: 'Failed to check duplicate image',
      );
    } catch (e) {
      debugPrint('[AiUtilityRepository] checkDuplicateImage error: $e');
      return DuplicateCheckResult(
        isSuccess: false,
        isDuplicate: false,
        message: e.toString().replaceAll('Exception:', '').trim(),
      );
    }
  }

  /// Classify Document API
  Future<ClassifyDocumentResult> classifyDocument({
    required File file,
    required String categoryName,
    required String subTypeName,
  }) async {
    try {
      final response = await _postMultipart(
        endpoint: Endpoints.classifyDocument(),
        file: file,
        fileFieldName: 'file',
        fields: {
          'document_type': categoryName,
          'document_sub_type': subTypeName,
        },
      );

      if (response is Map) {
        final isSuccess = response['status'] == 'success';
        final data = response['data'];
        final detected = (data is Map) ? (data['detected'] == true) : false;
        final apiMsg = (response['message'] ?? '').toString();

        return ClassifyDocumentResult(
          isSuccess: isSuccess,
          detected: detected,
          message: apiMsg,
        );
      }

      return const ClassifyDocumentResult(
        isSuccess: false,
        detected: false,
        message: 'Failed to classify document',
      );
    } catch (e) {
      debugPrint('[AiUtilityRepository] classifyDocument error: $e');
      return ClassifyDocumentResult(
        isSuccess: false,
        detected: false,
        message: e.toString().replaceAll('Exception:', '').trim(),
      );
    }
  }

  /// Extract Document Detail API
  Future<ExtractedDocumentDetail?> extractDocumentDetail({
    required File file,
    required String categoryName,
    required String subTypeName,
  }) async {
    try {
      final response = await _postMultipart(
        endpoint: Endpoints.classifyDocumentExtract(),
        file: file,
        fileFieldName: 'file',
        fields: {
          'document_type': categoryName,
          'document_sub_type': subTypeName,
        },
      );

      if (response is Map && response['status'] == 'success') {
        final dataObj = response['data'];
        if (dataObj is Map) {
          return ExtractedDocumentDetail.fromJson(Map<String, dynamic>.from(dataObj));
        }
      }
      return null;
    } catch (e) {
      debugPrint('[AiUtilityRepository] extractDocumentDetail error: $e');
      rethrow;
    }
  }

  /// Single-file AI Processing methods
  Future<SimpleAiResult> extractContainerNumber({required File file}) =>
      _processSimpleApi(file: file, endpoint: Endpoints.extractContainerNumber(), fileFieldName: 'image');

  Future<SimpleAiResult> extractContractClauses({required File file}) =>
      _processSimpleApi(file: file, endpoint: Endpoints.extractContractClauses(), fileFieldName: 'file');

  Future<SimpleAiResult> detectPersonWithLogo({required File file}) =>
      _processSimpleApi(file: file, endpoint: Endpoints.detectPersonWithLogoAndUniform(), fileFieldName: 'file');

  Future<SimpleAiResult> extractTyreNumber({required File file}) =>
      _processSimpleApi(file: file, endpoint: Endpoints.extractTyreNumber(), fileFieldName: 'image');

  Future<SimpleAiResult> recognizeLicensePlate({required File file}) =>
      _processSimpleApi(file: file, endpoint: Endpoints.recognizeLicensePlate(), fileFieldName: 'image');

  Future<SimpleAiResult> validateNumberPlateWithHumanDetect({required File file}) =>
      _processSimpleApi(file: file, endpoint: Endpoints.validateNumberPlateWithHumanDetect(), fileFieldName: 'image');

  Future<SimpleAiResult> _processSimpleApi({
    required File file,
    required Uri endpoint,
    required String fileFieldName,
  }) async {
    try {
      final response = await _postMultipart(
        endpoint: endpoint,
        file: file,
        fileFieldName: fileFieldName,
      );

      if (response is Map) {
        final isSuccess = response['status'] == 'success';
        final msg = (response['message'] ?? 'Request completed successfully').toString();
        final rawData = response['data'] is Map ? Map<String, dynamic>.from(response['data']) : null;

        return SimpleAiResult(
          isSuccess: isSuccess,
          message: msg,
          rawData: rawData,
        );
      }

      return const SimpleAiResult(
        isSuccess: false,
        message: 'Failed to process request',
      );
    } catch (e) {
      debugPrint('[AiUtilityRepository] _processSimpleApi error: $e');
      return SimpleAiResult(
        isSuccess: false,
        message: e.toString().replaceAll('Exception:', '').trim(),
      );
    }
  }

  /// Private helper for multipart upload
  Future<dynamic> _postMultipart({
    required Uri endpoint,
    required File file,
    required String fileFieldName,
    Map<String, String> fields = const {},
  }) async {
    final extension = file.path.split('.').last.toLowerCase();
    MediaType contentType;
    if (extension == 'pdf') {
      contentType = MediaType('application', 'pdf');
    } else if (extension == 'gif') {
      contentType = MediaType('image', 'gif');
    } else if (extension == 'png') {
      contentType = MediaType('image', 'png');
    } else {
      contentType = MediaType('image', 'jpeg');
    }

    final filename = file.path.split(RegExp(r'[/\\]')).last;

    return await _apiService.postMultipartFromPaths(
      endpoint,
      fields: fields,
      headers: const {},
      files: [
        MultipartFilePath(
          field: fileFieldName,
          path: file.path,
          filename: filename,
          contentType: contentType,
        ),
      ],
    );
  }
}
