import 'package:flutter/foundation.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';

abstract class StnRepositoryUtils {
  /// Fetches real-time available stock quantity for an item from On-Hand Inventory.
  static Future<int> fetchAvailableQty({
    required ApiService apiService,
    required String stockStatusId,
    required String inventoryStatusId,
    required String locationId,
    required String storeId,
    required String itemId,
  }) async {
    try {
      if (stockStatusId.isEmpty ||
          inventoryStatusId.isEmpty ||
          locationId.isEmpty ||
          storeId.isEmpty ||
          itemId.isEmpty) {
        return 0;
      }

      final payload = <String, dynamic>{
        "page": 1,
        "limit": 10,
        'filters': {
          'stockStatusId': stockStatusId,
          'inventoryStatusId': inventoryStatusId,
          'locationId': locationId,
          'storeId': storeId,
          'itemId': itemId,
        },
      };

      debugPrint('[StnRepositoryUtils.fetchAvailableQty] Payload: $payload');

      final response = await apiService.postJson(
        Endpoints.searchOnHandInventory(),
        payload,
      );

      debugPrint('[StnRepositoryUtils.fetchAvailableQty] Response: $response');

      if (response is Map && response['status'] == 'success') {
        final list = response['data']?['data'];
        if (list is List && list.isNotEmpty) {
          final first = list.first;
          if (first is Map) {
            final qty = first['stockQty'];
            return (qty is num) ? qty.toInt() : (int.tryParse(qty?.toString() ?? '0') ?? 0);
          }
        }
      }

      return 0;
    } catch (e) {
      debugPrint('[StnRepositoryUtils.fetchAvailableQty] error: $e');
      return 0;
    }
  }
}
