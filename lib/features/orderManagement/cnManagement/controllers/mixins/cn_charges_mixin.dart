import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import '../cn_form_utils.dart';

mixin CnChargesMixin on GetxController {
  ApiService get _apiService => Get.find<ApiService>();

  final charges = <Map<String, dynamic>>[].obs;
  final editingChargeIndex = RxnInt();
  final isLoadingChargeTypes = false.obs;
  final isLoadingRateBasis = false.obs;
  final chargeTypeOptions = <Map<String, dynamic>>[].obs;
  final chargeableOptions = <Map<String, dynamic>>[
    {'id': 'Yes', 'value': 'Yes'},
    {'id': 'No', 'value': 'No'},
  ].obs;
  final rateBasisOptions = <Map<String, dynamic>>[].obs;
  final selectedChargeTypeId = RxnString();
  final selectedServicesIncluded = <String>[].obs;
  final selectedChargeableId = RxnString();
  final selectedRateBasisId = RxnString();
  final selectedChargeTaxRate = Rx<double?>(0.0);
  final chargeRateController = TextEditingController();
  final chargeValueController = TextEditingController();
  final taxValueController = TextEditingController();

  num get totalChargeValue =>
      charges.fold<num>(0, (sum, e) => sum + numOrZero(e['chargeValue']));
  num get totalTaxValue =>
      charges.fold<num>(0, (sum, e) => sum + numOrZero(e['taxValue']));
  num get totalChargeAmount =>
      charges.fold<num>(0, (sum, e) => sum + numOrZero(e['totalAmount']));

  // Called from the main controller's onInit to wire up listeners.
  void initChargeListeners() {
    chargeValueController.addListener(_recalcTaxValue);
    ever<double?>(selectedChargeTaxRate, (_) => _recalcTaxValue());
  }

  void _recalcTaxValue() {
    final rate = selectedChargeTaxRate.value ?? 0.0;
    final chargeValue = numOrZero(chargeValueController.text);
    if (rate <= 0) return;
    if (chargeValueController.text.trim().isEmpty) return;
    final tax = (chargeValue * rate) / 100;
    final formatted = tax.toStringAsFixed(2);
    if (taxValueController.text.trim() != formatted) {
      taxValueController.text = formatted;
    }
  }

  Future<void> fetchChargeLookups() async {
    await Future.wait([fetchChargeTypes(), fetchRateBasis()]);
  }

  Future<void> fetchChargeTypes() async {
    if (isLoadingChargeTypes.value) return;
    try {
      isLoadingChargeTypes.value = true;
      final uri = Endpoints.searchItem();
      final body = {
        'sortBy': 'nameCode',
        'sortOrder': 'asc',
        'filters': {
          'goodsService': {'codeValue': 'Services'},
          'itemType': {'codeValue': 'Service'},
        },
        'include': {
          'hsnSacCode': {
            'select': {'gstRate': true, 'hsnSacCode': true},
          },
        },
      };
      final response = await _apiService.postJson(uri, body);
      final raw = (response?['data']?['data'] as List?) ?? const [];
      chargeTypeOptions.assignAll(
        raw
            .whereType<Map>()
            .map((e) {
              final hsnSac = e['hsnSacCode'];
              final gstRate =
                  hsnSac is Map ? numOrZero(hsnSac['gstRate']) : 0.0;
              return {
                'id': e['id']?.toString() ?? '',
                'value': e['nameCode']?.toString() ?? '',
                'taxRate': gstRate.toDouble(),
              };
            })
            .where((e) => (e['id'] ?? '').toString().isNotEmpty)
            .toList(),
      );
    } finally {
      isLoadingChargeTypes.value = false;
      update();
    }
  }

  Future<void> fetchRateBasis() async {
    if (isLoadingRateBasis.value) return;
    try {
      isLoadingRateBasis.value = true;
      final uri = Endpoints.searchUom();
      final body = {
        'sortBy': 'options',
        'sortOrder': 'asc',
        'filters': {
          'type': {'codeValue': 'Contract'},
        },
      };
      final response = await _apiService.postJson(uri, body);
      final raw = (response?['data']?['data'] as List?) ?? const [];
      final options = <Map<String, dynamic>>[];
      for (final uom in raw.whereType<Map>()) {
        final optionDetails = uom['optionDetails'];
        if (optionDetails is List) {
          for (final opt in optionDetails.whereType<Map>()) {
            final value = opt['value']?.toString() ?? '';
            final alias = opt['aliasName']?.toString() ?? '';
            if (value.isNotEmpty) {
              options.add({
                'id': value,
                'value': alias.isNotEmpty ? alias : value,
              });
            }
          }
        }
      }
      rateBasisOptions.assignAll(options);
    } finally {
      isLoadingRateBasis.value = false;
      update();
    }
  }

  void selectChargeType(String? id) {
    final v = id?.trim();
    if (v == null || v.isEmpty) {
      selectedChargeTypeId.value = null;
      selectedChargeTaxRate.value = null;
    } else {
      selectedChargeTypeId.value = v;
      final found = chargeTypeOptions.firstWhereOrNull((e) => e['id'] == v);
      selectedChargeTaxRate.value = numOrZero(found?['taxRate']).toDouble();
    }
    _recalcTaxValue();
    update();
  }

  void selectChargeable(String? id) {
    final v = id?.trim();
    selectedChargeableId.value = (v == null || v.isEmpty) ? null : v;
    update();
  }

  void selectRateBasis(String? id) {
    final v = id?.trim();
    selectedRateBasisId.value = (v == null || v.isEmpty) ? null : v;
    update();
  }

  void clearChargeForm() {
    selectedChargeTypeId.value = null;
    selectedServicesIncluded.clear();
    selectedChargeableId.value = null;
    selectedRateBasisId.value = null;
    selectedChargeTaxRate.value = 0;
    chargeRateController.clear();
    chargeValueController.clear();
    taxValueController.clear();
    editingChargeIndex.value = null;
    update();
  }

  void addCharge() {
    final typeId = selectedChargeTypeId.value?.trim() ?? '';
    final chargeableId = selectedChargeableId.value?.trim() ?? '';
    final rateBasisId = selectedRateBasisId.value?.trim() ?? '';
    if (typeId.isEmpty || chargeableId.isEmpty || rateBasisId.isEmpty) {
      SnackbarHelper.showWarning(
        'Please fill all required fields',
        title: 'Error',
      );
      return;
    }

    if (selectedServicesIncluded.contains(typeId)) {
      SnackbarHelper.showError(
        'The same item cannot be selected as both Charge Type and Services Included.',
        title: 'Validation Error',
      );
      return;
    }

    final chargeRate = numOrZero(chargeRateController.text);
    final chargeValue = numOrZero(chargeValueController.text);
    final taxRate = selectedChargeTaxRate.value;
    final taxValue = numOrZero(taxValueController.text);
    final totalAmount = chargeValue + taxValue;

    if (chargeRate <= 0 || chargeValue <= 0) {
      SnackbarHelper.showWarning('Please enter valid values', title: 'Error');
      return;
    }

    final typeName =
        chargeTypeOptions
            .firstWhereOrNull((e) => e['id'] == typeId)?['value']
            ?.toString() ??
            '';
    final chargeableName =
        chargeableOptions
            .firstWhereOrNull((e) => e['id'] == chargeableId)?['value']
            ?.toString() ??
            '';
    final rateBasisName =
        rateBasisOptions
            .firstWhereOrNull((e) => e['id'] == rateBasisId)?['value']
            ?.toString() ??
            '';
    final servicesIncludedIds = List<String>.from(selectedServicesIncluded);
    final servicesIncludedNames = servicesIncludedIds
        .map(
          (id) =>
      chargeTypeOptions
          .firstWhereOrNull((e) => e['id'] == id)?['value']
          ?.toString() ??
          '',
    )
        .where((n) => n.isNotEmpty)
        .toList();

    final chargeData = {
      'id': editingChargeIndex.value != null
          ? charges[editingChargeIndex.value!]['id']
          : DateTime.now().millisecondsSinceEpoch,
      'chargeTypeId': typeId,
      'chargeName': typeName,
      'servicesIncluded': servicesIncludedIds,
      'servicesIncludedNames': servicesIncludedNames,
      'chargeRate': chargeRate,
      'chargeableId': chargeableId,
      'chargeable': chargeableName,
      'rateBasisId': rateBasisId,
      'rateBasis': rateBasisName,
      'chargeValue': chargeValue,
      'taxRate': taxRate,
      'taxValue': taxValue,
      'totalAmount': totalAmount,
    };

    final editIdx = editingChargeIndex.value;
    if (editIdx != null && editIdx >= 0 && editIdx < charges.length) {
      charges[editIdx] = chargeData;
      editingChargeIndex.value = null;
    } else {
      charges.add(chargeData);
    }
    clearChargeForm();
    update();
  }

  void removeCharge(int index) {
    if (index < 0 || index >= charges.length) return;
    if (editingChargeIndex.value == index) {
      clearChargeForm();
    } else if (editingChargeIndex.value != null && editingChargeIndex.value! > index) {
      editingChargeIndex.value = editingChargeIndex.value! - 1;
    }
    charges.removeAt(index);
    update();
  }
  void editCharge(int index) {
    if (index < 0 || index >= charges.length) {
      return;
    }
    final c = charges[index];
    editingChargeIndex.value = index;
    selectedChargeTypeId.value = c['chargeTypeId']?.toString();

    // Services Included fallback
    final services = c['servicesIncluded'] ?? c['includingCharge'] ?? [];
    if (services is List) {
      final List<String> servicesList = [];
      for (final x in services) {
        if (x is String) {
          if (x.isNotEmpty) servicesList.add(x);
        } else if (x is Map) {
          final id = x['chargeTypeId']?.toString() ?? x['chargeType']?['id']?.toString() ?? '';
          if (id.isNotEmpty) servicesList.add(id);
        }
      }
      selectedServicesIncluded.assignAll(servicesList);
    } else {
      selectedServicesIncluded.clear();
    }


    // Chargeable fallback
    final chargeable = c['chargeableId'] ?? c['chargeable'];
    if (chargeable != null) {
      if (chargeable is bool) {
        selectedChargeableId.value = chargeable ? 'Yes' : 'No';
      } else if (chargeable.toString().toLowerCase() == 'true') {
        selectedChargeableId.value = 'Yes';
      } else if (chargeable.toString().toLowerCase() == 'false') {
        selectedChargeableId.value = 'No';
      } else {
        selectedChargeableId.value = chargeable.toString();
      }
    } else {
      selectedChargeableId.value = null;
    }

    // Rate Basis fallback
    selectedRateBasisId.value = (c['rateBasisId'] ?? c['rateBasisCode'])?.toString();
    selectedChargeTaxRate.value = numOrZero(c['taxRate']).toDouble();
    chargeRateController.text = c['chargeRate']?.toString() ?? '';
    chargeValueController.text = c['chargeValue']?.toString() ?? '';
    taxValueController.text = c['taxValue']?.toString() ?? '';
    update();
  }
}

