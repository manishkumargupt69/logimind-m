import 'package:get/get.dart';
import '../controllers/generate_stock_transfer_controller.dart';
import '../repositories/generate_stock_transfer_repository.dart';

class GenerateStnBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<GenerateStockTransferRepository>(
      () => GenerateStockTransferRepository(),
    );
    Get.lazyPut<GenerateStockTransferController>(
      () => GenerateStockTransferController(
        repository: Get.find<GenerateStockTransferRepository>(),
      ),
    );
  }
}
