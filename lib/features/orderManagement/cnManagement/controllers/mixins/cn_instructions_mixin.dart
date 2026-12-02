import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';

mixin CnInstructionsMixin on GetxController {
  ApiService get _apiService => Get.find<ApiService>();

  final instructions = <Map<String, dynamic>>[].obs;
  final isLoadingInstructionTypes = false.obs;
  final isLoadingInstructionNames = false.obs;
  final instructionTypeOptions = <Map<String, dynamic>>[].obs;
  final instructionNameOptions = <Map<String, dynamic>>[].obs;
  final editingInstructionIndex = RxnInt();
  final selectedInstructionTypeId = RxnString();
  final selectedInstructionNameId = RxnString();
  final instructionDescriptionController = TextEditingController();

  Future<void> fetchInstructionLookups() async {
    await fetchInstructionTypes();
  }

  Future<void> fetchInstructionTypes() async {
    if (isLoadingInstructionTypes.value) return;
    try {
      isLoadingInstructionTypes.value = true;
      final uri = Endpoints.searchGeneralCode();
      final body = {
        'sortBy': 'codeValue',
        'sortOrder': 'asc',
        'filters': {'codeType': 'InstructionType'},
      };
      final response = await _apiService.postJson(uri, body);
      final raw = (response?['data']?['data'] as List?) ?? const [];
      instructionTypeOptions.assignAll(
        raw
            .whereType<Map>()
            .map(
              (e) => {
                'id': e['id']?.toString() ?? '',
                'value': e['codeValue']?.toString() ?? '',
              },
            )
            .where((e) => (e['id'] ?? '').toString().isNotEmpty)
            .toList(),
      );
    } finally {
      isLoadingInstructionTypes.value = false;
      update();
    }
  }

  Future<void> fetchInstructionNames({required String typeId}) async {
    if (isLoadingInstructionNames.value) return;
    try {
      isLoadingInstructionNames.value = true;
      instructionNameOptions.clear();
      final uri = Endpoints.searchInstruction();
      final body = {
        'sortBy': 'name',
        'sortOrder': 'asc',
        'filters': {'instructionTypeId': typeId},
      };
      final response = await _apiService.postJson(uri, body);
      final raw = (response?['data']?['data'] as List?) ?? const [];
      instructionNameOptions.assignAll(
        raw
            .whereType<Map>()
            .map(
              (e) => {
            'id': e['id']?.toString() ?? '',
            'value':
            e['nameCode']?.toString() ?? e['name']?.toString() ?? '',
            'plainName': e['name']?.toString() ?? '', // Store plain name
            'description': e['description']?.toString() ?? '',
          },
        )
            .where((e) => (e['id'] ?? '').toString().isNotEmpty)
            .toList(),
      );
    } finally {
      isLoadingInstructionNames.value = false;
      update();
    }
  }

  void selectInstructionType(String? id) {
    final v = id?.trim();
    selectedInstructionNameId.value = null;
    instructionNameOptions.clear();
    if (v == null || v.isEmpty) {
      selectedInstructionTypeId.value = null;
    } else {
      selectedInstructionTypeId.value = v;
      fetchInstructionNames(typeId: v);
    }
    update();
  }

  // Replace selectInstructionName with:
  void selectInstructionName(String? id) {
    final v = id?.trim();
    selectedInstructionNameId.value = (v == null || v.isEmpty) ? null : v;
    if (v != null && v.isNotEmpty) {
      final found = instructionNameOptions.firstWhereOrNull((e) => e['id'] == v);
      final desc = found?['description']?.toString() ?? '';
      if (desc.isNotEmpty) {
        instructionDescriptionController.text = desc;
      }
    }
    update();
  }

  void clearInstructionForm() {
    selectedInstructionTypeId.value = null;
    selectedInstructionNameId.value = null;
    instructionDescriptionController.clear();
    editingInstructionIndex.value = null;
    update();
  }

  void addInstruction() {
    final typeId = selectedInstructionTypeId.value?.trim() ?? '';
    final nameId = selectedInstructionNameId.value?.trim() ?? '';
    final desc = instructionDescriptionController.text.trim();

    if (typeId.isEmpty || nameId.isEmpty || desc.isEmpty) {
      SnackbarHelper.showWarning(
        'Please fill all required fields',
        title: 'Error',
      );
      return;
    }

    final typeName =
        instructionTypeOptions
            .firstWhereOrNull((e) => e['id'] == typeId)?['value']
            ?.toString() ??
            '';
    final nameEntry = instructionNameOptions.firstWhereOrNull((e) => e['id'] == nameId);
    final nameCodeVal = nameEntry?['value']?.toString() ?? '';
    final plainName = nameEntry?['plainName']?.toString() ?? nameCodeVal;
    final instructionData = {
      'id': editingInstructionIndex.value != null
          ? instructions[editingInstructionIndex.value!]['id']
          : DateTime.now().millisecondsSinceEpoch,
      'instructionTypeId': typeId,
      'instructionType': typeName,
      'instructionNameId': nameId,
      'instructionName': nameCodeVal,
      'plainName': plainName,
      'description': desc,
      'isAutoPopulated': false, // Defaults to false for manually added instructions
    };

    final editIdx = editingInstructionIndex.value;
    if (editIdx != null && editIdx >= 0 && editIdx < instructions.length) {
      instructions[editIdx] = instructionData;
      editingInstructionIndex.value = null;
    } else {
      instructions.add(instructionData);
    }
    clearInstructionForm();
    update();
  }

  void removeInstruction(int index) {
    if (index < 0 || index >= instructions.length) return;
    if (editingInstructionIndex.value == index) {
      clearInstructionForm();
    } else if (editingInstructionIndex.value != null && editingInstructionIndex.value! > index) {
      editingInstructionIndex.value = editingInstructionIndex.value! - 1;
    }
    instructions.removeAt(index);
    update();
  }

  Future<void> editInstruction(int index) async {
    if (index < 0 || index >= instructions.length) return;
    final it = instructions[index];
    editingInstructionIndex.value = index;
    // 1. Resolve instructionTypeId using the string type name
    String? typeId = it['instructionTypeId']?.toString();
    if (typeId == null || typeId.isEmpty) {
      final typeName = it['instructionType']?.toString() ?? '';
      final foundType = instructionTypeOptions.firstWhereOrNull(
            (e) => e['value']?.toString().toLowerCase() == typeName.toLowerCase(),
      );
      typeId = foundType?['id']?.toString();
    }
    selectedInstructionTypeId.value = typeId;
    if (typeId != null && typeId.isNotEmpty) {
      // 2. Await the name options to load for this instruction type
      await fetchInstructionNames(typeId: typeId);
      // 3. Resolve instructionNameId using the string name value
      String? nameId = it['instructionNameId']?.toString();
      if (nameId == null || nameId.isEmpty) {
        final nameVal = it['instructionName']?.toString() ?? '';
        final cleanNameVal = nameVal.trim().toLowerCase();

        final foundName = instructionNameOptions.firstWhereOrNull((e) {
          final val = e['value']?.toString() ?? '';
          final plain = e['plainName']?.toString() ?? '';
          return val.trim().toLowerCase() == cleanNameVal ||
              plain.trim().toLowerCase() == cleanNameVal;
        });
        nameId = foundName?['id']?.toString();
      }
      selectedInstructionNameId.value = nameId;
    } else {
      selectedInstructionNameId.value = null;
    }
    instructionDescriptionController.text = it['description']?.toString() ?? '';
    update();
  }
}
