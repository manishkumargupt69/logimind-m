import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import 'package:transportation/features/fleetMaintenance/jobSheetManagement/tyreJobSheet/controllers/tyre_job_sheet_controller.dart';

class TyreDetailItem {
  final String id;
  final String tyreJobSheetHeaderId;
  final String tyreId;
  final String tyreNumber;
  final String make;
  final String model;
  final String size;
  final String tyreType;
  final bool stepney;
  final bool old;
  final int life;
  final String inventoryStatus;
  final String? lastWheelPositionId;
  final String? lastWheelPositionName;
  final String? lastWPDate;
  final num lastPSI;
  final num lastNSD;
  final num prevKmRun;
  final num totalKmRun;

  // Editable Form Observables & Controllers
  final RxString currentWheelPositionId = ''.obs;
  final RxString currentWheelPositionName = ''.obs;
  final Rxn<DateTime> currentWPDate = Rxn<DateTime>();
  final TextEditingController currentPSICtrl = TextEditingController();
  final TextEditingController currentNSDCtrl = TextEditingController();
  final TextEditingController remarksCtrl = TextEditingController();

  TyreDetailItem({
    required this.id,
    required this.tyreJobSheetHeaderId,
    required this.tyreId,
    required this.tyreNumber,
    required this.make,
    required this.model,
    required this.size,
    required this.tyreType,
    required this.stepney,
    required this.old,
    required this.life,
    required this.inventoryStatus,
    this.lastWheelPositionId,
    this.lastWheelPositionName,
    this.lastWPDate,
    required this.lastPSI,
    required this.lastNSD,
    required this.prevKmRun,
    required this.totalKmRun,
    String? currentWPId,
    String? currentWPName,
    DateTime? currentWPDt,
    num? currentPSIVal,
    num? currentNSDVal,
    String? initialRemarks,
  }) {
    if (currentWPId != null && currentWPId.isNotEmpty) {
      currentWheelPositionId.value = currentWPId;
    }
    if (currentWPName != null && currentWPName.isNotEmpty) {
      currentWheelPositionName.value = currentWPName;
    }
    if (currentWPDt != null) {
      currentWPDate.value = currentWPDt;
    }
    if (currentPSIVal != null) {
      currentPSICtrl.text = currentPSIVal.toString();
    }
    if (currentNSDVal != null) {
      currentNSDCtrl.text = currentNSDVal.toString();
    }
    if (initialRemarks != null && initialRemarks.isNotEmpty) {
      remarksCtrl.text = initialRemarks;
    }
  }

  bool get isAssigned => currentWheelPositionId.value.isNotEmpty;

  String get nsdStatus {
    final text = currentNSDCtrl.text.trim();
    final nsd = double.tryParse(text) ?? lastNSD.toDouble();
    if (nsd < 3.0) return 'Critical';
    if (nsd <= 5.0) return 'Warning';
    return 'Good';
  }

  void dispose() {
    currentPSICtrl.dispose();
    currentNSDCtrl.dispose();
    remarksCtrl.dispose();
  }
}

