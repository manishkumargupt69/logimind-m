import 'package:get/get.dart';
import 'package:transportation/routes/app_routes.dart';
import '../models/order_visibility_model.dart';
import '../repositories/order_visibility_repository.dart';

class OrderVisibilityController extends GetxController {
  final OrderVisibilityRepository repository;

  OrderVisibilityController({OrderVisibilityRepository? repository})
      : repository = repository ??
            (Get.isRegistered<OrderVisibilityRepository>()
                ? Get.find<OrderVisibilityRepository>()
                : OrderVisibilityRepository());

  // Search endpoints & payloads delegation
  dynamic get customerSearchEndpoint => repository.customerSearchEndpoint;
  Map<String, dynamic> get customerSearchPayload => repository.customerSearchPayload;

  dynamic get bookingSearchEndpoint => repository.bookingSearchEndpoint;
  Map<String, dynamic> get bookingSearchPayload => repository.bookingSearchPayload;
  Map<String, dynamic> getBookingSearchPayloadForCustomer(String customerId) =>
      repository.getBookingSearchPayloadForCustomer(customerId);

  // Search by mode: 'Customer', 'Booking'
  final RxString searchType = 'Customer'.obs;

  // Selected values & option data maps
  final RxString selectedCustomerId = ''.obs;
  final RxMap<String, dynamic> selectedCustomerData = <String, dynamic>{}.obs;

  final RxString selectedBookingId = ''.obs;
  final RxMap<String, dynamic> selectedBookingData = <String, dynamic>{}.obs;

  // Details state
  final Rxn<OrderTrackingDataModel> orderTrackingDetails = Rxn<OrderTrackingDataModel>();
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
      final bookingId = (args['bookingId'] ?? args['id'])?.toString();
      final bookingNumber = (args['bookingNumber'] ?? args['bookingNo'])?.toString();
      final target = (bookingNumber != null && bookingNumber.isNotEmpty) ? bookingNumber : bookingId;

      if (target != null && target.isNotEmpty) {
        if (selectedBookingId.value == target && orderTrackingDetails.value != null) {
          return;
        }
        searchType.value = 'Booking';
        selectedBookingId.value = target;
        selectedBookingData.value = {
          'id': bookingId ?? target,
          'bookingNo': bookingNumber ?? target,
          'bookingNumber': bookingNumber ?? target,
        };
        fetchOrderTrackingDetails(target);
      }
    } else if (args is String && args.isNotEmpty) {
      if (selectedBookingId.value == args && orderTrackingDetails.value != null) {
        return;
      }
      searchType.value = 'Booking';
      selectedBookingId.value = args;
      fetchOrderTrackingDetails(args);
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
    orderTrackingDetails.value = null;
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
    // Reset child booking selection
    selectedBookingId.value = '';
    selectedBookingData.clear();
    orderTrackingDetails.value = null;
  }

  void onBookingSelected(String? id, Map<String, dynamic>? data) {
    if (id == null) {
      selectedBookingId.value = '';
      selectedBookingData.clear();
      orderTrackingDetails.value = null;
    } else {
      selectedBookingId.value = id;
      if (data != null) selectedBookingData.value = Map<String, dynamic>.from(data);
      final bNo = data?['bookingNo']?.toString() ?? data?['bookingNumber']?.toString() ?? id;
      fetchOrderTrackingDetails(bNo);
    }
  }

  void navigateToCnTracking(String cnNumber) {
    if (cnNumber.isEmpty || cnNumber == '--') return;
    Get.toNamed(
      AppRoutes.cnTracking,
      arguments: {'gcNumber': cnNumber, 'cnNumber': cnNumber},
    );
  }

  void navigateToTripTracking(String tripNumber) {
    if (tripNumber.isEmpty || tripNumber == '--') return;
    Get.toNamed(
      AppRoutes.tripTracking,
      arguments: {'tripNumber': tripNumber},
    );
  }

  Future<void> fetchOrderTrackingDetails(String bookingNumber, {bool isRefresh = false}) async {
    if (bookingNumber.isEmpty) return;
    if (!isRefresh) {
      isLoading.value = true;
      orderTrackingDetails.value = null;
    }
    errorMessage.value = '';

    try {
      final result = await repository.fetchOrderTrackingDetails(bookingNumber);
      if (isClosed) return;

      final currentBooking = selectedBookingData['bookingNo']?.toString() ?? selectedBookingData['bookingNumber']?.toString() ?? selectedBookingId.value;
      if (currentBooking.isEmpty || currentBooking != bookingNumber) return;

      if (result != null) {
        orderTrackingDetails.value = result;
      } else {
        errorMessage.value = 'order_visibility_failed_to_load'.tr;
      }
    } catch (e) {
      if (isClosed) return;
      final currentBooking = selectedBookingData['bookingNo']?.toString() ?? selectedBookingData['bookingNumber']?.toString() ?? selectedBookingId.value;
      if (currentBooking.isEmpty || currentBooking != bookingNumber) return;

      final msg = e.toString().replaceFirst('Exception: ', '').trim();
      errorMessage.value =
          msg.isNotEmpty ? msg : 'order_visibility_failed_to_load'.tr;
    } finally {
      if (!isClosed) {
        final currentBooking = selectedBookingData['bookingNo']?.toString() ?? selectedBookingData['bookingNumber']?.toString() ?? selectedBookingId.value;
        if (currentBooking == bookingNumber) {
          isLoading.value = false;
        }
      }
    }
  }
}
