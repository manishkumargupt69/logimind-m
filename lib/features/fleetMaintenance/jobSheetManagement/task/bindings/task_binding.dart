import 'package:get/get.dart';
import '../controllers/task_controller.dart';
import '../repositories/task_repository.dart';

class TaskBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<TaskRepository>()) {
      Get.lazyPut<TaskRepository>(() => TaskRepository());
    }
    Get.lazyPut<TaskController>(() => TaskController());
  }
}
