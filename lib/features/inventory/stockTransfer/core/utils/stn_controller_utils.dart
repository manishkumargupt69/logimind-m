import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/features/inventory/stockTransfer/dispatchStn/controller/dispatch_stn_controller.dart';
import 'package:transportation/features/inventory/stockTransfer/dispatchedStn/controller/dispatched_stn_controller.dart';
import 'package:transportation/features/inventory/stockTransfer/generateStn/controllers/generate_stock_transfer_controller.dart';
import 'package:transportation/features/inventory/stockTransfer/receiveStn/controller/receive_stn_controller.dart';
import 'package:transportation/features/inventory/stockTransfer/receivedStn/controller/received_stn_controller.dart';

class StnControllerUtils {
  StnControllerUtils._();

  /// Refreshes all active Stock Transfer controllers registered in GetX.
  /// Used to synchronize tab state immediately after a create, edit, dispatch, or receive action.
  static void refreshAllStnControllers() {
    if (Get.isRegistered<GenerateStockTransferController>()) {
      try {
        Get.find<GenerateStockTransferController>().refreshList();
      } catch (e) {
        debugPrint('[StnControllerUtils] Error refreshing GenerateStockTransferController: $e');
      }
    }
    if (Get.isRegistered<DispatchStnController>()) {
      try {
        Get.find<DispatchStnController>().refreshList();
      } catch (e) {
        debugPrint('[StnControllerUtils] Error refreshing DispatchStnController: $e');
      }
    }
    if (Get.isRegistered<DispatchedStnController>()) {
      try {
        Get.find<DispatchedStnController>().refreshList();
      } catch (e) {
        debugPrint('[StnControllerUtils] Error refreshing DispatchedStnController: $e');
      }
    }
    if (Get.isRegistered<ReceiveStnController>()) {
      try {
        Get.find<ReceiveStnController>().refreshList();
      } catch (e) {
        debugPrint('[StnControllerUtils] Error refreshing ReceiveStnController: $e');
      }
    }
    if (Get.isRegistered<ReceivedStnController>()) {
      try {
        Get.find<ReceivedStnController>().refreshList();
      } catch (e) {
        debugPrint('[StnControllerUtils] Error refreshing ReceivedStnController: $e');
      }
    }
  }
}
