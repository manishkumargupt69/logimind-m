import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/features/inventory/stockTransfer/core/models/stn_shared_models.dart';
import 'package:transportation/features/inventory/stockTransfer/receiveStn/repositories/receive_stn_repository.dart';

class ReceiveStnController extends GetxController with PaginationMixin<StnItem> {
  final ReceiveStnRepository _repository;

  ReceiveStnController({ReceiveStnRepository? repository})
      : _repository = repository ??
            (Get.isRegistered<ReceiveStnRepository>()
                ? Get.find<ReceiveStnRepository>()
                : Get.put(ReceiveStnRepository()));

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
    final res = await _repository.fetchReceiveStns(
      page: page,
      limit: limit,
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
      final item = await _repository.fetchReceiveDetails(id);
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
