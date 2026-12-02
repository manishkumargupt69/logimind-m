import 'package:get/get.dart';
import '../models/cn_tracking_model.dart';
import '../repositories/cn_tracking_repository.dart';

class CnTrackingController extends GetxController {
  final CnTrackingRepository repository;

  CnTrackingController({CnTrackingRepository? repository})
      : repository = repository ??
            (Get.isRegistered<CnTrackingRepository>()
                ? Get.find<CnTrackingRepository>()
                : CnTrackingRepository());

  // Search endpoints & payloads delegation
  dynamic get customerSearchEndpoint => repository.customerSearchEndpoint;
  Map<String, dynamic> get customerSearchPayload => repository.customerSearchPayload;

  dynamic get bookingSearchEndpoint => repository.bookingSearchEndpoint;
  Map<String, dynamic> get bookingSearchPayload => repository.bookingSearchPayload;
  Map<String, dynamic> getBookingSearchPayloadForCustomer(String customerId) =>
      repository.getBookingSearchPayloadForCustomer(customerId);

  dynamic get gcSearchEndpoint => repository.gcSearchEndpoint;
  Map<String, dynamic> get gcSearchPayload => repository.gcSearchPayload;
  Map<String, dynamic> getGcSearchPayloadForBooking(String bookingId) =>
      repository.getGcSearchPayloadForBooking(bookingId);

  // Search by mode: 'Customer', 'Booking', 'CN'
  final RxString searchType = 'Customer'.obs;

  // Selected values & option data maps
  final RxString selectedCustomerId = ''.obs;
  final RxMap<String, dynamic> selectedCustomerData = <String, dynamic>{}.obs;

  final RxString selectedBookingId = ''.obs;
  final RxMap<String, dynamic> selectedBookingData = <String, dynamic>{}.obs;

  final RxString selectedGcId = ''.obs;
  final RxMap<String, dynamic> selectedGcData = <String, dynamic>{}.obs;

  // Details state
  final Rxn<CnTrackingDataModel> cnTrackingDetails = Rxn<CnTrackingDataModel>();
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  bool _argumentsHandled = false;

  @override
  void onInit() {
    super.onInit();
    if (!_argumentsHandled && Get.arguments != null) {
      _argumentsHandled = true;
      handleArguments(Get.arguments);
    }
  }

  @override
  void onClose() {
    resetSelections();
    _argumentsHandled = false;
    super.onClose();
  }

  void handleArguments(dynamic args) {
    if (args == null) return;
    if (args is Map) {
      final gcId = (args['gcId'] ?? args['id'])?.toString();
      final gcNumber = (args['gcNumber'] ?? args['cnNumber'])?.toString();
      final target = (gcNumber != null && gcNumber.isNotEmpty) ? gcNumber : gcId;

      if (target != null && target.isNotEmpty) {
        searchType.value = 'CN';
        selectedGcId.value = target;
        selectedGcData.value = {
          'id': gcId ?? target,
          'gcNumber': gcNumber ?? target,
        };
        fetchCnTrackingDetails(target);
      }
    } else if (args is String && args.isNotEmpty) {
      searchType.value = 'CN';
      selectedGcId.value = args;
      fetchCnTrackingDetails(args);
    }
  }

  void onSearchTypeChanged(String? newType) {
    if (newType == null || newType == searchType.value) return;
    searchType.value = newType;
    resetSelections();
  }

  void resetSelections() {
    selectedCustomerId.value = '';
    selectedCustomerData.clear();
    selectedBookingId.value = '';
    selectedBookingData.clear();
    selectedGcId.value = '';
    selectedGcData.clear();
    cnTrackingDetails.value = null;
    errorMessage.value = '';
  }

  void onCustomerSelected(String? id, Map<String, dynamic>? data) {
    if (id == null) {
      selectedCustomerId.value = '';
      selectedCustomerData.clear();
    } else {
      selectedCustomerId.value = id;
      if (data != null) selectedCustomerData.value = Map<String, dynamic>.from(data);
    }
    // Reset child selections
    selectedBookingId.value = '';
    selectedBookingData.clear();
    selectedGcId.value = '';
    selectedGcData.clear();
    cnTrackingDetails.value = null;
  }

  void onBookingSelected(String? id, Map<String, dynamic>? data) {
    if (id == null) {
      selectedBookingId.value = '';
      selectedBookingData.clear();
    } else {
      selectedBookingId.value = id;
      if (data != null) selectedBookingData.value = Map<String, dynamic>.from(data);
    }
    // Reset GC selection
    selectedGcId.value = '';
    selectedGcData.clear();
    cnTrackingDetails.value = null;
  }

  void onGcSelected(String? id, Map<String, dynamic>? data) {
    if (id == null) {
      selectedGcId.value = '';
      selectedGcData.clear();
      cnTrackingDetails.value = null;
    } else {
      selectedGcId.value = id;
      if (data != null) selectedGcData.value = Map<String, dynamic>.from(data);
      final cnNumber = data?['gcNumber']?.toString() ?? data?['cnNumber']?.toString() ?? id;
      fetchCnTrackingDetails(cnNumber);
    }
  }

  Future<void> fetchCnTrackingDetails(String cnNumber, {bool isRefresh = false}) async {
    if (cnNumber.isEmpty) return;
    if (!isRefresh) {
      isLoading.value = true;
      cnTrackingDetails.value = null;
    }
    errorMessage.value = '';

    try {
      final result = await repository.fetchCnTrackingDetails(cnNumber);
      if (isClosed) return;

      final currentCn = selectedGcData['gcNumber']?.toString() ?? selectedGcData['cnNumber']?.toString() ?? selectedGcId.value;
      if (currentCn.isEmpty || currentCn != cnNumber) return;

      if (result != null) {
        cnTrackingDetails.value = result;
      } else {
        errorMessage.value = 'cn_tracking_failed_to_load'.tr;
      }
    } catch (e) {
      if (isClosed) return;
      final currentCn = selectedGcData['gcNumber']?.toString() ?? selectedGcData['cnNumber']?.toString() ?? selectedGcId.value;
      if (currentCn.isEmpty || currentCn != cnNumber) return;

      final msg = e.toString().replaceFirst('Exception: ', '').trim();
      errorMessage.value = msg.isNotEmpty ? msg : 'cn_tracking_error_occurred'.tr;
    } finally {
      if (!isClosed) {
        final currentCn = selectedGcData['gcNumber']?.toString() ?? selectedGcData['cnNumber']?.toString() ?? selectedGcId.value;
        if (currentCn == cnNumber) {
          isLoading.value = false;
        }
      }
    }
  }
}
