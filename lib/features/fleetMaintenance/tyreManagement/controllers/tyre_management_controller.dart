import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/utils/formatting_utils.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/utils/local_storage/storage_helper.dart';
import '../models/vehicle_details_model.dart';
import '../repositories/tyre_management_repository.dart';

class TyreSlot {
  final TyrePosition position;
  final CurrentTyre? currentTyre;

  TyreSlot({required this.position, this.currentTyre});

  bool get isEmpty => currentTyre == null;

  String get slotKey {
    final id = position.wheelPositionId;
    if (id != null && id.isNotEmpty) return id;
    final wId = position.wheelPosition?.id;
    if (wId != null && wId.isNotEmpty) return wId;
    return position.wheelPosition?.codeValue ?? '';
  }
}

class AxleInfo {
  final int axleNumber;
  final List<TyreSlot> leftTyres;
  final List<TyreSlot> rightTyres;
  final String label;

  AxleInfo({
    required this.axleNumber,
    required this.leftTyres,
    required this.rightTyres,
    required this.label,
  });
}

class TyreManagementController extends GetxController {
  final TyreManagementRepository _repository;

  TyreManagementController({TyreManagementRepository? repository})
      : _repository = repository ?? (Get.isRegistered<TyreManagementRepository>() ? Get.find<TyreManagementRepository>() : TyreManagementRepository());

  final RxString selectedVehicleId = ''.obs;
  final RxMap<String, dynamic> selectedVehicleData = <String, dynamic>{}.obs;

  final RxString selectedLocationId = ''.obs;
  final RxMap<String, dynamic> selectedLocationData = <String, dynamic>{}.obs;

  final RxString selectedStoreId = ''.obs;
  final RxMap<String, dynamic> selectedStoreData = <String, dynamic>{}.obs;

  final RxString managementMode = 'Issue'.obs; // 'Issue' or 'Receipt'
  final RxBool isLoading = false.obs;
  final Rx<VehicleDetails?> vehicleDetails = Rx<VehicleDetails?>(null);
  final RxList<Map<String, dynamic>> configuredPositions = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> wheelPositionMaster = <Map<String, dynamic>>[].obs;

  // Cached state for axles & stepneys to prevent re-computation on every UI rebuild
  final RxList<AxleInfo> _cachedAxles = <AxleInfo>[].obs;
  final RxList<TyreSlot> _cachedStepneys = <TyreSlot>[].obs;

  List<AxleInfo> get groupedTyres => _cachedAxles;
  List<TyreSlot> get stepneyTyres => _cachedStepneys;

  // Multi-selection for issuance/receipt
  final RxList<TyreSlot> selectedSlots = <TyreSlot>[].obs;
  final RxMap<String, Map<String, dynamic>> selectedTyresData = <String, Map<String, dynamic>>{}.obs; // slotKey -> TyreData

