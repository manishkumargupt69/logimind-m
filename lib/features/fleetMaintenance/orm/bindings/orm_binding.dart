import 'package:get/get.dart';
import '../controllers/orm_controller.dart';
import '../repositories/orm_repository.dart';

class OrmBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OrmRepository>(() => OrmRepository(), fenix: true);
    Get.lazyPut<OrmController>(() => OrmController());
  }
}