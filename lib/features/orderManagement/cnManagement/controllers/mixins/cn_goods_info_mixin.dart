import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/features/orderManagement/cnManagement/filter/cn_filter.dart';

String _extractLabelSerial(dynamic item) {
  if (item == null) return '';
  if (item is Map) {
    final sNo = (item['serialNo'] ?? item['labelSerial'] ?? item['serial'])?.toString().trim();
    if (sNo != null && sNo.isNotEmpty) return sNo;
  }
  final str = item.toString().trim();
  if (str.startsWith('{') && (str.contains('serialNo') || str.contains('labelSerial'))) {
    final match = RegExp(r'''(?:serialNo|labelSerial)\s*[:=]\s*['"]?([^,'"\s}]+)''', caseSensitive: false).firstMatch(str);
    if (match != null && match.group(1) != null) {
      return match.group(1)!.trim();
    }
  }
  return str;
}

mixin CnGoodsInfoMixin on GetxController {
  ApiService get _apiService => Get.find<ApiService>();

  final shipments = <Map<String, dynamic>>[].obs;
  final editingShipmentIndex = RxnInt();
  final ghuSerialNumbers = <String>[].obs;
  final ghuLabelSerials = <String>[].obs;
  final ghuOptions = <String>[].obs;
  final ghuIdByNameCode = <String, String>{}.obs;
  final ghuDescriptionByNameCode = <String, String>{}.obs;
  final isLoadingGhu = false.obs;
  final containsOptions = <String>[].obs;
  final materialsByNameCode = <String, Map<String, dynamic>>{}.obs;
  final isLoadingMaterials = false.obs;
  final hazardousOptions = <String>[].obs;
  final selectedGhu = RxnString();
  final selectedContains = RxnString();
  final selectedHazardous = RxnString();
  final weightUomOptions = <String>[].obs;
  final isLoadingWeightUoms = false.obs;
  final selectedWeightUom = RxnString();
  final volumeUomOptions = <String>[].obs;
  final isLoadingVolumeUoms = false.obs;
  final selectedVolumeUom = RxnString();
  final ghuDescriptionController = TextEditingController();
  final ghuQtyController = TextEditingController(text: '1');
  final weightController = TextEditingController();
  final ghuSerialNoController = TextEditingController();
  final materialGroupController = TextEditingController();
  final goodsValueController = TextEditingController();
  final hsnCodeController = TextEditingController();
  final lengthController = TextEditingController(text: '1');
  final widthController = TextEditingController(text: '1');
  final heightController = TextEditingController(text: '1');

  void initGoodsInfoDefaults() {
    if (ghuOptions.isEmpty) fetchGhuList();
    if (weightUomOptions.isEmpty) fetchWeightUoms();
    if (volumeUomOptions.isEmpty) fetchVolumeUoms();
    if (containsOptions.isEmpty) fetchMaterialList();
    if (hazardousOptions.isEmpty) {
      hazardousOptions.assignAll(['No', 'Yes']);
    }
    selectedHazardous.value ??= 'No';
    selectedWeightUom.value ??= 'KG';
    selectedVolumeUom.value ??= 'Cu Ft';
  }

  void selectGhu(String? nameCode) {
    selectedGhu.value = nameCode;
    if (nameCode == null) return;
    final desc = ghuDescriptionByNameCode[nameCode] ?? '';
    if (desc.isNotEmpty) ghuDescriptionController.text = desc;
  }

  void selectContainsMaterial(String? nameCode) {
    selectedContains.value = nameCode;
    if (nameCode == null) return;
    final material = materialsByNameCode[nameCode];
    if (material == null) return;
    final hsnObj = material['hsnCode'];
    final hsnSac =
        (hsnObj is Map ? hsnObj['hsnSacCode'] : null)?.toString() ?? '';
    if (hsnSac.isNotEmpty) hsnCodeController.text = hsnSac;

    final rawMaterialGroup = material['materialGroup'];
    String groupStr = '';
    if (rawMaterialGroup is Map) {
      groupStr = rawMaterialGroup['codeValue']?.toString() ??
          rawMaterialGroup['name']?.toString() ??
          '';
    } else if (rawMaterialGroup != null) {
      groupStr = rawMaterialGroup.toString();
    }
    if (groupStr.isNotEmpty) {
      materialGroupController.text = groupStr;
    }
  }

  void clearShipmentForm() {
    selectedGhu.value = null;
    selectedContains.value = null;
    selectedHazardous.value = 'No';
    selectedWeightUom.value = 'KG';
    selectedVolumeUom.value = 'Cu Ft';
    ghuDescriptionController.clear();
    ghuQtyController.text = '1';
    weightController.clear();
    ghuSerialNoController.clear();
    ghuSerialNumbers.clear();
    ghuLabelSerials.clear();
    materialGroupController.clear();
    goodsValueController.clear();
    hsnCodeController.clear();
    lengthController.text = '1';
    widthController.text = '1';
    heightController.text = '1';
    editingShipmentIndex.value = null; // Add this line
  }

  bool addShipment() {
    final ghu = selectedGhu.value?.trim() ?? '';
    final desc = ghuDescriptionController.text.trim();
    final qty = int.tryParse(ghuQtyController.text.trim()) ?? 0;
    final wt = double.tryParse(weightController.text.trim()) ?? 0;
    final contains = selectedContains.value?.trim() ?? '';
    final hazardous = selectedHazardous.value?.trim() ?? 'No';
    final l = double.tryParse(lengthController.text.trim()) ?? 0;
    final w = double.tryParse(widthController.text.trim()) ?? 0;
    final h = double.tryParse(heightController.text.trim()) ?? 0;

    final hasWeight = wt > 0;
    final hasVolume = (l > 0 && w > 0 && h > 0);

    if (ghu.isEmpty || desc.isEmpty || qty <= 0) {
      SnackbarHelper.clearAll();
      SnackbarHelper.showError('Please fill required fields', title: 'Required Field');
      return false;
    }

    if (!hasWeight && !hasVolume) {
      SnackbarHelper.clearAll();
      SnackbarHelper.showWarning(
        'Please enter either Weight or Dimensions (L×W×H). Both cannot be empty.',
        title: 'Validation Error',
      );
      return false;
    }

    if (ghuSerialNumbers.isEmpty && ghuSerialNoController.text.trim().isNotEmpty) {
      final parsed = ghuSerialNoController.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      if (parsed.isNotEmpty) {
        ghuSerialNumbers.assignAll(parsed);
      }
    }

    if (ghuSerialNumbers.isNotEmpty && ghuSerialNumbers.length != qty) {
      SnackbarHelper.clearAll();
      SnackbarHelper.showWarning(
        'Please enter serial numbers for all $qty packages or leave empty.',
        title: 'Serial Numbers Mismatch',
      );
      return false;
    }

    final validLabels = ghuLabelSerials
        .map(_extractLabelSerial)
        .where((s) => s.isNotEmpty)
        .toList();
    if (validLabels.isEmpty ||
        validLabels.length != qty ||
        validLabels.any((s) => s.trim().isEmpty)) {
      SnackbarHelper.clearAll();
      SnackbarHelper.showError(
        'Please scan or enter GHU label serials for all packages ($qty required).',
        title: 'GHU Label Serials Required',
      );
      return false;
    }











    final editIdx = editingShipmentIndex.value;
    final existingDoc = (editIdx != null && editIdx >= 0 && editIdx < shipments.length)
        ? shipments[editIdx]
        : null;

    // Extract ghuCode from nameCode e.g., "Barcode Label Printer (GHU005)"
    String ghuCode = '';
    if (ghu.contains('(') && ghu.contains(')')) {
      ghuCode = ghu.substring(ghu.lastIndexOf('(') + 1, ghu.lastIndexOf(')'));
    }

    // Format dimensions: "qty × l × w × h"
    final lStr = l % 1 == 0 ? l.toInt().toString() : l.toString();
    final wStr = w % 1 == 0 ? w.toInt().toString() : w.toString();
    final hStr = h % 1 == 0 ? h.toInt().toString() : h.toString();
    final dimensions = hasVolume ? "$qty × $lStr × $wStr × $hStr" : "";

    final ghuIdVal = ghuIdByNameCode[ghu] ?? existingDoc?['ghuid']?.toString() ?? '';

    // Rebuild serials list with ONLY "serialNo" and "ghuid" keys as expected by backend,
    // while carefully preserving existing record IDs to prevent "linked record" database deletion errors.
    final List<Map<String, dynamic>> updatedSerials = [];
    final originalSerials = existingDoc?['serials'];
    final Set<String> usedOriginalIds = {};

    for (int i = 0; i < ghuSerialNumbers.length; i++) {
      final sNo = ghuSerialNumbers[i];
      final Map<String, dynamic> serialMap = {
        'serialNo': sNo,
        'ghuid': ghuIdVal,
      };

      if (originalSerials is List) {
        // 1. Try to find an exact match for this serial number that has not been used yet
        dynamic matchingOrig = originalSerials.firstWhereOrNull((orig) {
          if (orig is! Map) return false;
          final origId = orig['id']?.toString() ?? '';
          final origSNo = orig['serialNo']?.toString() ?? '';
          return origSNo == sNo && !usedOriginalIds.contains(origId);
        });

        // 2. Fallback to matching by index if the original at index 'i' has not been used yet
        if (matchingOrig == null && i < originalSerials.length) {
          final origAtIndex = originalSerials[i];
          if (origAtIndex is Map) {
            final origId = origAtIndex['id']?.toString() ?? '';
            if (!usedOriginalIds.contains(origId)) {
              matchingOrig = origAtIndex;
            }
          }
        }

        if (matchingOrig is Map) {
          final origId = matchingOrig['id']?.toString() ?? '';
          if (origId.isNotEmpty) {
            serialMap['id'] = origId;
            usedOriginalIds.add(origId);
          }
          final origShipmentDetailId = matchingOrig['shipmentDetailId']?.toString() ?? '';
          if (origShipmentDetailId.isNotEmpty) {
            serialMap['shipmentDetailId'] = origShipmentDetailId;
          }
        }
      }
      updatedSerials.add(serialMap);
    }

    // Safely resolve dropdown fields falling back to existing doc values to avoid race condition wipes
    final rawMaterial = contains.isNotEmpty
        ? materialsByNameCode[contains]
        : (existingDoc?['material'] as Map<String, dynamic>?);

    final resolvedMaterialId = contains.isNotEmpty
        ? (materialsByNameCode[contains]?['id']?.toString() ?? '')
        : (existingDoc?['materialId']?.toString() ?? '');

    final resolvedWeightUom = (selectedWeightUom.value?.isNotEmpty == true)
        ? selectedWeightUom.value!
        : (existingDoc?['weightUom']?.toString() ?? '');

    final resolvedVolumeUom = (selectedVolumeUom.value?.isNotEmpty == true)
        ? selectedVolumeUom.value!
        : (existingDoc?['volumeUom']?.toString() ?? '');

    String finalVolumeUom = resolvedVolumeUom;
    if (finalVolumeUom.toUpperCase() == 'CU FT' ||
        finalVolumeUom.toUpperCase() == 'CU. FT.' ||
        finalVolumeUom.toUpperCase() == 'CUBIC FEET') {
      finalVolumeUom = 'CFT';
    }

    final rawMaterialGroup = rawMaterial?['materialGroup'];
    String materialGroupStr = '';
    if (rawMaterialGroup is Map) {
      materialGroupStr = rawMaterialGroup['codeValue']?.toString() ?? rawMaterialGroup['name']?.toString() ?? '';
    } else if (rawMaterialGroup != null) {
      materialGroupStr = rawMaterialGroup.toString();
    }

    final finalMaterialGroup = materialGroupController.text.trim().isNotEmpty
        ? materialGroupController.text.trim()
        : materialGroupStr;

    final shipmentData = {
      // 1. Preserve parent shipment keys (like id, bookingRequestId, gcId, etc.)
      if (existingDoc != null) ...existingDoc,

      // 2. Overwrite modified properties
      "ghuid": ghuIdVal,
      "ghuDescription": desc,
      "ghuSrNo": ghuSerialNoController.text.trim(),
      "ghuName": ghu,
      "ghuCode": ghuCode,
      "quantity": qty,
      "weightUom": resolvedWeightUom,
      "weight": wt,
      "totalWeight": qty * wt,
      "volumeUom": hasVolume ? finalVolumeUom : "",
      "dimensions": dimensions,
      "totalVolume": hasVolume ? (qty * l * w * h) : 0,
      "materialId": resolvedMaterialId,
      "material": rawMaterial,
      "materialGroup": finalMaterialGroup,
      "labelSerials": ghuLabelSerials.map(_extractLabelSerial).where((e) => e.isNotEmpty).toList(),
      "goodsValue": num.tryParse(goodsValueController.text.trim()) ?? 0,
      "hsnCode": hsnCodeController.text.trim(),
      "isHazardous": hazardous == 'Yes',
      "serialNo": List<String>.from(ghuSerialNumbers),
      "serials": updatedSerials,

      // Retain helper fields locally for form refilling
      "length": l,
      "width": w,
      "height": h,
      "contains": contains.isNotEmpty ? contains : (existingDoc?['contains']?.toString() ?? ''),
      "hazardous": hazardous,
    };

    if (editIdx != null && editIdx >= 0 && editIdx < shipments.length) {
      shipments[editIdx] = shipmentData;
      editingShipmentIndex.value = null;
    } else {
      shipments.add(shipmentData);
    }
    clearShipmentForm();
    return true;
  }

  Future<void> fetchGhuList() async {
    try {
      isLoadingGhu.value = true;
      final response = await _apiService.postJson(
        Endpoints.searchGhu(),
        CNManagementFilter.fetchGhuList,
      );
      final list = (response?['data']?['data'] as List<dynamic>?) ?? [];
      final names = <String>[];
      final idMap = <String, String>{};
      final descMap = <String, String>{};
      for (final item in list) {
        final m = item as Map?;
        if (m == null) continue;
        final nameCode = m['nameCode']?.toString().trim() ?? '';
        final id = m['id']?.toString().trim() ?? '';
        final desc = m['description']?.toString().trim() ?? '';
        if (nameCode.isNotEmpty && id.isNotEmpty) {
          names.add(nameCode);
          idMap[nameCode] = id;
          if (desc.isNotEmpty) descMap[nameCode] = desc;
        }
      }
      if (names.isNotEmpty) {
        ghuOptions.assignAll(names);
        ghuIdByNameCode.assignAll(idMap);
        ghuDescriptionByNameCode.assignAll(descMap);

        // Auto-resolve ghuName for shipments
        for (int i = 0; i < shipments.length; i++) {
          final s = shipments[i];
          final ghuid = s['ghuid']?.toString() ?? '';
          final ghuNameVal = s['ghuName']?.toString() ?? '';
          if (ghuid.isNotEmpty && ghuNameVal.isEmpty) {
            final entry = idMap.entries.where((e) => e.value == ghuid).firstOrNull;
            if (entry != null) {
              final updated = Map<String, dynamic>.from(s);
              updated['ghuName'] = entry.key;
              shipments[i] = updated;
            }
          }
        }
      }
    } catch (e) {
      log('Error fetching GHU list: $e');
    } finally {
      isLoadingGhu.value = false;
      update();
    }
  }

  Future<void> fetchWeightUoms() async {
    try {
      isLoadingWeightUoms.value = true;
      final response = await _apiService.postJson(
        Endpoints.searchUom(),
        CNManagementFilter.fetchLoadWeightUoms,
      );
      final list = (response?['data']?['data'] as List<dynamic>?) ?? [];
      final seen = <String>{};
      final options = <String>[];
      for (final item in list) {
        final raw = (item as Map?)?['options'];
        if (raw is List) {
          for (final opt in raw) {
            final s = opt?.toString().trim();
            if (s != null && s.isNotEmpty && seen.add(s)) options.add(s);
          }
        }
      }
      weightUomOptions.assignAll(options.isNotEmpty ? options : ['KG', 'Tonn']);
    } catch (e) {
      if (weightUomOptions.isEmpty) weightUomOptions.assignAll(['KG', 'Tonn']);
    } finally {
      isLoadingWeightUoms.value = false;
      update();
    }
  }

  Future<void> fetchVolumeUoms() async {
    try {
      isLoadingVolumeUoms.value = true;
      final response = await _apiService.postJson(
        Endpoints.searchUom(),
        CNManagementFilter.fetchVolumeUoms,
      );
      final list = (response?['data']?['data'] as List<dynamic>?) ?? [];
      final seen = <String>{};
      final options = <String>[];
      for (final item in list) {
        final raw = (item as Map?)?['options'];
        if (raw is List) {
          for (final opt in raw) {
            final s = opt?.toString().trim();
            if (s != null && s.isNotEmpty && seen.add(s)) options.add(s);
          }
        }
      }
      volumeUomOptions.assignAll(
        options.isNotEmpty ? options : ['CFT', 'CCM', 'CM'],
      );
    } catch (e) {
      if (volumeUomOptions.isEmpty) {
        volumeUomOptions.assignAll(['CFT', 'CCM', 'CM']);
      }
    } finally {
      isLoadingVolumeUoms.value = false;
      update();
    }
  }

  Future<void> fetchMaterialList() async {
    try {
      isLoadingMaterials.value = true;
      final response = await _apiService.postJson(
        Endpoints.searchMaterial(),
        CNManagementFilter.fetchMaterialList,
      );
      final list = (response?['data']?['data'] as List<dynamic>?) ?? [];
      final names = <String>[];
      final map = <String, Map<String, dynamic>>{};
      for (final item in list) {
        final m = item as Map<String, dynamic>?;
        if (m == null) continue;
        final nameCode = m['nameCode']?.toString().trim() ?? '';
        if (nameCode.isEmpty) continue;
        names.add(nameCode);
        map[nameCode] = m;
      }
      if (names.isNotEmpty) {
        containsOptions.assignAll(names);
        materialsByNameCode.assignAll(map);

        // Auto-resolve material names/dropdown entries and materialGroup for in-memory shipments
        for (int i = 0; i < shipments.length; i++) {
          final s = shipments[i];
          final matId = s['materialId']?.toString() ?? '';
          final containsVal = s['contains']?.toString() ?? '';
          if (matId.isNotEmpty) {
            final entry = map.entries.where((e) => e.value['id'] == matId).firstOrNull;
            if (entry != null) {
              final updated = Map<String, dynamic>.from(s);
              if (containsVal.isEmpty) {
                updated['contains'] = entry.key;
              }
              final currentMg = updated['materialGroup']?.toString().trim() ?? '';
              if (currentMg.isEmpty) {
                final rawMg = entry.value['materialGroup'];
                if (rawMg is Map) {
                  updated['materialGroup'] = rawMg['codeValue']?.toString() ?? rawMg['name']?.toString() ?? '';
                } else if (rawMg != null) {
                  updated['materialGroup'] = rawMg.toString().trim();
                }
              }
              shipments[i] = updated;
            }
          }
        }
      }
    } catch (e) {
      log('Error fetching materials: $e');
      if (containsOptions.isEmpty) {
        containsOptions.assignAll(['Household', 'Electronics', 'Furniture']);
      }
    } finally {
      isLoadingMaterials.value = false;
      update();
    }
  }

  void editShipment(int index) {
    if (index < 0 || index >= shipments.length) return;
    final s = shipments[index];

    editingShipmentIndex.value = index;

    // Refill form values (auto-resolve dropdown key from ID fallback)
    String? ghuNameVal = s['ghuName']?.toString();
    final ghuidVal = s['ghuid']?.toString() ?? '';
    if ((ghuNameVal == null || ghuNameVal.isEmpty) && ghuidVal.isNotEmpty) {
      final entry = ghuIdByNameCode.entries
          .where((e) => e.value == ghuidVal)
          .firstOrNull;
      if (entry != null) {
        ghuNameVal = entry.key;
      }
    }
    selectedGhu.value = ghuNameVal;

    ghuDescriptionController.text = s['ghuDescription']?.toString() ?? '';
    ghuQtyController.text = s['quantity']?.toString() ?? '1';
    weightController.text = s['weight']?.toString() ?? '';
    selectedWeightUom.value = s['weightUom']?.toString();
    lengthController.text = s['length']?.toString() ?? '1';
    widthController.text = s['width']?.toString() ?? '1';
    heightController.text = s['height']?.toString() ?? '1';
    selectedVolumeUom.value = s['volumeUom']?.toString();
    ghuSerialNoController.text = s['ghuSrNo']?.toString() ?? '';

    // Robustly extract serials list from either raw local field or backend nested field
    final serialList = s['serialNo'] ?? s['serials'];
    if (serialList is List) {
      final List<String> extractedSerials = [];
      for (final item in serialList) {
        if (item is String) {
          extractedSerials.add(item);
        } else if (item is Map) {
          final sNo = item['serialNo']?.toString() ?? '';
          if (sNo.isNotEmpty) {
            extractedSerials.add(sNo);
          }
        }
      }
      ghuSerialNumbers.assignAll(extractedSerials);
    } else {
      ghuSerialNumbers.clear();
    }

    String? containsVal = s['contains']?.toString();
    final matId = s['materialId']?.toString() ?? '';
    if ((containsVal == null || containsVal.isEmpty) && matId.isNotEmpty) {
      final entry = materialsByNameCode.entries
          .where((e) => e.value['id'] == matId)
          .firstOrNull;
      if (entry != null) {
        containsVal = entry.key;
      }
    }
    selectedContains.value = containsVal;

    String materialGroupVal = s['materialGroup']?.toString().trim() ?? '';
    if (materialGroupVal.isEmpty && containsVal != null && containsVal.isNotEmpty) {
      final mat = materialsByNameCode[containsVal];
      final rawMg = mat?['materialGroup'];
      if (rawMg is Map) {
        materialGroupVal = rawMg['codeValue']?.toString() ?? rawMg['name']?.toString() ?? '';
      } else if (rawMg != null) {
        materialGroupVal = rawMg.toString().trim();
      }
    }
    materialGroupController.text = materialGroupVal;

    final labelSerialsList = s['labelSerials'];
    if (labelSerialsList is List && labelSerialsList.isNotEmpty) {
      ghuLabelSerials.assignAll(
        labelSerialsList
            .map((e) => (e is Map ? e['serialNo']?.toString() : e?.toString()) ?? '')
            .where((e) => e.isNotEmpty)
            .toList(),
      );
    } else {
      ghuLabelSerials.clear();
    }

    goodsValueController.text = s['goodsValue']?.toString() ?? '';
    hsnCodeController.text = s['hsnCode']?.toString() ?? '';
    selectedHazardous.value = s['hazardous']?.toString() ?? 'No';
  }

  Map<String, dynamic> parseRestoredShipment(Map<String, dynamic> map) {
    final ghuid = map['ghuid']?.toString() ?? '';
    final ghuEntry = ghuIdByNameCode.entries
        .where((entry) => entry.value == ghuid)
        .firstOrNull;
    final ghuName = ghuEntry?.key ?? map['ghuName']?.toString() ?? '';

    // Extract or retain ghuCode
    String ghuCode = map['ghuCode']?.toString() ?? '';
    if (ghuCode.isEmpty && ghuName.contains('(') && ghuName.contains(')')) {
      ghuCode = ghuName.substring(ghuName.lastIndexOf('(') + 1, ghuName.lastIndexOf(')'));
    }

    final materialId = map['materialId']?.toString() ?? '';
    final materialEntry = materialsByNameCode.entries
        .where((entry) => entry.value['id'] == materialId)
        .firstOrNull;
    final contains = materialEntry?.key ?? map['contains']?.toString() ?? '';

    // Resolve materialGroup
    String materialGroupStr = map['materialGroup']?.toString().trim() ?? '';
    if (materialGroupStr.isEmpty) {
      final rawMg = map['material']?['materialGroup'] ?? materialEntry?.value['materialGroup'];
      if (rawMg is Map) {
        materialGroupStr = rawMg['codeValue']?.toString() ?? rawMg['name']?.toString() ?? '';
      } else if (rawMg != null) {
        materialGroupStr = rawMg.toString().trim();
      }
    }

    double l = 1;
    double w = 1;
    double h = 1;
    final dim = map['dimensions']?.toString() ?? '';
    if (dim.isNotEmpty) {
      final parts = dim.split(RegExp(r'[×x*]'));
      if (parts.length >= 4) {
        l = double.tryParse(parts[1].trim()) ?? 1;
        w = double.tryParse(parts[2].trim()) ?? 1;
        h = double.tryParse(parts[3].trim()) ?? 1;
      }
    }

    final isHazardous = map['isHazardous'] == true || map['hazardous'] == 'Yes';

    // Parse backend nested serials and prepare them for flat local lists
    final rawSerials = map['serials'] ?? map['serialNo'];
    final List<String> serialNoList = [];
    if (rawSerials is List) {
      for (final item in rawSerials) {
        if (item is String) {
          serialNoList.add(item);
        } else if (item is Map) {
          final sNo = item['serialNo']?.toString() ?? '';
          if (sNo.isNotEmpty) {
            serialNoList.add(sNo);
          }
        }
      }
    }
    final ghuSrNoStr = map['ghuSrNo']?.toString() ?? (serialNoList.isNotEmpty ? serialNoList.first : '');

    // Parse labelSerials (extracting serialNo from Maps if present)
    final rawLabelSerials = map['labelSerials'];
    final List<String> labelSerialsList = [];
    if (rawLabelSerials is List && rawLabelSerials.isNotEmpty) {
      for (final item in rawLabelSerials) {
        if (item is String) {
          if (item.trim().isNotEmpty) labelSerialsList.add(item.trim());
        } else if (item is Map) {
          final sNo = item['serialNo']?.toString() ?? '';
          if (sNo.isNotEmpty) {
            labelSerialsList.add(sNo);
          }
        }
      }
    }

    return {
      ...map,
      "ghuName": ghuName,
      "ghuCode": ghuCode,
      "contains": contains,
      "materialGroup": materialGroupStr,
      "labelSerials": labelSerialsList,
      "length": l,
      "width": w,
      "height": h,
      "hazardous": isHazardous ? 'Yes' : 'No',
      "serialNo": serialNoList,
      "ghuSrNo": ghuSrNoStr,
    };
  }
}