  // For popups
  final RxString defaultInventoryStatusId = ''.obs;
  final RxMap<String, dynamic> defaultInventoryStatusData = <String, dynamic>{}.obs;
  final Rx<DateTime> receiptDate = DateTime.now().obs;
  final Rx<DateTime> issueDate = DateTime.now().obs;
  final TextEditingController issueDateTextController = TextEditingController();
  final TextEditingController receiptDateTextController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    _loadDefaultLocation();
    fetchWheelPositionMaster();
    fetchDefaultInventoryStatus();
    issueDateTextController.text = FormattingUtils.formatDateTime(DateTime.now());
    receiptDateTextController.text = FormattingUtils.formatDateTime(DateTime.now());
  }

  Future<void> fetchDefaultInventoryStatus() async {
    try {
      final usedStatus = await _repository.fetchDefaultInventoryStatus();
      if (usedStatus != null) {
        defaultInventoryStatusId.value = usedStatus['id'] ?? '';
        defaultInventoryStatusData.value = usedStatus;

        selectedTyresData.forEach((key, tyreData) {
          if (tyreData.containsKey('inventoryStatusId') && (tyreData['inventoryStatusId'] == null || tyreData['inventoryStatusId'].toString().isEmpty)) {
            tyreData['inventoryStatusId'] = defaultInventoryStatusId.value;
            tyreData['inventoryStatusData'] = Map<String, dynamic>.from(defaultInventoryStatusData);
          }
        });
        selectedTyresData.refresh();
      }
    } catch (e) {
      debugPrint("Error auto-fetching default inventory status: $e");
    }
  }

  Future<void> fetchWheelPositionMaster() async {
    try {
      final positions = await _repository.fetchWheelPositionMaster();
      wheelPositionMaster.assignAll(positions);
    } catch (e) {
      debugPrint("Error fetching wheel positions: $e");
    }
  }

  Future<void> _loadDefaultLocation() async {
    final branchId = await StorageHelper.getSelectedBranchId();
    final branchName = await StorageHelper.getSelectedBranch();
    if (branchId != null) {
      selectedLocationId.value = branchId;
      selectedLocationData.value = {
        "id": branchId,
        "nameCode": branchName ?? "Default Branch"
      };
    }
  }

  void setManagementMode(String mode) {
    managementMode.value = mode;
    selectedSlots.clear();
    selectedTyresData.clear();
  }

  void onVehicleChanged(String? value) {
    selectedVehicleId.value = value ?? '';
    selectedSlots.clear();
    selectedTyresData.clear();

    if (selectedVehicleId.value.isNotEmpty) {
      fetchVehicleDetails(selectedVehicleId.value);
    } else {
      selectedVehicleData.clear();
      vehicleDetails.value = null;
      configuredPositions.clear();
      _cachedAxles.clear();
      _cachedStepneys.clear();
    }
  }

  void onLocationChanged(String? value) {
    selectedLocationId.value = value ?? '';
    if (selectedLocationId.value.isEmpty) {
      selectedLocationData.clear();
    }
    selectedStoreId.value = '';
    selectedStoreData.clear();
    selectedSlots.clear();
    selectedTyresData.clear();
  }

  void onStoreChanged(String? value) {
    selectedStoreId.value = value ?? '';
    if (selectedStoreId.value.isEmpty) {
      selectedStoreData.clear();
    }
    selectedSlots.clear();
    selectedTyresData.clear();
  }

  void onVehicleOptionSelected(dynamic option) {
    if (option != null && option is Map) {
      selectedVehicleData.value = Map<String, dynamic>.from(option);
    } else {
      selectedVehicleData.clear();
    }
  }

  void onLocationOptionSelected(dynamic option) {
    if (option != null && option is Map) {
      selectedLocationData.value = Map<String, dynamic>.from(option);
    } else {
      selectedLocationData.clear();
    }
  }

  void onStoreOptionSelected(dynamic option) {
    if (option != null && option is Map) {
      selectedStoreData.value = Map<String, dynamic>.from(option);
    } else {
      selectedStoreData.clear();
    }
  }

  Future<void> fetchVehicleDetails(String vehicleId) async {
    isLoading.value = true;
    try {
      final vehicleResponse = await _repository.fetchVehicleDetails(vehicleId);

      if (vehicleResponse != null && vehicleResponse.status == 'success') {
        vehicleDetails.value = vehicleResponse.data?.data;
        await _fetchTyreModelConfigure();
      } else {
        SnackbarHelper.clearAll();
        SnackbarHelper.showError(vehicleResponse?.message ?? 'Failed to load vehicle details');
        vehicleDetails.value = null;
        configuredPositions.clear();
        _cachedAxles.clear();
        _cachedStepneys.clear();
      }
    } catch (e) {
      SnackbarHelper.clearAll();
      SnackbarHelper.showError('An error occurred: $e');
      vehicleDetails.value = null;
      configuredPositions.clear();
      _cachedAxles.clear();
      _cachedStepneys.clear();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _fetchTyreModelConfigure() async {
    configuredPositions.clear();
    final details = vehicleDetails.value;
    if (details == null) {
      _recomputeAxlesAndStepneys();
      return;
    }

    final String modelId = details.model?.id ?? '';
    final int tyresWithoutStephne = details.model?.noOfTyresWithoutStephne ?? details.noOfTyresWithoutStepney ?? 0;

    if (modelId.isEmpty) {
      debugPrint("No modelId found on vehicleDetails");
      _recomputeAxlesAndStepneys();
      return;
    }

    try {
      final positions = await _repository.fetchTyreModelConfigure(
        modelId: modelId,
        tyresWithoutStephne: tyresWithoutStephne,
      );
      configuredPositions.assignAll(positions);
    } catch (e) {
      debugPrint("Error fetching tyre model configuration: $e");
    } finally {
      _recomputeAxlesAndStepneys();
    }
  }

  void _recomputeAxlesAndStepneys() {
    _cachedAxles.assignAll(_computeGroupedTyres());
    _cachedStepneys.assignAll(_computeStepneyTyres());
  }

  List<AxleInfo> _computeGroupedTyres() {
    if (vehicleDetails.value == null) {
      return [];
    }

    final List<AxleInfo> axlesList = [];
    final currentTyres = vehicleDetails.value?.currentTyres ?? [];

    List<Map<String, dynamic>> positionsToGroup = [];

    if (configuredPositions.isNotEmpty) {
      for (var detail in configuredPositions) {
        final wheelPos = detail['wheelPosition'] as Map<String, dynamic>?;
        final wheelPosId = detail['wheelPositionId']?.toString() ?? wheelPos?['id']?.toString() ?? '';
        final codeValue = wheelPos?['codeValue']?.toString() ?? '';
        if (codeValue.isNotEmpty) {
          positionsToGroup.add({
            'id': wheelPosId,
            'codeValue': codeValue,
          });
        }
      }
    } else if (currentTyres.isNotEmpty) {
      // Fallback: build positions from currentTyres (excluding stepneys)
      for (var ct in currentTyres) {
        if (ct.stepney == true) continue;
        final code = ct.wheelPosition?.codeValue ?? '';
        if (code.isNotEmpty) {
          positionsToGroup.add({
            'id': ct.wheelPositionId ?? ct.wheelPosition?.id ?? '',
            'codeValue': code,
          });
        }
      }
    }

    if (positionsToGroup.isEmpty) return [];

    // Group positions by axle key (e.g. "S1", "S2", "D1", "D2", "D3", "T1", "T2")
    final Map<String, List<Map<String, dynamic>>> axleMap = {};

    for (var pos in positionsToGroup) {
      final String code = pos['codeValue']?.toString().trim() ?? '';
      if (code.isEmpty || code.toLowerCase().contains('stepney')) continue;

      final String axleKey = _extractAxleKey(code);
      axleMap.putIfAbsent(axleKey, () => []).add(pos);
    }

    // Sort axle keys according to rules: Steer ('S') -> Drive ('D') -> Trailer ('T') -> Other
    final sortedAxleKeys = axleMap.keys.toList()..sort((a, b) => _compareAxleKeys(a, b));

    int axleIndex = 1;
    for (var key in sortedAxleKeys) {
      final positionsInAxle = axleMap[key]!;
      final List<TyreSlot> leftSlots = [];
      final List<TyreSlot> rightSlots = [];

      for (var pos in positionsInAxle) {
        final code = pos['codeValue']?.toString().trim() ?? '';
        final posIdFromConfig = pos['id']?.toString() ?? '';

        final matchingTyre = currentTyres.firstWhereOrNull(
          (data) => data.wheelPosition?.codeValue?.trim().toLowerCase() == code.toLowerCase(),
        );

        String positionId = matchingTyre?.wheelPositionId ?? matchingTyre?.wheelPosition?.id ?? posIdFromConfig;
        if (positionId.isEmpty) {
          final masterPos = wheelPositionMaster.firstWhereOrNull(
            (wheelPosition) => wheelPosition['codeValue']?.toString().trim().toLowerCase() == code.toLowerCase(),
          );
          positionId = masterPos?['id']?.toString() ?? '';
        }
        if (positionId.isEmpty) {
          positionId = code;
        }

        final slot = TyreSlot(
          position: TyrePosition(
            wheelPositionId: positionId,
            wheelPosition: WheelPosition(id: positionId, codeValue: code),
          ),
          currentTyre: matchingTyre,
        );

        if (_isLeftSide(code)) {
          leftSlots.add(slot);
        } else {
          rightSlots.add(slot);
        }
      }

      // Sort Left slots: Outer ('O') before Inner ('I')
      leftSlots.sort((slotA, slotB) {
        final aCode = slotA.position.wheelPosition?.codeValue?.toUpperCase() ?? '';
        final bCode = slotB.position.wheelPosition?.codeValue?.toUpperCase() ?? '';
        if (aCode.endsWith('O') && bCode.endsWith('I')) return -1;
        return 1;
      });

      // Sort Right slots: Inner ('I') before Outer ('O')
      rightSlots.sort((slotA, slotB) {
        final aCode = slotA.position.wheelPosition?.codeValue?.toUpperCase() ?? '';
        final bCode = slotB.position.wheelPosition?.codeValue?.toUpperCase() ?? '';
        if (aCode.endsWith('I') && bCode.endsWith('O')) return -1;
        return 1;
      });

      final String label = _formatAxleLabel(key);

      axlesList.add(AxleInfo(
        axleNumber: axleIndex++,
        leftTyres: leftSlots,
        rightTyres: rightSlots,
        label: label,
      ));
    }

    return axlesList;
  }

  String _extractAxleKey(String code) {
    final upper = code.trim().toUpperCase();
    final match = RegExp(r'^([A-Z]+\d+)').firstMatch(upper);
    if (match != null) {
      return match.group(1)!;
    }
    final lettersMatch = RegExp(r'^([A-Z]+)').firstMatch(upper);
    return lettersMatch?.group(1) ?? upper;
  }

  int _getPrefixWeight(String key) {
    final upper = key.toUpperCase();
    if (upper.startsWith('S')) return 1;
    if (upper.startsWith('D')) return 2;
    if (upper.startsWith('T')) return 3;
    return 4;
  }

  int _extractNumber(String key) {
    final match = RegExp(r'\d+').firstMatch(key);
    if (match != null) {
      return int.tryParse(match.group(0)!) ?? 0;
    }
    return 0;
  }

  int _compareAxleKeys(String keyA, String keyB) {
    final weightA = _getPrefixWeight(keyA);
    final weightB = _getPrefixWeight(keyB);

    if (weightA != weightB) {
      return weightA.compareTo(weightB);
    }

    final numA = _extractNumber(keyA);
    final numB = _extractNumber(keyB);
    return numA.compareTo(numB);
  }

  bool _isLeftSide(String code) {
    final upper = code.trim().toUpperCase();
    if (upper.contains('L') && !upper.contains('R')) return true;
    if (!upper.contains('L') && upper.contains('R')) return false;
    if (upper.contains('L') && upper.contains('R')) {
      return upper.indexOf('L') < upper.indexOf('R');
    }
    return true;
  }

  String _formatAxleLabel(String key) {
    final upper = key.toUpperCase();
    final numVal = _extractNumber(key);
    final numStr = numVal > 0 ? ' $numVal' : '';
    if (upper.startsWith('S')) {
      return 'steer_axle'.trParams({'num': numStr});
    } else if (upper.startsWith('D')) {
      return 'drive_axle'.trParams({'num': numStr});
    } else if (upper.startsWith('T')) {
      return 'trailer_axle'.trParams({'num': numStr});
    } else {
      return 'generic_axle'.trParams({'key': key});
    }
  }

  List<TyreSlot> _computeStepneyTyres() {
    if (vehicleDetails.value == null) return [];

    final currentTyres = vehicleDetails.value?.currentTyres ?? [];
    final List<TyreSlot> stepneys = [];
    final int totalStepneyCount = vehicleDetails.value?.model?.noOfStephne ?? vehicleDetails.value?.noOfStepney ?? 0;

    final stepneyCurrentTyres = currentTyres.where((t) => t.stepney == true).toList();
    final Set<String> assignedTyreIds = {};

    for (int i = 1; i <= totalStepneyCount; i++) {
      final String code = 'Stepney $i';

      // 1. Try exact codeValue match among unassigned tyres
      CurrentTyre? matchingTyre = stepneyCurrentTyres.firstWhereOrNull(
        (data) {
          final id = data.id ?? '';
          final codeMatch = data.wheelPosition?.codeValue?.trim().toLowerCase() == code.trim().toLowerCase();
          return codeMatch && (id.isEmpty || !assignedTyreIds.contains(id));
        },
      );

      // 2. Fallback: if no exact code match, pick next available unassigned stepney tyre
      matchingTyre ??= stepneyCurrentTyres.firstWhereOrNull(
        (data) {
          final id = data.id ?? '';
          return id.isEmpty || !assignedTyreIds.contains(id);
        },
      );

      if (matchingTyre != null && (matchingTyre.id?.isNotEmpty ?? false)) {
        assignedTyreIds.add(matchingTyre.id!);
      }

      String positionId = matchingTyre?.wheelPositionId ?? matchingTyre?.wheelPosition?.id ?? '';
      if (positionId.isEmpty || _isRawPositionCode(positionId)) {
        final masterPos = wheelPositionMaster.firstWhereOrNull(
          (wheelPosition) => wheelPosition['codeValue']?.toString().trim().toLowerCase() == code.trim().toLowerCase(),
        );
        positionId = masterPos?['id']?.toString() ?? '';
      }

      stepneys.add(TyreSlot(
        position: TyrePosition(
          wheelPositionId: positionId,
          wheelPosition: WheelPosition(id: positionId, codeValue: code),
        ),
        currentTyre: matchingTyre,
      ));
    }

    return stepneys;
  }

  void toggleSelection(TyreSlot slot) {
    final mode = managementMode.value;

    if (mode == 'Issue' && !slot.isEmpty) {
      SnackbarHelper.clearAll();
      SnackbarHelper.showWarning('Switch to RECEIPT tab to remove this tyre.');
      return;
    }

    if (mode == 'Receipt' && slot.isEmpty) {
      SnackbarHelper.clearAll();
      SnackbarHelper.showWarning('Switch to ISSUE tab to install a tyre here.');
      return;
    }

    final key = slot.slotKey;
    final index = selectedSlots.indexWhere((selected) => selected.slotKey == key);

    if (index != -1) {
      selectedSlots.removeAt(index);
      selectedTyresData.remove(key);
    } else {
      selectedSlots.add(slot);
      if (key.isNotEmpty) {
        if (mode == 'Issue') {
          selectedTyresData[key] = {
            'tyreId': '',
            'tyreNumber': '',
            'currentDepth': 0.0,
            'currentKms': 0.0,
          };
        } else {
          // Receipt mode: Initialize with current tyre data from slot
          selectedTyresData[key] = {
            'tyreId': slot.currentTyre?.id ?? '',
            'tyreNumber': slot.currentTyre?.tyreNumber ?? '',
            'currentDepth': slot.currentTyre?.currentDepth ?? 0.0,
            'currentKms': slot.currentTyre?.currentKms ?? 0.0,
            'inventoryStatusId': defaultInventoryStatusId.value,
            'inventoryStatusData': Map<String, dynamic>.from(defaultInventoryStatusData),
          };
        }
      }
    }
  }

  void updateSelectedTyreData(String positionId, String key, dynamic value) {
    if (selectedTyresData.containsKey(positionId)) {
      selectedTyresData[positionId]![key] = value;
      selectedTyresData.refresh();
    }
  }

  void selectTyreForPosition(String positionId, dynamic option) {
    if (!selectedTyresData.containsKey(positionId)) return;

    if (option != null && option is Map) {
      final Map<String, dynamic> optMap = Map<String, dynamic>.from(option);
      selectedTyresData[positionId]!['inventorySerialId'] = optMap['id'];
      selectedTyresData[positionId]!['selectedOptionData'] = optMap;
      selectedTyresData[positionId]!['tyreId'] = optMap['id'];
      selectedTyresData[positionId]!['currentDepth'] = (optMap['currentDepth'] as num?)?.toDouble() ?? 0.0;
      selectedTyresData[positionId]!['tyreNumber'] = optMap['tyreNumber'];
    } else {
      selectedTyresData[positionId]!['inventorySerialId'] = null;
      selectedTyresData[positionId]!['selectedOptionData'] = null;
      selectedTyresData[positionId]!['tyreId'] = null;
      selectedTyresData[positionId]!['currentDepth'] = 0.0;
      selectedTyresData[positionId]!['tyreNumber'] = null;
    }
    selectedTyresData.refresh();
  }

  bool validateSelections() {
    if (selectedLocationId.value.isEmpty) {
      SnackbarHelper.clearAll();
      SnackbarHelper.showWarning('Please select location before issuing tyres.');
      return false;
    }
    if (selectedStoreId.value.isEmpty) {
      SnackbarHelper.clearAll();
      SnackbarHelper.showWarning('Please select store before issuing tyres.');
      return false;
    }
    if (selectedSlots.isEmpty) return false;
    for (var slot in selectedSlots) {
      final key = slot.slotKey;
      final data = selectedTyresData[key];
      if (data == null || data['tyreId'] == null || data['tyreId'].toString().isEmpty) {
        SnackbarHelper.clearAll();
        SnackbarHelper.showWarning('Please select a tyre for position: ${slot.position.wheelPosition?.codeValue}');
        return false;
      }
    }

    final tyreIds = selectedTyresData.values
        .map((tyre) => tyre['tyreId']?.toString())
        .where((id) => id != null && id.isNotEmpty)
        .toList();
    if (tyreIds.length != tyreIds.toSet().length) {
      SnackbarHelper.clearAll();
      SnackbarHelper.showWarning('The same tyre serial cannot be issued to multiple positions.');
      return false;
    }
    return true;
  }

  bool validateReceiptSelections() {
    if (selectedLocationId.value.isEmpty) {
      SnackbarHelper.clearAll();
      SnackbarHelper.showWarning('Please select location before receipting tyres.');
      return false;
    }
    if (selectedStoreId.value.isEmpty) {
      SnackbarHelper.clearAll();
      SnackbarHelper.showWarning('Please select store before receipting tyres.');
      return false;
    }
    if (selectedSlots.isEmpty) {
      SnackbarHelper.clearAll();
      SnackbarHelper.showWarning('No tyre slots selected for receipt.');
      return false;
    }
    for (var slot in selectedSlots) {
      final key = slot.slotKey;
      final data = selectedTyresData[key];
      final statusId = data?['inventoryStatusId']?.toString() ?? defaultInventoryStatusId.value;
      if (statusId.isEmpty) {
        SnackbarHelper.clearAll();
        SnackbarHelper.showWarning('Please select inventory status for position: ${slot.position.wheelPosition?.codeValue}');
        return false;
      }
      final depth = (data?['currentDepth'] as num?)?.toDouble();
      if (depth == null || depth < 0) {
        SnackbarHelper.clearAll();
        SnackbarHelper.showWarning('Please enter a valid non-negative NSD depth for position: ${slot.position.wheelPosition?.codeValue}');
        return false;
      }
    }
    return true;
  }

  bool _isRawPositionCode(String str) {
    final clean = str.trim();
    if (clean.isEmpty) return false;
    return RegExp(r'^(S|D|T|STEPNEY)\s*\d*$', caseSensitive: false).hasMatch(clean);
  }

  String resolveWheelPositionPos(TyreSlot slot) {
    final posId = slot.position.wheelPosition?.id ?? '';
    final directPos = posId.isNotEmpty ? posId : (slot.position.wheelPositionId ?? '');
    if (directPos.isNotEmpty && !_isRawPositionCode(directPos)) {
      return directPos; // Valid UUID
    }
    final code = slot.position.wheelPosition?.codeValue?.trim().toLowerCase() ?? '';
    if (code.isNotEmpty) {
      final masterPos = wheelPositionMaster.firstWhereOrNull(
        (m) => m['codeValue']?.toString().trim().toLowerCase() == code,
      );
      if (masterPos != null && masterPos['id'] != null) {
        return masterPos['id'].toString();
      }
      final configPos = configuredPositions.firstWhereOrNull(
        (c) => (c['wheelPosition'] as Map?)?['codeValue']?.toString().trim().toLowerCase() == code,
      );
      if (configPos != null) {
        return configPos['wheelPositionId']?.toString() ?? (configPos['wheelPosition'] as Map?)?['id']?.toString() ?? '';
      }
    }
    if (_isRawPositionCode(directPos)) {
      return '';
    }
    return directPos;
  }

  Future<bool> issueMultipleTyres() async {
    isLoading.value = true;
    try {
      final List<Map<String, dynamic>> tyresPayload = selectedSlots.map((slot) {
        final key = slot.slotKey;
        final data = selectedTyresData[key];
        final code = slot.position.wheelPosition?.codeValue?.toLowerCase() ?? '';
        final resolvedPosId = resolveWheelPositionPos(slot);
        return {
          "tyreId": data?['tyreId'],
          "wheelPositionId": resolvedPosId,
          "stepney": code.contains('stepney'),
          "issueNsd": data?['currentDepth'] ?? 0
        };
      }).toList();

      final payload = {
        "vehicleId": vehicleDetails.value?.id,
        "locationId": selectedLocationId.value,
        "storeId": selectedStoreId.value,
        "issueDate": DateFormat('yyyy-MM-dd HH:mm:ss').format(issueDate.value),
        "vehicleCurrentKm": vehicleDetails.value?.totalKilometer ?? 0,
        "tyres": tyresPayload
      };

      final response = await _repository.issueMultipleTyres(payload);

      if (response != null && response['status'] == 'success') {
        SnackbarHelper.clearAll();
        SnackbarHelper.showSuccess('Tyres issued successfully');
        selectedSlots.clear();
        selectedTyresData.clear();
        fetchVehicleDetails(selectedVehicleId.value);
        return true;
      } else {
        String errMsg = 'Failed to issue tyres';
        if (response != null && response['message'] != null) {
          if (response['message'] is List) {
            errMsg = (response['message'] as List).join('\n');
          } else {
            errMsg = response['message'].toString();
          }
        }
        SnackbarHelper.clearAll();
        SnackbarHelper.showError(errMsg);
        return false;
      }
    } catch (e) {
      SnackbarHelper.clearAll();
      SnackbarHelper.showError('An error occurred: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> receiptMultipleTyres() async {
    if (!validateReceiptSelections()) return false;

    isLoading.value = true;
    try {
      final List<Map<String, dynamic>> tyresPayload = selectedSlots.map((slot) {
        final key = slot.slotKey;
        final data = selectedTyresData[key];
        return {
          "tyreId": data?['tyreId'],
          "currentDepth": data?['currentDepth'] ?? 0,
          "inventoryStatusId": data?['inventoryStatusId'] ?? defaultInventoryStatusId.value,
        };
      }).toList();

      final payload = {
        "vehicleId": vehicleDetails.value?.id,
        "locationId": selectedLocationId.value,
        "storeId": selectedStoreId.value,
        "receiptDate": DateFormat('yyyy-MM-dd HH:mm:ss').format(receiptDate.value),
        "vehicleCurrentKm": vehicleDetails.value?.totalKilometer ?? 0,
        "tyres": tyresPayload
      };

      final response = await _repository.receiptMultipleTyres(payload);

      if (response != null && response['status'] == 'success') {
        SnackbarHelper.clearAll();
        SnackbarHelper.showSuccess('Tyres receipted successfully');
        selectedSlots.clear();
        selectedTyresData.clear();
        fetchVehicleDetails(selectedVehicleId.value);
        return true;
      } else {
        String errMsg = 'Failed to receipt tyres';
        if (response != null && response['message'] != null) {
          if (response['message'] is List) {
            errMsg = (response['message'] as List).join('\n');
          } else {
            errMsg = response['message'].toString();
          }
        }
        SnackbarHelper.clearAll();
        SnackbarHelper.showError(errMsg);
        return false;
      }
    } catch (e) {
      SnackbarHelper.clearAll();
      SnackbarHelper.showError('An error occurred: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  void clearFilters() {
    selectedVehicleId.value = '';
    selectedVehicleData.clear();
    selectedLocationId.value = '';
    selectedLocationData.clear();
    selectedStoreId.value = '';
    selectedStoreData.clear();
    vehicleDetails.value = null;
    configuredPositions.clear();
    _cachedAxles.clear();
    _cachedStepneys.clear();
    selectedSlots.clear();
    selectedTyresData.clear();
    receiptDate.value = DateTime.now();
    issueDate.value = DateTime.now();
    issueDateTextController.text = FormattingUtils.formatDateTime(DateTime.now());
    receiptDateTextController.text = FormattingUtils.formatDateTime(DateTime.now());
    _loadDefaultLocation(); // Re-load branch after reset
  }

  @override
  void onClose() {
    issueDateTextController.dispose();
    receiptDateTextController.dispose();
    super.onClose();
  }
}
