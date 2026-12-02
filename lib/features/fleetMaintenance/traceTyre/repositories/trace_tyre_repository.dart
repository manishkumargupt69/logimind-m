import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../models/trace_tyre_model.dart';

class TraceTyreRepository {
  final ApiService _apiService;

  TraceTyreRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  /// Fetches trace details for a given tyre ID.
  Future<TraceTyreDetailModel> fetchTraceTyreDetails(String tyreId) async {
    try {
      final payload = {
        "include": {
          "tyreType": {"select": {"codeValue": true}},
          "stockStatus": {"select": {"nameCode": true}},
          "inventoryStatus": {"select": {"nameCode": true}},
          "vendor": {"select": {"nameCode": true}},
          "currentLocation": {"select": {"nameCode": true}},
          "currentStore": {"select": {"storeName": true}},
          "wheelPosition": {"select": {"codeValue": true}},
          "scrap": {
            "include": {
              "location": {"select": {"nameCode": true}},
              "store": {"select": {"storeName": true}},
              "vendor": {"select": {"nameCode": true}}
            }
          },
          "remoulds": {
            "include": {
              "location": {"select": {"nameCode": true}},
              "store": {"select": {"storeName": true}},
              "vendor": {"select": {"nameCode": true}}
            }
          },
          "claims": {
            "include": {
              "location": {"select": {"nameCode": true}},
              "store": {"select": {"storeName": true}},
              "vendor": {"select": {"nameCode": true}}
            }
          },
          "stockTransfers": {
            "include": {
              "fromLocation": {"select": {"nameCode": true}},
              "toLocation": {"select": {"nameCode": true}},
              "fromStore": {"select": {"storeName": true}},
              "toStore": {"select": {"storeName": true}}
            }
          },
          "histories": {
            "include": {
              "movementType": {"select": {"codeValue": true}},
              "vehicle": {"select": {"vehicleNumber": true}},
              "issueLocation": {"select": {"nameCode": true}},
              "receiptLocation": {"select": {"nameCode": true}},
              "tyrePosition": {"select": {"codeValue": true}},
              "stockStatus": {"select": {"nameCode": true}},
              "inventoryStatus": {"select": {"nameCode": true}}
            }
          },
          "statusHistories": {
            "include": {
              "fromStatus": {"select": {"nameCode": true}},
              "toStatus": {"select": {"nameCode": true}}
            }
          }
        }
      };

      final response = await _apiService.postJson(
        Endpoints.detailsTyreMaster(tyreId),
        payload,
      );

      if (response != null && response['status'] == 'success') {
        return TraceTyreDetailModel.fromJson(
          response['data']['data'] ?? response['data'],
        );
      }

      throw Exception(
        response?['message'] ?? 'Failed to fetch trace tyre details',
      );
    } catch (e) {
      debugPrint('TraceTyreRepository.fetchTraceTyreDetails error: $e');
      rethrow;
    }
  }
}
