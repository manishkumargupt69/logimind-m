import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/features/inventory/stockTransfer/core/models/stn_shared_models.dart';
import 'package:transportation/features/inventory/stockTransfer/receivedStn/repositories/received_stn_repository.dart';

class ReceivedStnController extends GetxController with PaginationMixin<StnItem> {
  final ReceivedStnRepository _repository;

  ReceivedStnController({ReceivedStnRepository? repository})
      : _repository = repository ??
            (Get.isRegistered<ReceivedStnRepository>()
                ? Get.find<ReceivedStnRepository>()
                : Get.put(ReceivedStnRepository()));

  final RxString query = ''.obs;
  final RxBool isLoadingDetails = false.obs;
  final Rxn<StnItem> selectedItemDetails = Rxn<StnItem>();

  @override
  void onInit() {
    super.onInit();
    limit.value = 25;
    refreshList();
  }

  @override
  Future<PaginationResult<StnItem>> fetchPage({
    required int page,
    required int limit,
  }) async {
    final queryFilters = <String, dynamic>{};
    if (query.value.trim().isNotEmpty) {
      queryFilters['stnNo'] = {'contains': query.value.trim()};
    }

    final res = await _repository.fetchReceivedStns(
      page: page,
      limit: limit,
      queryFilters: queryFilters.isNotEmpty ? queryFilters : null,
    );

    return PaginationResult(
      items: res.items,
      totalPages: res.totalPages,
      totalRecords: res.totalRecords,
    );
  }

  Future<void> fetchDetails(String id) async {
    isLoadingDetails.value = true;
    selectedItemDetails.value = null;
    try {
      final item = await _repository.fetchStnDetails(id);
      if (item != null) {
        selectedItemDetails.value = item;
      }
    } catch (e) {
      debugPrint('Error fetching STN details: $e');
    } finally {
      isLoadingDetails.value = false;
    }
  }
}
