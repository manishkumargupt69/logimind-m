import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../../../core/services/api/api_service.dart';
import '../../../../core/services/api/endpoints.dart';

class DeConsolidationRepository {
  final ApiService _apiService;

  DeConsolidationRepository({ApiService? apiService})
      : _apiService = apiService ?? (Get.isRegistered<ApiService>() ? Get.find<ApiService>() : ApiService());

  Future<Map<String, dynamic>?> searchLocation(Map<String, dynamic> payload) async {
    return await _apiService.postJson(Endpoints.searchLocation(), payload);
  }

  Future<Map<String, dynamic>?> searchFc(Map<String, dynamic> payload) async {
    return await _apiService.postJson(Endpoints.searchFc(), payload);
  }

  Future<Map<String, dynamic>?> fetchFcDetails(String fcId) async {
    return await _apiService.postJson(Endpoints.detailsFc(fcId), {});
  }

  Future<Map<String, dynamic>?> scanItems(Map<String, dynamic> payload) async {
    return await _apiService.postJson(Endpoints.hubCnInvScan(), payload);
  }

  Future<Map<String, dynamic>?> submitDeConsolidation(Map<String, dynamic> payload) async {
    return await _apiService.postJson(Endpoints.hubFreightDeconsolidate(), payload);
  }

  /// Hits POST https://dev.jivonex.com/api/deps/by-cn/{cnId} with {"ghuSerialNo": packageNumber}
  Future<Map<String, dynamic>?> fetchDepsByCn(String cnId, {required String packageNumber}) async {
    try {
      final res = await _apiService.postJson(
        Endpoints.depsByCn(cnId),
        {"ghuSerialNo": packageNumber},
      );
      if (res is Map<String, dynamic>) {
        return res;
      }
      return null;
    } catch (e) {
      debugPrint("DeConsolidationRepository.fetchDepsByCn error: $e");
      return null;
    }
  }

  /// Hits https://dev.jivonex.com/api/hubCNInv/damage
  Future<Map<String, dynamic>?> submitDamageIncident({
    required String cnId,
    required String docNumber,
    required String packageNumber,
    required String damageRemark,
    required String damageType,
    required String damageSeverity,
    required DateTime incidentDateTime,
    required String depsType,
    List<File> files = const [],
  }) async {
    final dataMap = {
      "cnId": cnId,
      "damagePurpose": "deconsolidation",
      "docNumber": docNumber,
      "packageNumber": packageNumber,
      "damageRemark": damageRemark,
      "damageType": damageType,
      "damageSeverity": damageSeverity,
      "incidentDateTime": incidentDateTime.toUtc().toIso8601String(),
      "depsType": depsType,
    };

    if (files.isNotEmpty) {
      final List<MultipartFilePath> multipartFiles = [];
      for (final file in files) {
        if (!file.existsSync()) continue;
        final fileName = file.path.split(Platform.pathSeparator).last;
        multipartFiles.add(
          MultipartFilePath(
            field: 'files',
            path: file.path,
            filename: fileName,
          ),
        );
      }

      // Try PUT multipart first (common for Jivonex damage endpoints), fallback to POST multipart
      try {
        final res = await _apiService.putMultipartFromPaths(
          Endpoints.hubCnInvDamage(),
          fields: {'data': jsonEncode(dataMap)},
          files: multipartFiles,
        );
        if (res is Map &&
            (res['status'] == 'success' ||
                res['statusCode'] == 200 ||
                res['code'] == 200)) {
          return Map<String, dynamic>.from(res);
        }
      } catch (e) {
        debugPrint("DeConsolidationRepository.submitDamageIncident putMultipart error: $e");
      }

      try {
        final res = await _apiService.postMultipartFromPaths(
          Endpoints.hubCnInvDamage(),
          fields: {'data': jsonEncode(dataMap)},
          files: multipartFiles,
        );
        if (res is Map) {
          return Map<String, dynamic>.from(res);
        }
      } catch (e) {
        debugPrint("DeConsolidationRepository.submitDamageIncident postMultipart error: $e");
      }
      return null;
    } else {
      // No files attached
      try {
        final res = await _apiService.putMultipartFromPaths(
          Endpoints.hubCnInvDamage(),
          fields: {'data': jsonEncode(dataMap)},
        );
        if (res is Map &&
            (res['status'] == 'success' ||
                res['statusCode'] == 200 ||
                res['code'] == 200)) {
          return Map<String, dynamic>.from(res);
        }
      } catch (_) {}

      try {
        final res = await _apiService.postMultipartFromPaths(
          Endpoints.hubCnInvDamage(),
          fields: {'data': jsonEncode(dataMap)},
        );
        if (res is Map &&
            (res['status'] == 'success' ||
                res['statusCode'] == 200 ||
                res['code'] == 200)) {
          return Map<String, dynamic>.from(res);
        }
      } catch (_) {}

      try {
        final res = await _apiService.postJson(Endpoints.hubCnInvDamage(), dataMap);
        if (res is Map) {
          return Map<String, dynamic>.from(res);
        }
      } catch (e) {
        debugPrint("DeConsolidationRepository.submitDamageIncident postJson error: $e");
      }
      return null;
    }
  }
}
