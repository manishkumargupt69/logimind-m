import 'package:get/get.dart';
import '../controllers/workflow_log_controller.dart';
import '../repositories/approval_repository.dart';

class WorkflowLogBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<ApprovalRepository>()) {
      Get.lazyPut<ApprovalRepository>(() => ApprovalRepository());
    }
    Get.lazyPut<WorkflowLogController>(() => WorkflowLogController());
  }
}
