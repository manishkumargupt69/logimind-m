import 'package:get/get.dart';
import '../controllers/booking_request_controller.dart';
import '../repositories/booking_request_repository.dart';

class BookingRequestBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<BookingRequestRepository>()) {
      Get.lazyPut<BookingRequestRepository>(() => BookingRequestRepository());
    }
    Get.lazyPut<BookingRequestController>(() => BookingRequestController());
  }
}
