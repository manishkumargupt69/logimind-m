import 'package:get/get.dart';
import '../controllers/pending_approval_controller.dart';
import '../repositories/approval_repository.dart';

class PendingApprovalBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<ApprovalRepository>()) {
      Get.lazyPut<ApprovalRepository>(() => ApprovalRepository());
     }
    Get.lazyPut<PendingApprovalController>(() => PendingApprovalController());
  }
}
