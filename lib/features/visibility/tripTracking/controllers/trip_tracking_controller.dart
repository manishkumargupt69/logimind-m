import 'package:get/get.dart';
import 'package:transportation/routes/app_routes.dart';
import '../models/trip_tracking_model.dart';
import '../repositories/trip_tracking_repository.dart';

class TripTrackingController extends GetxController {
  final TripTrackingRepository repository;

  TripTrackingController({TripTrackingRepository? repository})
      : repository = repository ??
            (Get.isRegistered<TripTrackingRepository>()
                ? Get.find<TripTrackingRepository>()
                : TripTrackingRepository());

  dynamic get tripSearchEndpoint => repository.tripSearchEndpoint;
  Map<String, dynamic> get tripSearchPayload => repository.tripSearchPayload;

  // Selected trip state
  final RxString selectedTripId = ''.obs;
  final RxMap<String, dynamic> selectedTripData = <String, dynamic>{}.obs;

  // Details state
  final Rxn<TripTrackingDataModel> tripTrackingDetails = Rxn<TripTrackingDataModel>();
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
    resetSelection();
    _argumentsHandled = false;
    super.onClose();
  }

  void handleArguments(dynamic args) {
    if (args == null) return;
    if (args is Map) {
      final tripNumber = (args['tripNumber'] ?? args['id'] ?? args['tripNo'])?.toString();
      if (tripNumber != null && tripNumber.isNotEmpty) {
        selectedTripId.value = tripNumber;
        selectedTripData.value = {
          'id': tripNumber,
          'tripNumber': tripNumber,
        };
        fetchTripTrackingDetails(tripNumber);
      }
    } else if (args is String && args.isNotEmpty) {
      selectedTripId.value = args;
      fetchTripTrackingDetails(args);
    }
  }

  void resetSelection() {
    selectedTripId.value = '';
    selectedTripData.clear();
    tripTrackingDetails.value = null;
    errorMessage.value = '';
  }

  void onTripSelected(String? id, Map<String, dynamic>? data) {
    if (id == null) {
      resetSelection();
    } else {
      selectedTripId.value = id;
      if (data != null) selectedTripData.value = Map<String, dynamic>.from(data);
      final tripNum = data?['tripNumber']?.toString() ?? id;
      fetchTripTrackingDetails(tripNum);
    }
  }

  void navigateToCnTracking(String cnNumber) {
    if (cnNumber.isEmpty || cnNumber == '--') return;
    Get.toNamed(
      AppRoutes.cnTracking,
      arguments: {'gcNumber': cnNumber, 'cnNumber': cnNumber},
    );
  }

  void navigateToOrderVisibility(String bookingNumber) {
    if (bookingNumber.isEmpty || bookingNumber == '--') return;
    Get.toNamed(
      AppRoutes.orderVisibility,
      arguments: {
        'bookingNumber': bookingNumber,
        'bookingNo': bookingNumber,
      },
    );
  }

  Future<void> fetchTripTrackingDetails(String tripNumber, {bool isRefresh = false}) async {
    if (tripNumber.isEmpty) return;
    if (!isRefresh) {
      isLoading.value = true;
      tripTrackingDetails.value = null;
    }
    errorMessage.value = '';

    try {
      final result = await repository.fetchTripTrackingDetails(tripNumber);
      if (isClosed) return;

      final currentTrip = selectedTripData['tripNumber']?.toString() ?? selectedTripId.value;
      if (currentTrip.isEmpty || currentTrip != tripNumber) return;

      if (result != null) {
        tripTrackingDetails.value = result;
      } else {
        errorMessage.value = 'trip_tracking_failed_to_load'.tr;
      }
    } catch (e) {
      if (isClosed) return;
      final currentTrip = selectedTripData['tripNumber']?.toString() ?? selectedTripId.value;
      if (currentTrip.isEmpty || currentTrip != tripNumber) return;

      final msg = e.toString().replaceFirst('Exception: ', '').trim();
      errorMessage.value = msg.isNotEmpty ? msg : 'trip_tracking_error_occurred'.tr;
    } finally {
      if (!isClosed) {
        final currentTrip = selectedTripData['tripNumber']?.toString() ?? selectedTripId.value;
        if (currentTrip == tripNumber) {
          isLoading.value = false;
        }
      }
    }
  }
}
