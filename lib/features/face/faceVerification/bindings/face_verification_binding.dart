import 'package:get/get.dart';
import '../repositories/face_verification_repository.dart';
import '../controllers/face_verification_controller.dart';

class FaceVerificationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FaceVerificationRepository>(() => FaceVerificationRepository());
    Get.lazyPut<FaceVerificationController>(() => FaceVerificationController());
  }
}
