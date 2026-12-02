import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/core/utils/local_storage/storage_helper.dart';
import 'package:transportation/features/vendorPortal/equipments/models/vendor_equipment_search_response.dart';
import '../repositories/vendor_equipment_repository.dart';

class VendorEquipmentFormController extends GetxController {
  final VendorEquipmentRepository _repository;

  VendorEquipmentFormController({VendorEquipmentRepository? repository})
      : _repository = repository ??
            (Get.isRegistered<VendorEquipmentRepository>()
                ? Get.find<VendorEquipmentRepository>()
                : Get.put(VendorEquipmentRepository()));

  final RxString selectedEquipmentId = ''.obs;
  final RxString selectedEquipmentName = ''.obs;

  final RxList<String> serials = <String>[].obs;
  final TextEditingController serialInputController = TextEditingController();
  final FocusNode serialInputFocusNode = FocusNode();

  final RxBool isSubmitting = false.obs;
  final RxBool isEditing = false.obs;
  final RxString editingEquipmentId = ''.obs;
  final RxString vendorId = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _populateFromArguments();
    if (selectedEquipmentId.value.isNotEmpty && selectedEquipmentName.value.isEmpty) {
      fetchEquipmentName();
    }
  }

  Future<void> fetchEquipmentName() async {
    if (selectedEquipmentId.value.isEmpty) return;
    try {
      final name = await _repository.fetchEquipmentName(selectedEquipmentId.value);
      if (name != null && name.isNotEmpty) {
        selectedEquipmentName.value = name;
      }
    } catch (e) {
      debugPrint('Error fetching equipment name: $e');
    }
  }

  @override
  void onClose() {
    serialInputController.dispose();
    serialInputFocusNode.dispose();
    super.onClose();
  }

  void _populateFromArguments() {
    final args = Get.arguments;
    if (args is Map) {
      if (args['vendorId'] != null && args['vendorId'].toString().trim().isNotEmpty) {
        vendorId.value = args['vendorId'].toString().trim();
      }
      if (args['equipment'] != null) {
        final eq = args['equipment'];
        if (eq is VendorEquipment) {
          isEditing.value = true;
          editingEquipmentId.value = eq.id;
          selectedEquipmentId.value = eq.equipmentId;
          selectedEquipmentName.value = eq.equipment?.nameCode ??
              eq.equipment?.itemName ??
              eq.equipment?.itemCode ??
              '';
          serials.assignAll(eq.serials.map((s) => s.serialNumber).toList());
          if (vendorId.value.isEmpty && eq.vendorId.isNotEmpty) {
            vendorId.value = eq.vendorId;
          }
        } else if (eq is Map) {
          isEditing.value = true;
          editingEquipmentId.value = eq['id']?.toString() ?? '';
          selectedEquipmentId.value = eq['equipmentId']?.toString() ?? '';
          selectedEquipmentName.value = eq['equipment']?['nameCode']?.toString() ??
              eq['equipment']?['name']?.toString() ??
              '';
          final rawSerials = eq['serials'] as List?;
          if (rawSerials != null) {
            serials.assignAll(
              rawSerials
                  .map((s) => s is Map ? (s['serialNumber']?.toString() ?? '') : s.toString())
                  .where((s) => s.isNotEmpty)
                  .toList(),
            );
          }
          if (vendorId.value.isEmpty && eq['vendorId'] != null) {
            vendorId.value = eq['vendorId'].toString();
          }
        }
      }
    }
  }

  void addSerialFromInput() {
    final text = serialInputController.text.trim();
    if (text.isEmpty) return;

    final parts = text
        .split(RegExp(r'[,;\n]'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    for (final part in parts) {
      if (!serials.contains(part)) {
        serials.add(part);
      }
    }
    serialInputController.clear();
  }

  void removeSerial(int index) {
    if (index >= 0 && index < serials.length) {
      serials.removeAt(index);
    }
  }

  void clearAllSerials() {
    serials.clear();
  }

  void resetForm() {
    if (isEditing.value) {
      _populateFromArguments();
    } else {
      selectedEquipmentId.value = '';
      selectedEquipmentName.value = '';
      serials.clear();
      serialInputController.clear();
    }
  }

  Future<void> submit() async {
    if (isSubmitting.value) return;
    FocusManager.instance.primaryFocus?.unfocus();

    // Auto-add any pending text from the serial input field
    if (serialInputController.text.trim().isNotEmpty) {
      addSerialFromInput();
    }

    // Validation
    if (selectedEquipmentId.value.isEmpty) {
      showCommonDialog(
        title: 'Missing Field',
        message: 'Please select Handling Equipment.',
        isError: true,
      );
      return;
    }

    if (serials.isEmpty) {
      showCommonDialog(
        title: 'Missing Field',
        message: 'Please enter at least one Serial Number.',
        isError: true,
      );
      return;
    }

    // Resolve vendorId
    String resolvedVendorId = vendorId.value.trim();
    if (resolvedVendorId.isEmpty) {
      final p = Get.parameters['vendorId']?.toString().trim();
      if (p != null && p.isNotEmpty) resolvedVendorId = p;
    }
    if (resolvedVendorId.isEmpty) {
      final ud = await StorageHelper.getUserData();
      final savedVendorId = ud?.vendorId?.toString().trim();
      if (savedVendorId != null && savedVendorId.isNotEmpty) {
        resolvedVendorId = savedVendorId;
      } else {
        final id = ud?.id?.toString().trim();
        if (id != null && id.isNotEmpty) resolvedVendorId = id;
      }
    }
    if (resolvedVendorId.isEmpty) {
      final details = await StorageHelper.getUserDetails();
      final id = details?.userId.toString().trim();
      if (id != null && id.isNotEmpty) resolvedVendorId = id;
    }

    if (resolvedVendorId.isEmpty) {
      showCommonDialog(
        title: 'Error',
        message: 'Unable to determine vendor ID.',
        isError: true,
      );
      return;
    }

    final data = <String, dynamic>{
      "vendorId": resolvedVendorId,
      "equipmentId": selectedEquipmentId.value,
      "quantity": serials.length,
      "serials": serials.toList(),
    };

    isSubmitting.value = true;
    try {
      final response = isEditing.value
          ? await _repository.updateVendorEquipment(
              id: editingEquipmentId.value,
              data: data,
            )
          : await _repository.addVendorEquipment(data);

      final status = response?['status']?.toString();
      final msg = response?['message']?.toString();

      if (status?.toLowerCase() == 'success') {
        Get.back(result: true);
        showCommonDialog(
          title: 'Success',
          message: msg ??
              (isEditing.value
                  ? 'Vendor equipment updated successfully.'
                  : 'Vendor equipment added successfully.'),
          isError: false,
        );
      } else {
        showCommonDialog(
          title: 'Error',
          message: msg ??
              (isEditing.value
                  ? 'Failed to update vendor equipment.'
                  : 'Failed to add vendor equipment.'),
          isError: true,
        );
      }
    } catch (e) {
      showCommonDialog(title: 'Error', message: e.toString(), isError: true);
    } finally {
      isSubmitting.value = false;
    }
  }
}
