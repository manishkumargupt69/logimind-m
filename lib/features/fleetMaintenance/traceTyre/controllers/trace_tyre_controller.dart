import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import '../models/trace_tyre_model.dart';
import '../repositories/trace_tyre_repository.dart';

class TraceTyreController extends GetxController {
  final TraceTyreRepository _repository;

  TraceTyreController({TraceTyreRepository? repository})
      : _repository = repository ?? (Get.isRegistered<TraceTyreRepository>() ? Get.find<TraceTyreRepository>() : Get.put(TraceTyreRepository()));

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final Rxn<TraceTyreDetailModel> tyreDetails = Rxn<TraceTyreDetailModel>();
  final RxString selectedTyreId = ''.obs;
  final RxString selectedTyreLabel = ''.obs;
  final RxMap<String, dynamic> selectedOptionData = <String, dynamic>{}.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args != null && args is Map) {
      if (args['id'] != null) {
        selectedTyreId.value = args['id'].toString();
        selectedTyreLabel.value = args['tyreNumber']?.toString() ?? '';
        selectedOptionData.value = {
          'id': selectedTyreId.value,
          'tyreNumber': selectedTyreLabel.value,
        };
        fetchTyreDetails(selectedTyreId.value);
      }
    } else if (args != null && args is String) {
      selectedTyreId.value = args;
      fetchTyreDetails(selectedTyreId.value);
    }
  }

  Future<void> fetchTyreDetails(String id) async {
    selectedTyreId.value = id;
    if (id.trim().isEmpty) {
      tyreDetails.value = null;
      errorMessage.value = '';
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';
    tyreDetails.value = null;

    try {
      final model = await _repository.fetchTraceTyreDetails(id);
      tyreDetails.value = model;
    } catch (e) {
      debugPrint("TraceTyreController.fetchTyreDetails error: $e");
      final msg = e.toString().replaceAll('Exception: ', '');
      errorMessage.value = msg;
      SnackbarHelper.clearAll();
      SnackbarHelper.showError(msg);
    } finally {
      isLoading.value = false;
    }
  }

  void resetSelection() {
    selectedTyreId.value = '';
    selectedTyreLabel.value = '';
    selectedOptionData.clear();
    tyreDetails.value = null;
    errorMessage.value = '';
    isLoading.value = false;
  }
}
