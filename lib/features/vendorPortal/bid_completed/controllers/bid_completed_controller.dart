import 'package:get/get.dart';
import 'package:transportation/core/utils/local_storage/storage_helper.dart';
import 'package:transportation/features/vendorPortal/bid_pending/controllers/bid_pending_controller.dart';
import '../models/bid_detail_model.dart';
import '../repositories/bid_completed_repository.dart';

class BidCompletedController extends GetxController {
  final BidCompletedRepository _repository;

  BidCompletedController({BidCompletedRepository? repository})
      : _repository = repository ??
            (Get.isRegistered<BidCompletedRepository>()
                ? Get.find<BidCompletedRepository>()
                : Get.put(BidCompletedRepository()));

  final RxList<BidListItem> bids = <BidListItem>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxInt totalRecords = 0.obs;

  final RxString query = ''.obs;

  final RxInt page = 1.obs;
  final RxInt limit = 25.obs;

  // Sorting & Filtering
  final RxString sortBy = 'tripNumber'.obs;
  final RxString sortOrder = 'desc'.obs;
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;

  String _vendorId = '';

  @override
  void onInit() {
    super.onInit();
    _init();
  }

  Future<void> _init() async {
    final userData = await StorageHelper.getUserData();
    final id = userData?.vendorId?.toString().trim();
    _vendorId = (id == null || id.isEmpty) ? '' : id;
    await fetchBids(resetPage: true);
  }

  void applySorting(String field, String order) {
    sortBy.value = field;
    sortOrder.value = order;
    fetchBids(resetPage: true);
  }

  void resetSorting() {
    sortBy.value = 'tripNumber';
    sortOrder.value = 'desc';
    fetchBids(resetPage: true);
  }

  void applyDynamicFilters(Map<String, dynamic> filters) {
    activeFilters.assignAll(filters);
    fetchBids(resetPage: true);
  }

  void resetFilters() {
    activeFilters.clear();
    fetchBids(resetPage: true);
  }

  Future<String?> submitHandlerResponse({
    required String bidId,
    required bool interested,
    required String remark,
    required List<Map<String, dynamic>> response,
  }) async {
    if (bidId.isEmpty) return 'Invalid bid ID';
    try {
      final result = await _repository.submitHandlerResponse(
        bidId: bidId,
        interested: interested,
        remark: remark,
        response: response,
      );
      if (result?['status'] == 'success') return null;
      return result?['message']?.toString() ?? 'Failed to update';
    } catch (e) {
      return e.toString().replaceAll('Exception:', '').trim();
    }
  }

  Future<String?> submitEquipmentResponse({
    required String bidId,
    required bool interested,
    required String remark,
    required List<Map<String, dynamic>> response,
  }) async {
    if (bidId.isEmpty) return 'Invalid bid ID';
    try {
      final result = await _repository.submitEquipmentResponse(
        bidId: bidId,
        interested: interested,
        remark: remark,
        response: response,
      );
      if (result?['status'] == 'success') return null;
      return result?['message']?.toString() ?? 'Failed to update';
    } catch (e) {
      return e.toString().replaceAll('Exception:', '').trim();
    }
  }

  Future<String?> submitVehicleDetails({
    required String bidId,
    required bool interested,
    required String vehicleNumber,
    required String driverName,
    required String driverCode,
    required String driverContact,
    String remark = '',
    num? price,
  }) async {
    if (bidId.isEmpty) return 'Invalid bid ID';
    try {
      final response = await _repository.submitVehicleDetails(
        bidId: bidId,
        interested: interested,
        vehicleNumber: vehicleNumber,
        driverName: driverName,
        driverCode: driverCode,
        driverContact: driverContact,
        remark: remark,
        price: price,
      );
      if (response?['status'] == 'success') return null;
      return response?['message']?.toString() ?? 'Failed to update';
    } catch (e) {
      return e.toString().replaceAll('Exception:', '').trim();
    }
  }

  Future<BidDetailModel?> fetchBidDetails(String bidId) async {
    if (bidId.isEmpty) return null;
    try {
      return await _repository.fetchBidDetails(bidId, vendorId: _vendorId);
    } catch (_) {
      return null;
    }
  }

  Future<void> fetchBids({bool resetPage = false}) async {
    if (isLoading.value) return;
    if (resetPage) page.value = 1;

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await _repository.fetchCompletedBids(
        page: page.value,
        limit: limit.value,
        sortBy: sortBy.value,
        sortOrder: sortOrder.value,
        vendorId: _vendorId,
        activeFilters: activeFilters,
      );

      if (response != null && response['status'] == 'success') {
        final dataObj = response['data'];
        if (dataObj is Map) {
          totalRecords.value =
              int.tryParse(dataObj['totalRecords']?.toString() ?? '') ?? 0;
          final listRaw = dataObj['data'];
          if (listRaw is List) {
            bids.assignAll(
              listRaw
                  .whereType<Map>()
                  .map(
                    (e) => BidListItem.fromJson(Map<String, dynamic>.from(e)),
                  )
                  .where((e) => e.id.trim().isNotEmpty)
                  .toList(),
            );
            return;
          }
        }
        bids.clear();
        return;
      }

      final msg = response?['message']?.toString() ?? 'Failed to load bids';
      errorMessage.value = msg;
      bids.clear();
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception:', '').trim();
      bids.clear();
    } finally {
      isLoading.value = false;
    }
  }
}