class TyreJobSheetFormController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();

  // State flags
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
  final RxString tyreJobSheetId = ''.obs;

  // Header Details
  final RxString tyrejobSheetNumber = ''.obs;
  final RxString locationId = ''.obs;
  final RxString locationName = ''.obs;
  final RxString vehicleId = ''.obs;
  final RxString vehicleNumber = ''.obs;
  final RxString modelName = ''.obs;
  final RxString driverId = ''.obs;
  final RxString driverName = ''.obs;
  final RxString driverMobile = ''.obs;
  final Rxn<DateTime> vehicleInDate = Rxn<DateTime>();
  final Rxn<DateTime> vehicleOutDate = Rxn<DateTime>();
  final Rxn<DateTime> expectedCompletionDate = Rxn<DateTime>();
  final Rxn<DateTime> actualCompletionDate = Rxn<DateTime>();
  final RxInt prevKmReading = 0.obs;
  final RxInt kmReading = 0.obs;
  final RxInt kmRun = 0.obs;
  final RxInt totalTyres = 0.obs;
  final RxBool isSubmitted = false.obs;
  final RxString statusId = ''.obs;
  final RxString selectedTyreSupervisorId = ''.obs;
  final RxString selectedTyreSupervisorName = ''.obs;
  final TextEditingController remarksCtrl = TextEditingController();

  // Tyre Details List
  final RxList<TyreDetailItem> tyreDetails = <TyreDetailItem>[].obs;

  // Master Lists
  final RxList<Map<String, dynamic>> wheelPositionMaster = <Map<String, dynamic>>[].obs;

  // Summary Badges
  int get totalTyresCount => tyreDetails.length;
  int get wpAssignedCount => tyreDetails.where((e) => e.isAssigned).length;
  int get wpUnassignedCount => tyreDetails.where((e) => !e.isAssigned).length;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map && args['id'] != null) {
      tyreJobSheetId.value = args['id'].toString();
    } else if (Get.parameters['id'] != null) {
      tyreJobSheetId.value = Get.parameters['id']!;
    }

    if (tyreJobSheetId.value.isNotEmpty) {
      loadInitialData();
    } else {
      showCommonDialog(
        title: 'Error',
        message: 'No Tyre Job Sheet ID provided.',
        isError: true,
      );
    }
  }

  @override
  void onClose() {
    remarksCtrl.dispose();
    for (final item in tyreDetails) {
      item.dispose();
    }
    super.onClose();
  }

  Future<void> loadInitialData() async {
    isLoading.value = true;
    try {
      await Future.wait([
        fetchWheelPositionMaster(),
        fetchTyreJobSheetDetails(),
      ]);
    } catch (e) {
      debugPrint('Error loading initial Tyre Job Sheet form data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchWheelPositionMaster() async {
    try {
      final response = await _apiService.postJson(
        Endpoints.searchGeneralCode(),
        {
          "sortOrder": "asc",
          "sortBy": "codeValue",
          "filters": {"codeType": "TyreWheelPosition"},
          "select": {"id": true, "codeValue": true, "codeDescription": true},
          "page": 1,
          "limit": 100,
        },
      );
      if (response != null && response['status'] == 'success') {
        final data = response['data']?['data'] as List?;
        if (data != null) {
          wheelPositionMaster.assignAll(
            data.map((item) => Map<String, dynamic>.from(item)).toList(),
          );
          // Sync any currently loaded tyre items whose wheel position name is not yet resolved
          for (final item in tyreDetails) {
            if (item.currentWheelPositionId.value.isNotEmpty &&
                item.currentWheelPositionName.value.isEmpty) {
              final match = wheelPositionMaster.firstWhereOrNull(
                (e) => e['id']?.toString() == item.currentWheelPositionId.value,
              );
              if (match != null) {
                item.currentWheelPositionName.value = match['codeValue']?.toString() ?? '';
              }
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching wheel positions: $e');
    }
  }

  Future<void> fetchTyreJobSheetDetails() async {
    try {
      // User specified exact payload:
      // {"include":{"tyreSupervisor":{"select":{"id":true,"name":true,"nameCode":true}},"tyreJobSheetDetails":{"include":{"lastWheelPosition":{"select":{"id":true,"codeValue":true}}}}}}
      final body = {
        "include": {
          "tyreSupervisor": {
            "select": {"id": true, "name": true, "nameCode": true}
          },
          "tyreJobSheetDetails": {
            "include": {
              "lastWheelPosition": {
                "select": {"id": true, "codeValue": true}
              }
            }
          }
        }
      };

      final response = await _apiService.postJson(
        Endpoints.detailsTyreJobSheet(tyreJobSheetId.value),
        body,
      );

      if (response == null || response['status'] != 'success') {
        final msg = response?['message'] ?? 'Failed to load details.';
        showCommonDialog(title: 'Error', message: msg, isError: true);
        return;
      }

      final data = response['data']?['data'] as Map<String, dynamic>?;
      if (data == null) return;

      tyrejobSheetNumber.value = data['tyrejobSheetNumber']?.toString() ?? '';
      locationId.value = data['locationId']?.toString() ?? '';
      locationName.value = data['locationName']?.toString() ?? '';
      vehicleId.value = data['vehicleId']?.toString() ?? '';
      vehicleNumber.value = data['vehicleNumber']?.toString() ?? '';
      modelName.value = data['modelName']?.toString() ?? '';
      driverId.value = data['driverId']?.toString() ?? '';
      driverName.value = data['driverName']?.toString() ?? '';
      driverMobile.value = data['driverMobile']?.toString() ?? '';

      if (data['vehicleInDate'] != null) {
        vehicleInDate.value = DateTime.tryParse(data['vehicleInDate'].toString());
      }
      if (data['vehicleOutDate'] != null) {
        vehicleOutDate.value = DateTime.tryParse(data['vehicleOutDate'].toString());
      }
      if (data['expectedCompletionDate'] != null) {
        expectedCompletionDate.value = DateTime.tryParse(data['expectedCompletionDate'].toString());
      }
      if (data['actualCompletionDate'] != null) {
        actualCompletionDate.value = DateTime.tryParse(data['actualCompletionDate'].toString());
      }

      prevKmReading.value = _toInt(data['prevKmReading']) ?? 0;
      kmReading.value = _toInt(data['kmReading']) ?? 0;
      kmRun.value = _toInt(data['kmRun']) ?? 0;
      totalTyres.value = _toInt(data['totalTyres']) ?? 0;
      isSubmitted.value = data['submit'] == true;
      statusId.value = data['statusId']?.toString() ?? '';

      final supervisor = data['tyreSupervisor'] as Map<String, dynamic>?;
      if (supervisor != null) {
        selectedTyreSupervisorId.value = supervisor['id']?.toString() ?? '';
        selectedTyreSupervisorName.value = supervisor['nameCode']?.toString() ??
            supervisor['name']?.toString() ??
            '';
      } else if (data['tyreSupervisorId'] != null) {
        selectedTyreSupervisorId.value = data['tyreSupervisorId'].toString();
      }

      remarksCtrl.text = data['remarks']?.toString() ?? '';

      // Parse Tyre Details list
      final rawDetails = data['tyreJobSheetDetails'] as List?;
      final items = <TyreDetailItem>[];
      if (rawDetails != null) {
        for (final item in rawDetails) {
          final m = Map<String, dynamic>.from(item);
          final lastWP = m['lastWheelPosition'] as Map<String, dynamic>?;

          DateTime? currWPDt;
          if (m['currentWPDate'] != null) {
            currWPDt = DateTime.tryParse(m['currentWPDate'].toString());
          }

          final currWPId = m['currentWheelPositionId']?.toString();
          String? currWPName = m['currentWheelPosition']?['codeValue']?.toString();
          if ((currWPName == null || currWPName.isEmpty) && currWPId != null && currWPId.isNotEmpty) {
            final match = wheelPositionMaster.firstWhereOrNull(
              (e) => e['id']?.toString() == currWPId,
            );
            currWPName = match?['codeValue']?.toString();
          }

          items.add(
            TyreDetailItem(
              id: m['id']?.toString() ?? '',
              tyreJobSheetHeaderId: m['tyreJobSheetHeaderId']?.toString() ?? '',
              tyreId: m['tyreId']?.toString() ?? '',
              tyreNumber: m['tyreNumber']?.toString() ?? '',
              make: m['make']?.toString() ?? '',
              model: m['model']?.toString() ?? '',
              size: m['size']?.toString() ?? '',
              tyreType: m['tyreType']?.toString() ?? '',
              stepney: m['stepney'] == true,
              old: m['old'] == true,
              life: _toInt(m['life']) ?? 0,
              inventoryStatus: m['inventoryStatus']?.toString() ?? 'Used (USD)',
              lastWheelPositionId: m['lastWheelPositionId']?.toString(),
              lastWheelPositionName: lastWP?['codeValue']?.toString(),
              lastWPDate: m['lastWPDate']?.toString(),
              lastPSI: _toNum(m['lastPSI']),
              lastNSD: _toNum(m['lastNSD']),
              prevKmRun: _toNum(m['prevKmRun']),
              totalKmRun: _toNum(m['totalKmRun']),
              currentWPId: currWPId,
              currentWPName: currWPName,
              currentWPDt: currWPDt,
              currentPSIVal: m['currentPSI'] != null ? _toNum(m['currentPSI']) : null,
              currentNSDVal: m['currentNSD'] != null ? _toNum(m['currentNSD']) : null,
              initialRemarks: m['remarks']?.toString(),
            ),
          );
        }
      }

      tyreDetails.assignAll(items);
    } catch (e) {
      debugPrint('Error fetching Tyre Job Sheet details: $e');
      showCommonDialog(title: 'Error', message: e.toString(), isError: true);
    }
  }

  Future<void> pickExpectedCompletionDate(BuildContext context) async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: expectedCompletionDate.value ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (pickedDate == null || !context.mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(expectedCompletionDate.value ?? now),
    );

    expectedCompletionDate.value = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime?.hour ?? 0,
      pickedTime?.minute ?? 0,
    );
  }

  Future<void> pickActualCompletionDate(BuildContext context) async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: actualCompletionDate.value ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (pickedDate == null || !context.mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(actualCompletionDate.value ?? now),
    );

    actualCompletionDate.value = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime?.hour ?? 0,
      pickedTime?.minute ?? 0,
    );
  }

  Future<void> pickCurrentWPDate(BuildContext context, TyreDetailItem item) async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: item.currentWPDate.value ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (pickedDate == null) return;

    item.currentWPDate.value = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
    );
  }

  Future<bool> saveOrSubmit({BuildContext? context, required bool isSubmit}) async {
    if (isSaving.value) return false;
    isSaving.value = true;

    try {
      final payload = <String, dynamic>{
        'tyreJobSheetHeaderId': tyreJobSheetId.value,
        'submit': isSubmit,
        'tyreDetails': tyreDetails.map((item) {
          final psiText = item.currentPSICtrl.text.trim();
          final nsdText = item.currentNSDCtrl.text.trim();

          final psiVal = psiText.isNotEmpty
              ? (int.tryParse(psiText) ?? num.tryParse(psiText))
              : null;
          final nsdVal = nsdText.isNotEmpty
              ? (int.tryParse(nsdText) ?? num.tryParse(nsdText))
              : null;

          String? wpDate;
          if (item.currentWPDate.value != null) {
            wpDate = item.currentWPDate.value!.toUtc().toIso8601String();
          } else if (item.currentWheelPositionId.value.isNotEmpty ||
              psiVal != null ||
              nsdVal != null) {
            wpDate = DateTime.now().toUtc().toIso8601String();
          }

          return <String, dynamic>{
            'tyreJobSheetDetailId': item.id,
            'currentWheelPositionId': item.currentWheelPositionId.value.isNotEmpty
                ? item.currentWheelPositionId.value
                : null,
            'currentPSI': psiVal,
            'currentNSD': nsdVal,
            'currentWPDate': wpDate,
          };
        }).toList(),
      };

      final uri = Endpoints.updateTyreReading();
      final response = await _apiService.postJson(uri, payload);

      final isSuccess = response != null &&
          (response['status'] == 'success' ||
              response['tyreJobSheetHeaderId'] != null ||
              response['data'] != null);

      if (!isSuccess) {
        final msg = response?['message'] ??
            response?['error'] ??
            'Failed to save Tyre Job Sheet readings.';
        showCommonDialog(title: 'Error', message: msg.toString(), isError: true);
        return false;
      }

      final successMsg = response?['message']?.toString() ??
          (isSubmit
              ? 'Tyre reading(s) updated and JobSheet submitted successfully'
              : 'Tyre readings saved successfully.');

      if (isSubmit) {
        isSubmitted.value = true;
      }

      // Close the form screen immediately
      if (context != null && context.mounted && Navigator.canPop(context)) {
        Navigator.pop(context, true);
      } else {
        Get.back(result: true);
      }

      // Refresh TyreJobSheet list
      if (Get.isRegistered<TyreJobSheetController>()) {
        Get.find<TyreJobSheetController>().refreshList();
      }

      // Show success notification after closing the form
      Get.snackbar(
        'Success',
        successMsg,
        backgroundColor: const Color(0xFF16A34A),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 3),
      );

      return true;
    } catch (e) {
      showCommonDialog(title: 'Error', message: e.toString(), isError: true);
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  static num _toNum(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value;
    return num.tryParse(value.toString()) ?? 0;
  }
}
