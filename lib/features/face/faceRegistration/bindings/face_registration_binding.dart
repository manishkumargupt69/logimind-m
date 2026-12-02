import 'package:get/get.dart';
import '../repositories/face_registration_repository.dart';
import '../controllers/face_registration_controller.dart';

class FaceRegistrationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FaceRegistrationRepository>(() => FaceRegistrationRepository());
    Get.lazyPut<FaceRegistrationController>(() => FaceRegistrationController());
  }
}
