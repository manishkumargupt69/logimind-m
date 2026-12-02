import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../models/vehicle_details_model.dart';

class TyreManagementRepository {
  final ApiService _apiService;

  TyreManagementRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  Future<Map<String, dynamic>?> fetchDefaultInventoryStatus() async {
    try {
      final response = await _apiService.postJson(
        Endpoints.inventoryStatus(),
        {
          "sortOrder": "asc",
          "sortBy": "nameCode",
          "select": {"id": true, "nameCode": true, "status": true, "code": true},
          "page": 1,
          "limit": 10
        },
      );
      if (response != null && response['status'] == 'success') {
        final data = response['data']?['data'] as List?;
        if (data != null && data.isNotEmpty) {
          final matched = data.firstWhereOrNull((item) {
            final name = item['nameCode']?.toString().toLowerCase() ?? '';
            final status = item['status']?.toString().toLowerCase() ?? '';
            final code = item['code']?.toString().toLowerCase() ?? '';
            return name.contains('used') || name.contains('usd') ||
                   status.contains('used') || status.contains('usd') ||
                   code.contains('used') || code.contains('usd');
          });
          return Map<String, dynamic>.from(matched ?? data.first);
        }
      }
    } catch (e) {
      debugPrint("TyreManagementRepository.fetchDefaultInventoryStatus error: $e");
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> fetchWheelPositionMaster() async {
    try {
      final response = await _apiService.postJson(
        Endpoints.searchGeneralCode(),
        {
          "filters": {"codeType": "TyreWheelPosition"},
          "select": {"codeValue": true, "id": true},
          "page": 1,
          "limit": 100
        },
      );
      if (response != null && response['status'] == 'success') {
        final data = response['data']?['data'] as List?;
        if (data != null) {
          return data.map((item) => Map<String, dynamic>.from(item)).toList();
        }
      }
    } catch (e) {
      debugPrint("TyreManagementRepository.fetchWheelPositionMaster error: $e");
    }
    return [];
  }

  Future<VehicleDetailsResponse?> fetchVehicleDetails(String vehicleId) async {
    try {
      final payload = {
        "include": {
          "controllingLocation": {
            "select": {"id": true, "nameCode": true}
          },
          "model": {
            "select": {
              "id": true,
              "modelName": true,
              "totalTyres": true,
              "noOfTyresWithoutStephne": true,
              "noOfStephne": true
            }
          },
          "currentTyres": {
            "include": {
              "wheelPosition": {
                "select": {"id": true, "codeValue": true}
              },
              "status": {
                "select": {"id": true, "codeValue": true}
              },
              "stockStatus": {
                "select": {"id": true, "nameCode": true, "status": true}
              },
              "oemVehicle": {
                "select": {"id": true, "vehicleNumber": true}
              },
              "currentVehicle": {
                "select": {"id": true, "vehicleNumber": true}
              }
            }
          }
        }
      };

      final response = await _apiService.postJson(
        Endpoints.vehicleDetails(vehicleId),
        payload,
      );

      if (response != null) {
        return VehicleDetailsResponse.fromJson(response);
      }
    } catch (e) {
      debugPrint("TyreManagementRepository.fetchVehicleDetails error: $e");
      rethrow;
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> fetchTyreModelConfigure({
    required String modelId,
    required int tyresWithoutStephne,
  }) async {
    try {
      final payload = {
        "filters": {
          "productModelDetails": {
            "some": {
              "productModelId": modelId
            }
          },
          if (tyresWithoutStephne > 0)
            "noOfTyresWithoutStephne": tyresWithoutStephne
        },
        "include": {
          "positionDetails": {
            "include": {
              "wheelPosition": {
                "select": {
                  "id": true,
                  "codeValue": true,
                  "codeDescription": true
                }
              }
            }
          },
          "productModelDetails": {
            "include": {
              "productModel": {
                "select": {
                  "id": true,
                  "modelName": true
                }
              }
            }
          }
        }
      };

      var response = await _apiService.postJson(
        Endpoints.searchTyreModelConfigure(),
        payload,
      );

      List? dataList = response?['data']?['data'] as List?;

      // Fallback: If composite filter returns empty results, query solely by productModelId
      if ((dataList == null || dataList.isEmpty) && tyresWithoutStephne > 0) {
        final fallbackPayload = {
          "filters": {
            "productModelDetails": {
              "some": {
                "productModelId": modelId
              }
            }
          },
          "include": {
            "positionDetails": {
              "include": {
                "wheelPosition": {
                  "select": {
                    "id": true,
                    "codeValue": true,
                    "codeDescription": true
                  }
                }
              }
            },
            "productModelDetails": {
              "include": {
                "productModel": {
                  "select": {
                    "id": true,
                    "modelName": true
                  }
                }
              }
            }
          }
        };

        response = await _apiService.postJson(
          Endpoints.searchTyreModelConfigure(),
          fallbackPayload,
        );
        dataList = response?['data']?['data'] as List?;
      }

      if (dataList != null && dataList.isNotEmpty) {
        final firstConfig = dataList.first as Map<String, dynamic>;
        final positionDetails = firstConfig['positionDetails'] as List?;
        if (positionDetails != null) {
          return positionDetails.map((pd) => Map<String, dynamic>.from(pd)).toList();
        }
      }
    } catch (e) {
      debugPrint("TyreManagementRepository.fetchTyreModelConfigure error: $e");
    }
    return [];
  }

  Future<Map<String, dynamic>?> issueMultipleTyres(Map<String, dynamic> payload) async {
    try {
      return await _apiService.postJson(
        Endpoints.issueToVehicle(),
        payload,
      );
    } catch (e) {
      debugPrint("TyreManagementRepository.issueMultipleTyres error: $e");
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> receiptMultipleTyres(Map<String, dynamic> payload) async {
    try {
      return await _apiService.postJson(
        Endpoints.receiptFromVehicle(),
        payload,
      );
    } catch (e) {
      debugPrint("TyreManagementRepository.receiptMultipleTyres error: $e");
      rethrow;
    }
  }
}
