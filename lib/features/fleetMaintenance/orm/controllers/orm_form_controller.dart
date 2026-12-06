import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/utils/camera/camera_service.dart';
import 'package:transportation/core/utils/local_storage/storage_helper.dart';
import 'package:transportation/core/utils/permissions/permission_handler.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import '../models/orm_models.dart';
import '../repositories/orm_repository.dart';
import 'orm_controller.dart';

export '../models/orm_models.dart' show FormPartItem;

class OrmFormController extends GetxController {
  final OrmRepository _repository = Get.isRegistered<OrmRepository>()
      ? Get.find<OrmRepository>()
      : Get.put(OrmRepository());

  final LayerLink locationLayerLink = LayerLink();
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
  final RxBool isSubmitting = false.obs;

  // Mode: edit or create
  final RxString ormId = ''.obs;
  bool get isEditMode => ormId.value.isNotEmpty;

  // Dropdown lists
  final RxList<Map<String, dynamic>> vehicles = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> supervisors = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> ormTypes = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> ormNatures = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> workGroups = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> workItems = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> cities = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> docTypes = <Map<String, dynamic>>[].obs;

  // Parts dropdown lists
  final RxList<Map<String, dynamic>> itemGroups = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> itemSubGroups =
      <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> itemsList = <Map<String, dynamic>>[].obs;

  final RxBool loadingSubGroups = false.obs;
  final RxBool loadingItems = false.obs;
  final RxBool isLoadingWorkItems = false.obs;

  // Location suggestions variables
  final RxList<Map<String, dynamic>> locationSuggestions =
      <Map<String, dynamic>>[].obs;
  final RxBool isLoadingLocations = false.obs;
  Timer? _locationDebounce;

  // Selected values
  final Rx<DateTime?> ormDate = Rx<DateTime?>(null);
  final TextEditingController ormDateCtrl = TextEditingController();
  final RxString selectedVehicleId = ''.obs;
  final RxString selectedTripSheetId = ''.obs;
  final RxString selectedDriverId = ''.obs;
  final RxString selectedSupervisorId = ''.obs;
  final RxString selectedSupervisorName = ''.obs;
  final RxString selectedBranchId = ''.obs;
  final RxString selectedOrmTypeId = ''.obs;
  final RxString selectedWorkGroupId = ''.obs;
  final RxString selectedWorkItemId = ''.obs;
  final RxString selectedNearestCityId = ''.obs;
  final RxString selectedOrmNatureId = ''.obs;
  final RxString selectedVehicleNumber = ''.obs;
  final RxString selectedTripId = ''.obs;
  final Rx<double?> selectedLat = Rx<double?>(null);
  final Rx<double?> selectedLng = Rx<double?>(null);
  final RxString supervisorRoleName = ''.obs;
  final RxBool isTripSheetRequired = true.obs;

  // Dynamic Parts input selections
  final RxString partSourceType = 'STORE'.obs; // 'STORE' or 'MARKET'
  final RxString partGroupId = '23628e71-77af-4e5c-8973-4e3561df61f3'.obs;
  final RxString selectedNearestCityName = ''.obs;
  final RxString partSubGroupId = ''.obs;
  final RxString partItemId = ''.obs;
  final RxString partSubGroupLabel = ''.obs;
  final RxString partItemLabel = ''.obs;
  final RxString editingPartUid = ''.obs;
  final TextEditingController partQtyCtrl = TextEditingController(text: '1');
  final RxBool partOldPartsRequired = false.obs;

  // Store fields
  final RxString partLocationId = ''.obs;
  final RxString partLocationName = ''.obs;
  final RxString partStoreId = ''.obs;
  final RxString partStoreName = ''.obs;
  final RxString partStockStatusId = ''.obs;
  final RxString partStockStatusName = ''.obs;
  final RxString partInventoryStatusId = ''.obs;
  final RxString partInventoryStatusName = ''.obs;
  final TextEditingController partAvailableQtyCtrl =
      TextEditingController(text: '0');
  final RxBool isLoadingAvailableStock = false.obs;

  // Market fields
  final TextEditingController partUnitRateCtrl =
      TextEditingController(text: '0');
  final TextEditingController partTaxableAmountCtrl =
      TextEditingController(text: '0.00');
  final TextEditingController partGstPercentageCtrl =
      TextEditingController(text: '18');
  final TextEditingController partGstAmountCtrl =
      TextEditingController(text: '0.00');
  final TextEditingController partTotalAmountCtrl =
      TextEditingController(text: '0.00');

  // Auto-filled read-only fields controllers
  final TextEditingController tripsheetNoCtrl = TextEditingController();
  final TextEditingController tripNoCtrl = TextEditingController();
  final TextEditingController tripStatusCtrl = TextEditingController();
  final TextEditingController driverNameCtrl = TextEditingController();
  final TextEditingController nearestBranchCtrl = TextEditingController();
  final TextEditingController driverMobileCtrl = TextEditingController();
  final TextEditingController fleetTrafficCtrl = TextEditingController();
  final TextEditingController fleetSupervisorCtrl = TextEditingController();
  final TextEditingController gpsLocationCtrl = TextEditingController();

  // User input controllers
  final TextEditingController ormPlaceCtrl = TextEditingController();
  final TextEditingController approxAmountCtrl = TextEditingController();
  final TextEditingController approvedAmountCtrl = TextEditingController();
  final TextEditingController driverCommentsCtrl = TextEditingController();
  final TextEditingController fleetSupervisorRemarksCtrl =
      TextEditingController();
  final TextEditingController maintenanceSupervisorRemarksCtrl =
      TextEditingController();
  final TextEditingController remarksCtrl = TextEditingController();

  // --- Payment & Vendor Fields ---
  final RxBool paidByDriver = false.obs;
  final RxBool vendorRegistered = false.obs;
  final RxString selectedPaidToVendorId = ''.obs;
  final RxString selectedPaidToVendorName = ''.obs;
  final TextEditingController paidAmountCtrl = TextEditingController();

  // Unregistered Vendor fields (shown when Vendor Registered is false and Paid by Driver is false)
  final TextEditingController vendorNameCtrl = TextEditingController();
  final TextEditingController vendorAddressCtrl = TextEditingController();
  final TextEditingController vendorContactNoCtrl = TextEditingController();
  final TextEditingController vendorEmailCtrl = TextEditingController();
  final RxnString vendorContactNoError = RxnString();
  final RxnString vendorEmailError = RxnString();
  final RxnString paidAmountError = RxnString();

  static final RegExp _mobile10DigitRegex = RegExp(r'^\d{10}$');
  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  void validateVendorContactNo(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      vendorContactNoError.value = null;
    } else if (!_mobile10DigitRegex.hasMatch(trimmed)) {
      vendorContactNoError.value = 'Must be 10 digits';
    } else {
      vendorContactNoError.value = null;
    }
  }

  void validatePaidAmount(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      paidAmountError.value = 'Amount paid is required';
    } else {
      paidAmountError.value = null;
    }
  }

  void validateVendorEmail(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      vendorEmailError.value = null;
    } else if (!_emailRegex.hasMatch(trimmed)) {
      vendorEmailError.value = 'Invalid email (e.g. joye@gmail.com)';
    } else {
      vendorEmailError.value = null;
    }
  }

  // Attachments State & Controllers
  final RxString selectedDocTypeId = ''.obs;
  final TextEditingController docNoCtrl = TextEditingController();
  final TextEditingController docDescCtrl = TextEditingController();
  final RxList<Map<String, dynamic>> uploadedAttachments =
      <Map<String, dynamic>>[].obs;
  final RxList<File> documentFiles = <File>[].obs;
  final RxList<String> documentsToDelete = <String>[].obs;
  final RxnInt editingDocumentIndex = RxnInt();

  // Added Parts Table List
  final RxList<FormPartItem> addedParts = <FormPartItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    ever<DateTime?>(ormDate, (dt) {
      ormDateCtrl.text =
          dt == null ? '' : DateFormat('dd-MMM-yyyy hh:mm a').format(dt);
    });
    final args = Get.arguments;
    if (args is String && args.isNotEmpty) {
      ormId.value = args;
    } else if (args is Map) {
      ormId.value = args['id']?.toString() ?? args['ormId']?.toString() ?? '';
    }
    _initForm();
  }

  void setPaidByDriver(bool value) {
    paidByDriver.value = value;
    if (value) {
      vendorRegistered.value = false;
      selectedPaidToVendorId.value = '';
      selectedPaidToVendorName.value = '';
      vendorNameCtrl.clear();
      vendorAddressCtrl.clear();
      vendorContactNoCtrl.clear();
      vendorEmailCtrl.clear();
      vendorContactNoError.value = null;
      vendorEmailError.value = null;
    }
  }

  void setVendorRegistered(bool value) {
    vendorRegistered.value = value;
    if (!value) {
      selectedPaidToVendorId.value = '';
      selectedPaidToVendorName.value = '';
    } else {
      vendorNameCtrl.clear();
      vendorAddressCtrl.clear();
      vendorContactNoCtrl.clear();
      vendorEmailCtrl.clear();
      vendorContactNoError.value = null;
      vendorEmailError.value = null;
    }
  }

  Future<void> _fetchSingleVendor(String vendorId) async {
    if (vendorId.isEmpty) return;
    try {
      final vendorName = await _repository.fetchVendorNameById(vendorId);
      if (vendorName != null && vendorName.isNotEmpty) {
        selectedPaidToVendorName.value = vendorName;
      }
    } catch (_) {}
  }

  Future<void> _initForm() async {
    isLoading.value = true;
    try {
      final branchId = await StorageHelper.getSelectedBranchId();
      selectedBranchId.value = branchId ?? '';

      String? itemGroupParamVal;
      String? supervisorRoleParamVal;

      // 0. Fetch ORM-TripSheet-Required Process Level Setting
      try {
        final requiredSetting =
            await _repository.fetchTripSheetRequiredSetting();
        if (requiredSetting != null) {
          isTripSheetRequired.value = requiredSetting;
        }
      } catch (e) {
        debugPrint('Error fetching ORM-TripSheet-Required process level: $e');
      }

      // 1. Fetch Process Levels
      try {
        final plList = await _repository.fetchProcessLevels(const [
          'Fleet-Maintenance-Item-Group',
          'ItemGroup-Fleet Maintenance',
          'Fleet-Maintenance-Supervisor-Role',
        ]);
        for (final item in plList) {
          if (item['parameterName'] == 'Fleet-Maintenance-Item-Group' ||
              item['parameterName'] == 'ItemGroup-Fleet Maintenance') {
            itemGroupParamVal = item['parameterValue']?.toString();
          } else if (item['parameterName'] ==
              'Fleet-Maintenance-Supervisor-Role') {
            supervisorRoleParamVal = item['parameterValue']?.toString();
          }
        }
      } catch (e) {
        debugPrint('Error fetching process levels: $e');
      }

      if (itemGroupParamVal == null || itemGroupParamVal.isEmpty) {
        itemGroupParamVal = 'Fleet Maintenance';
      }

      if (supervisorRoleParamVal != null && supervisorRoleParamVal.isNotEmpty) {
        supervisorRoleName.value = supervisorRoleParamVal;
      }

      // 2. Fetch Item Group by name value
      String? fetchedItemGroupId;
      if (itemGroupParamVal.isNotEmpty) {
        try {
          fetchedItemGroupId =
              await _repository.fetchItemGroupIdByName(itemGroupParamVal);
          if (fetchedItemGroupId != null) {
            partGroupId.value = fetchedItemGroupId;
          }
        } catch (e) {
          debugPrint('Error fetching filtered item group: $e');
        }
      }

      // 3. Concurrently fetch all dependencies
      await Future.wait([
        _fetchVehicles(),
        _fetchSupervisors(roleName: supervisorRoleName.value),
        _fetchOrmTypes(),
        _fetchOrmNatures(),
        _fetchWorkGroups(),
        _fetchCities(),
        _fetchDocTypes(),
        _fetchItemGroups(),
        _fetchItemSubGroupsInitially(fetchedItemGroupId),
      ]);

      if (isEditMode) {
        await _fetchAndPopulate(ormId.value);
      }
    } catch (e) {
      debugPrint('OrmFormController init error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _fetchVehicles() async {
    try {
      vehicles.value = await _repository.fetchVehicles();
    } catch (_) {}
  }

  Future<void> _fetchSupervisors({String? roleName}) async {
    try {
      final activeBranchId = await StorageHelper.getSelectedBranchId() ?? '';
      final rName = roleName ?? supervisorRoleName.value;
      supervisors.value = await _repository.fetchSupervisors(
        branchId: activeBranchId,
        roleName: rName,
      );
    } catch (e) {
      debugPrint('Error fetching supervisors: $e');
    }
  }

  Future<void> _fetchOrmTypes() async {
    try {
      ormTypes.value = await _repository.fetchGeneralCodes('ORMType');
    } catch (_) {}
  }

  Future<void> _fetchOrmNatures() async {
    try {
      ormNatures.value = await _repository.fetchGeneralCodes('ORMNature');
    } catch (_) {}
  }

  Future<void> _fetchWorkGroups() async {
    try {
      workGroups.value = await _repository.fetchWorkGroups();
    } catch (_) {}
  }

  Future<void> fetchWorkItemsForGroup(String workGroupId) async {
    if (workGroupId.isEmpty) {
      workItems.clear();
      return;
    }
    isLoadingWorkItems.value = true;
    try {
      workItems.value = await _repository.fetchWorkItemsForGroup(workGroupId);
    } catch (e) {
      debugPrint('Error fetching work items: $e');
    } finally {
      isLoadingWorkItems.value = false;
    }
  }

  void onWorkGroupSelected(String? workGroupId) {
    if (workGroupId == null || workGroupId.isEmpty) {
      selectedWorkGroupId.value = '';
      selectedWorkItemId.value = '';
      workItems.clear();
      return;
    }
    selectedWorkGroupId.value = workGroupId;
    selectedWorkItemId.value = '';
    workItems.clear();
    fetchWorkItemsForGroup(workGroupId);
  }

  void onCitySelected(String? cityId) {
    if (cityId == null || cityId.isEmpty) {
      selectedNearestCityId.value = '';
      selectedNearestCityName.value = '';
      nearestBranchCtrl.text = '';
      return;
    }
    selectedNearestCityId.value = cityId;

    final city = cities.firstWhere(
      (element) => element['id']?.toString() == cityId,
      orElse: () => <String, dynamic>{},
    );

    if (city.isNotEmpty) {
      selectedNearestCityName.value =
          city['name']?.toString() ?? city['cityName']?.toString() ?? '';
      final clientCities = city['clientWiseCity'];
      if (clientCities is List && clientCities.isNotEmpty) {
        final hub = clientCities.first['hub'];
        if (hub is Map) {
          nearestBranchCtrl.text = hub['nameCode']?.toString() ??
              hub['branchName']?.toString() ??
              '';
          return;
        }
      }
    }
    nearestBranchCtrl.text = '';
  }

  Future<void> _fetchCities() async {
    try {
      cities.value = await _repository.fetchCities();
    } catch (_) {}
  }

  Future<void> _fetchDocTypes() async {
    try {
      docTypes.value = await _repository.fetchDocTypes();
    } catch (e) {
      debugPrint('Error fetching doc types: $e');
    }
  }

  Future<void> _fetchItemGroups() async {
    try {
      itemGroups.value = await _repository.fetchItemGroups();
    } catch (_) {}
  }

  Future<void> _fetchItemSubGroupsInitially(String? itemGroupId) async {
    if (itemGroupId == null || itemGroupId.isEmpty) return;
    try {
      itemSubGroups.value = await _repository.fetchItemSubGroups(itemGroupId);
    } catch (e) {
      debugPrint('Error fetching initial item sub groups: $e');
    }
  }

  Future<void> fetchSubGroups() async {
    if (partGroupId.value.isEmpty) {
      itemSubGroups.clear();
      return;
    }
    loadingSubGroups.value = true;
    try {
      itemSubGroups.value =
          await _repository.fetchItemSubGroups(partGroupId.value);
    } catch (_) {
    } finally {
      loadingSubGroups.value = false;
    }
  }

  Future<void> fetchItems() async {
    if (partSubGroupId.value.isEmpty) {
      itemsList.clear();
      return;
    }
    loadingItems.value = true;
    try {
      itemsList.value =
          await _repository.fetchItemsBySubGroup(partSubGroupId.value);
    } catch (_) {
    } finally {
      loadingItems.value = false;
    }
  }

  void onLocationQueryChanged(String query) {
    if (_locationDebounce?.isActive ?? false) _locationDebounce!.cancel();
    _locationDebounce = Timer(const Duration(milliseconds: 500), () async {
      final clean = query.trim();
      if (clean.length >= 2) {
        await fetchLocationSuggestions(clean);
      } else {
        locationSuggestions.clear();
      }
    });
  }

  Future<void> fetchLocationSuggestions(String query) async {
    isLoadingLocations.value = true;
    try {
      locationSuggestions.value =
          await _repository.fetchLocationSuggestions(query);
    } catch (e) {
      debugPrint('Location search error: $e');
    } finally {
      isLoadingLocations.value = false;
    }
  }

  void selectLocation(Map<String, dynamic> locationData) {
    final address = locationData['formattedAddress']?.toString() ?? '';
    ormPlaceCtrl.text = address;

    final locCoords = locationData['location'] ?? {};
    final lat = locCoords['lat'];
    final lng = locCoords['lng'];
    selectedLat.value = double.tryParse(lat?.toString() ?? '');
    selectedLng.value = double.tryParse(lng?.toString() ?? '');
    locationSuggestions.clear();
  }

  void recalculateMarketAmounts() {
    final qty = double.tryParse(partQtyCtrl.text.trim()) ?? 0.0;
    final unitRate = double.tryParse(partUnitRateCtrl.text.trim()) ?? 0.0;
    final gstPercent =
        double.tryParse(partGstPercentageCtrl.text.trim()) ?? 0.0;

    final taxable = qty * unitRate;
    final gstAmount = taxable * (gstPercent / 100.0);
    final total = taxable + gstAmount;

    partTaxableAmountCtrl.text = taxable.toStringAsFixed(2);
    partGstAmountCtrl.text = gstAmount.toStringAsFixed(2);
    partTotalAmountCtrl.text = total.toStringAsFixed(2);
  }

  Future<void> fetchAvailableStock() async {
    if (partItemId.value.isEmpty ||
        partLocationId.value.isEmpty ||
        partStoreId.value.isEmpty ||
        partStockStatusId.value.isEmpty ||
        partInventoryStatusId.value.isEmpty) {
      return;
    }
    isLoadingAvailableStock.value = true;
    try {
      final qty = await _repository.fetchAvailableStock(
        itemId: partItemId.value,
        locationId: partLocationId.value,
        storeId: partStoreId.value,
        stockStatusId: partStockStatusId.value,
        inventoryStatusId: partInventoryStatusId.value,
      );
      partAvailableQtyCtrl.text = qty.toString();
    } catch (e) {
      debugPrint('Error fetching available stock: $e');
      partAvailableQtyCtrl.text = '0';
    } finally {
      isLoadingAvailableStock.value = false;
    }
  }

  bool validatePartForm() {
    if (partSubGroupId.value.isEmpty) {
      Get.snackbar(
        'Required Field',
        'Item Sub Group is required.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
      );
      return false;
    }
    if (partItemId.value.isEmpty) {
      Get.snackbar(
        'Required Field',
        'Item Name is required.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
      );
      return false;
    }
    if (partSourceType.value == 'STORE') {
      if (partLocationId.value.isEmpty) {
        Get.snackbar(
          'Required Field',
          'Location is required.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red.shade50,
          colorText: Colors.red.shade900,
        );
        return false;
      }
      if (partStoreId.value.isEmpty) {
        Get.snackbar(
          'Required Field',
          'Store is required.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red.shade50,
          colorText: Colors.red.shade900,
        );
        return false;
      }
      if (partStockStatusId.value.isEmpty) {
        Get.snackbar(
          'Required Field',
          'Stock Status is required.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red.shade50,
          colorText: Colors.red.shade900,
        );
        return false;
      }
      if (partInventoryStatusId.value.isEmpty) {
        Get.snackbar(
          'Required Field',
          'Inventory Status is required.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red.shade50,
          colorText: Colors.red.shade900,
        );
        return false;
      }
    } else if (partSourceType.value == 'MARKET') {
      final rate = double.tryParse(partUnitRateCtrl.text.trim()) ?? 0.0;
      if (rate <= 0) {
        Get.snackbar(
          'Required Field',
          'Please enter a valid Unit Rate.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red.shade50,
          colorText: Colors.red.shade900,
        );
        return false;
      }
    }
    return true;
  }

  void addPartToTable() {
    if (partSubGroupId.value.isEmpty || partItemId.value.isEmpty) {
      showCommonDialog(
        title: 'Validation',
        message: 'Please select Sub Group and Item before adding.',
        isError: true,
      );
      return;
    }

    final isStore = partSourceType.value == 'STORE';
    if (isStore) {
      if (partLocationId.value.isEmpty) {
        showCommonDialog(
          title: 'Validation',
          message: 'Please select Location.',
          isError: true,
        );
        return;
      }
      if (partStoreId.value.isEmpty) {
        showCommonDialog(
          title: 'Validation',
          message: 'Please select Store.',
          isError: true,
        );
        return;
      }
      if (partStockStatusId.value.isEmpty) {
        showCommonDialog(
          title: 'Validation',
          message: 'Please select Stock Status.',
          isError: true,
        );
        return;
      }
      if (partInventoryStatusId.value.isEmpty) {
        showCommonDialog(
          title: 'Validation',
          message: 'Please select Inventory Status.',
          isError: true,
        );
        return;
      }
    } else {
      final unitRate = double.tryParse(partUnitRateCtrl.text.trim()) ?? 0.0;
      if (unitRate <= 0) {
        showCommonDialog(
          title: 'Validation',
          message: 'Please enter a valid Unit Rate.',
          isError: true,
        );
        return;
      }
    }

    final groupLabel = itemGroups
            .firstWhere(
              (e) => e['id'] == partGroupId.value,
              orElse: () => {},
            )['nameCode']
            ?.toString() ??
        '';

    final subGroupLabel = partSubGroupLabel.value.isNotEmpty
        ? partSubGroupLabel.value
        : itemSubGroups
                .firstWhere(
                  (e) => e['id'] == partSubGroupId.value,
                  orElse: () => {},
                )['nameCode']
                ?.toString() ??
            '';

    final itemLabel = partItemLabel.value.isNotEmpty
        ? partItemLabel.value
        : itemsList
                .firstWhere(
                  (e) => e['id'] == partItemId.value,
                  orElse: () => {},
                )['nameCode']
                ?.toString() ??
            '';

    final qty = int.tryParse(partQtyCtrl.text.trim()) ?? 1;
    final availQty = num.tryParse(partAvailableQtyCtrl.text.trim()) ?? 0;
    final unitRate = num.tryParse(partUnitRateCtrl.text.trim()) ?? 0;
    final taxable = num.tryParse(partTaxableAmountCtrl.text.trim()) ?? 0;
    final gstPct = num.tryParse(partGstPercentageCtrl.text.trim()) ?? 0;
    final gstAmt = num.tryParse(partGstAmountCtrl.text.trim()) ?? 0;
    final totalAmt = num.tryParse(partTotalAmountCtrl.text.trim()) ?? 0;

    final partItem = FormPartItem(
      itemGroupId: partGroupId.value,
      itemSubGroupId: partSubGroupId.value,
      itemId: partItemId.value,
      itemGroupLabel: groupLabel,
      itemSubGroupLabel: subGroupLabel,
      itemLabel: itemLabel,
      qty: qty,
      oldPartsRequired: partOldPartsRequired.value,
      sourceType: partSourceType.value,
      locationId: isStore ? partLocationId.value : null,
      locationName: isStore ? partLocationName.value : null,
      storeId: isStore ? partStoreId.value : null,
      storeName: isStore ? partStoreName.value : null,
      stockStatusId: isStore ? partStockStatusId.value : null,
      stockStatusName: isStore ? partStockStatusName.value : null,
      inventoryStatusId: isStore ? partInventoryStatusId.value : null,
      inventoryStatusName: isStore ? partInventoryStatusName.value : null,
      availableQty: isStore ? availQty : 0,
      issueQty: 0,
      unitRate: isStore ? 0 : unitRate,
      taxableAmount: isStore ? 0 : taxable,
      gstPercentage: isStore ? 0 : gstPct,
      gstAmount: isStore ? 0 : gstAmt,
      totalAmount: isStore ? 0 : totalAmt,
    );

    if (editingPartUid.value.isNotEmpty) {
      final index = addedParts.indexWhere((e) => e.uid == editingPartUid.value);
      if (index != -1) {
        addedParts[index] = partItem;
      } else {
        addedParts.add(partItem);
      }
      editingPartUid.value = '';
    } else {
      addedParts.add(partItem);
    }

    cancelEditPart();
  }

  void removePartFromTable(String uid) {
    if (editingPartUid.value == uid) {
      cancelEditPart();
    }
    addedParts.removeWhere((item) => item.uid == uid);
  }

  Future<void> editPartFromTable(String uid) async {
    final part = addedParts.firstWhereOrNull((e) => e.uid == uid);
    if (part == null) return;

    editingPartUid.value = uid;

    partSourceType.value = part.sourceType;
    partGroupId.value = part.itemGroupId;
    partSubGroupId.value = part.itemSubGroupId;
    partItemId.value = part.itemId;
    partQtyCtrl.text = part.qty.toString();
    partOldPartsRequired.value = part.oldPartsRequired;

    partSubGroupLabel.value = part.itemSubGroupLabel;
    partItemLabel.value = part.itemLabel;

    // Load store fields
    partLocationId.value = part.locationId ?? '';
    partLocationName.value = part.locationName ?? '';
    partStoreId.value = part.storeId ?? '';
    partStoreName.value = part.storeName ?? '';
    partStockStatusId.value = part.stockStatusId ?? '';
    partStockStatusName.value = part.stockStatusName ?? '';
    partInventoryStatusId.value = part.inventoryStatusId ?? '';
    partInventoryStatusName.value = part.inventoryStatusName ?? '';
    partAvailableQtyCtrl.text = part.availableQty.toString();

    // Load market fields
    partUnitRateCtrl.text = part.unitRate.toString();
    partTaxableAmountCtrl.text = part.taxableAmount.toString();
    partGstPercentageCtrl.text = part.gstPercentage.toString();
    partGstAmountCtrl.text = part.gstAmount.toString();
    partTotalAmountCtrl.text = part.totalAmount.toString();

    // Load dependent dropdown lists
    await fetchSubGroups();
    await fetchItems();

    partSubGroupId.value = part.itemSubGroupId;
    partItemId.value = part.itemId;
  }

  void cancelEditPart() {
    editingPartUid.value = '';
    partSourceType.value = 'STORE';
    partSubGroupId.value = '';
    partItemId.value = '';
    partSubGroupLabel.value = '';
    partItemLabel.value = '';
    partQtyCtrl.text = '1';
    partOldPartsRequired.value = false;

    // Reset Store fields
    partLocationId.value = '';
    partLocationName.value = '';
    partStoreId.value = '';
    partStoreName.value = '';
    partStockStatusId.value = '';
    partStockStatusName.value = '';
    partInventoryStatusId.value = '';
    partInventoryStatusName.value = '';
    partAvailableQtyCtrl.text = '0';

    // Reset Market fields
    partUnitRateCtrl.text = '0';
    partTaxableAmountCtrl.text = '0.00';
    partGstPercentageCtrl.text = '18';
    partGstAmountCtrl.text = '0.00';
    partTotalAmountCtrl.text = '0.00';
  }

  String _extractFleetSupervisorName(dynamic fs) {
    if (fs is Map) {
      return (fs['nameCode'] ?? fs['name'] ?? fs['fullName'] ?? '').toString();
    }
    if (fs is List) {
      if (fs.isNotEmpty && fs.first is Map) {
        return (fs.first['nameCode'] ??
                fs.first['name'] ??
                fs.first['fullName'] ??
                '')
            .toString();
      }
      return fs.toString();
    }
    return fs?.toString() ?? '';
  }

  void onVehicleSelected(String? selectionId) {
    if (selectionId == null || selectionId.isEmpty) {
      _clearTripSheetFields();
      return;
    }

    final item = vehicles.firstWhere(
      (element) => element['id']?.toString() == selectionId,
      orElse: () => <String, dynamic>{},
    );

    if (item.isNotEmpty) {
      if (isTripSheetRequired.value) {
        // Mode 1: TripSheet-based selection
        selectedTripSheetId.value = selectionId;
        final vehicleObj = item['vehicle'] ?? {};
        selectedVehicleId.value = vehicleObj['id']?.toString() ??
            item['vehicleId']?.toString() ??
            '';

        selectedVehicleNumber.value =
            vehicleObj['vehicleNumber']?.toString() ??
                item['vehicleNumber']?.toString() ??
                vehicleObj['vehicleNo']?.toString() ??
                item['vehicleNo']?.toString() ??
                '';

        tripsheetNoCtrl.text = item['tripSheetNumber']?.toString() ?? '';
        tripNoCtrl.text = '';
        tripStatusCtrl.text = '';

        selectedTripId.value = '';
        final trips = item['trips'] as List?;
        if (trips != null && trips.isNotEmpty) {
          final activeTrip = trips.firstWhere(
            (t) =>
                t['endDate'] == null ||
                t['endDate'] == 'null' ||
                t['endDate'] == '',
            orElse: () => null,
          );
          final targetTrip = activeTrip ?? trips.last;
          selectedTripId.value = targetTrip['id']?.toString() ?? '';
          tripNoCtrl.text = targetTrip['tripNumber']?.toString() ?? '';
          tripStatusCtrl.text =
              targetTrip['status']?['codeValue']?.toString() ??
                  item['status']?['codeValue']?.toString() ??
                  '';
        } else {
          tripStatusCtrl.text = item['status']?['codeValue']?.toString() ?? '';
        }
        if (selectedTripId.value.isEmpty) {
          selectedTripId.value = item['tripId']?.toString() ??
              item['activeTripId']?.toString() ??
              '';
        }

        final driverObj = item['driver'] ?? {};
        selectedDriverId.value = driverObj['id']?.toString() ?? '';
        driverNameCtrl.text = driverObj['nameCode']?.toString() ?? '';
        driverMobileCtrl.text = driverObj['mobile']?.toString() ?? '';

        final traffic = vehicleObj['fleetTraffic'] ?? {};
        fleetTrafficCtrl.text = traffic['fleetTrafficName']?.toString() ?? '';
        fleetSupervisorCtrl.text =
            _extractFleetSupervisorName(traffic['fleetSupervisor']);

        final gpsCoords = vehicleObj['gpsLastLocation']?.toString() ?? '';
        gpsLocationCtrl.text =
            gpsCoords.isNotEmpty ? gpsCoords : 'Auto-filled from Trip Sheet';
      } else {
        // Mode 2: Direct Vehicle search without TripSheet
        selectedTripSheetId.value = '';
        selectedVehicleId.value = item['id']?.toString() ?? selectionId;
        selectedVehicleNumber.value = item['vehicleNumber']?.toString() ?? '';

        tripsheetNoCtrl.text = '';
        tripNoCtrl.text = '';
        tripStatusCtrl.text = '';
        selectedTripId.value = '';

        selectedDriverId.value = item['currentDriverId']?.toString() ?? '';
        final driverName = item['currentDriverName']?.toString() ?? '';
        final driverCode = item['currentDriverCode']?.toString() ?? '';
        if (driverCode.isNotEmpty && driverName.isNotEmpty) {
          driverNameCtrl.text = '$driverCode - $driverName';
        } else {
          driverNameCtrl.text = driverName.isNotEmpty ? driverName : driverCode;
        }
        driverMobileCtrl.text = item['currentDriverMobile']?.toString() ?? '';

        final traffic = item['fleetTraffic'];
        if (traffic is Map) {
          fleetTrafficCtrl.text = traffic['fleetTrafficName']?.toString() ?? '';
        } else {
          fleetTrafficCtrl.text = traffic?.toString() ?? '';
        }

        fleetSupervisorCtrl.text =
            _extractFleetSupervisorName(item['fleetSupervisor']);

        final gpsCoords = item['gpsLastLocation']?.toString() ?? '';
        gpsLocationCtrl.text = gpsCoords.isNotEmpty ? gpsCoords : '';
      }
    } else {
      _clearTripSheetFields();
    }
  }

  void _clearTripSheetFields() {
    selectedTripSheetId.value = '';
    selectedVehicleId.value = '';
    selectedVehicleNumber.value = '';
    selectedTripId.value = '';
    selectedDriverId.value = '';
    tripsheetNoCtrl.text = '';
    tripNoCtrl.text = '';
    tripStatusCtrl.text = '';
    driverNameCtrl.text = '';
    driverMobileCtrl.text = '';
    gpsLocationCtrl.text = 'No Active Trip';
  }

  // Edit Mode population
  Future<void> _fetchAndPopulate(String id) async {
    try {
      final data = await _repository.fetchOrmDetails(id);
      if (data == null || data.isEmpty) return;

      final dateStr = data['ormDate']?.toString() ?? '';
      if (dateStr.isNotEmpty) {
        try {
          ormDate.value = DateTime.parse(dateStr.replaceFirst(' ', 'T'));
        } catch (_) {}
      }

      selectedVehicleId.value = data['vehicleId']?.toString() ?? '';
      selectedTripSheetId.value = data['tripSheetId']?.toString() ??
          data['tripsheetId']?.toString() ??
          data['tripSheet']?['id']?.toString() ??
          '';
      final tsId = selectedTripSheetId.value;
      final vNo = data['vehicle']?['vehicleNumber']?.toString() ??
          data['vehicleNumber']?.toString() ??
          '';
      selectedVehicleNumber.value = vNo;
      if (isTripSheetRequired.value && tsId.isEmpty) {
        selectedVehicleId.value = '';
        selectedVehicleNumber.value = '';
      }
      if (tsId.isNotEmpty && !vehicles.any((e) => e['id'] == tsId)) {
        vehicles.add({
          'id': tsId,
          'vehicle': {'id': selectedVehicleId.value, 'vehicleNumber': vNo},
          'trips': [],
        });
      } else if (selectedVehicleId.value.isNotEmpty &&
          !vehicles.any((e) => e['id'] == selectedVehicleId.value)) {
        vehicles.add({
          'id': selectedVehicleId.value,
          'vehicleNumber': vNo,
        });
      }
      selectedDriverId.value = data['driverId']?.toString() ?? '';
      selectedSupervisorId.value =
          data['maintenanceSupervisorId']?.toString() ?? '';
      selectedSupervisorName.value =
          data['maintenanceSupervisorName']?.toString() ??
              data['maintenanceSupervisor']?['nameCode']?.toString() ??
              '';
      selectedOrmTypeId.value = data['ormTypeId']?.toString() ?? '';
      selectedWorkGroupId.value = data['workGroupId']?.toString() ?? '';
      selectedOrmNatureId.value = data['ormNatureId']?.toString() ?? '';
      selectedNearestCityId.value = data['nearestCityId']?.toString() ?? '';

      final nearestCity = data['nearestCity'];
      if (nearestCity is Map) {
        selectedNearestCityName.value = nearestCity['name']?.toString() ??
            nearestCity['cityName']?.toString() ??
            '';

        final exists = cities.any((e) => e['id'] == nearestCity['id']);
        if (!exists) {
          cities.add(Map<String, dynamic>.from(nearestCity));
        }

        final clientCities = nearestCity['clientWiseCity'];
        if (clientCities is List && clientCities.isNotEmpty) {
          final hub = clientCities.first['hub'];
          if (hub is Map) {
            nearestBranchCtrl.text = hub['nameCode']?.toString() ??
                hub['branchName']?.toString() ??
                '';
          }
        }
      }

      if (selectedWorkGroupId.value.isNotEmpty) {
        await fetchWorkItemsForGroup(selectedWorkGroupId.value);
      }
      selectedWorkItemId.value = data['workItemId']?.toString() ?? '';

      // Auto-filled fields
      tripsheetNoCtrl.text = data['tripsheetNo']?.toString() ?? '';
      tripNoCtrl.text = data['trip']?['tripNumber']?.toString() ?? '';
      tripStatusCtrl.text =
          data['trip']?['status']?['codeValue']?.toString() ??
              data['tripSheet']?['status']?['codeValue']?.toString() ??
              '';
      driverNameCtrl.text = data['driverName']?.toString() ?? '';
      final driverData = data['driver'] ?? {};
      driverMobileCtrl.text = driverData['mobile']?.toString() ?? '';

      // Fallback hierarchy for GPS Location population
      final gpsLoc = data['currentGPSLocation']?.toString() ??
          data['gpsLocation']?.toString() ??
          '';
      final latVal = data['lat'];
      final lngVal = data['lng'];
      final vehicleData = data['vehicle'] ?? {};
      final gpsLast = vehicleData['gpsLastLocation']?.toString() ?? '';

      if (gpsLoc.isNotEmpty) {
        gpsLocationCtrl.text = gpsLoc;
      } else if (latVal != null &&
          lngVal != null &&
          latVal != 0 &&
          lngVal != 0) {
        gpsLocationCtrl.text = 'Lat: $latVal, Lng: $lngVal';
      } else if (gpsLast.isNotEmpty) {
        gpsLocationCtrl.text = gpsLast;
      } else {
        gpsLocationCtrl.text = 'Auto-filled from Trip Sheet';
      }

      selectedVehicleNumber.value =
          vehicleData['vehicleNumber']?.toString() ?? vNo;
      selectedTripId.value = data['tripId']?.toString() ?? '';
      selectedLat.value = double.tryParse(data['lat']?.toString() ?? '');
      selectedLng.value = double.tryParse(data['lng']?.toString() ?? '');
      final traffic = vehicleData['fleetTraffic'] ?? {};
      fleetTrafficCtrl.text = traffic['fleetTrafficName']?.toString() ?? '';
      final fs = traffic['fleetSupervisor'] ?? data['fleetSupervisor'];
      fleetSupervisorCtrl.text = _extractFleetSupervisorName(fs);

      // User inputs
      ormPlaceCtrl.text = data['ormPlace']?.toString() ?? '';
      approxAmountCtrl.text = data['approxAmount']?.toString() ?? '';
      approvedAmountCtrl.text = data['approvedAmount']?.toString() ?? '';
      driverCommentsCtrl.text = data['driverComments']?.toString() ?? '';
      fleetSupervisorRemarksCtrl.text =
          data['fleetSupervisorRemarks']?.toString() ?? '';
      maintenanceSupervisorRemarksCtrl.text =
          data['maintenanceSupervisorRemarks']?.toString() ?? '';
      remarksCtrl.text = data['verificationRemarks']?.toString() ?? '';

      // Pre-populate Payment & Vendor Details
      if (data['paidByDriver'] != null) {
        paidByDriver.value = data['paidByDriver'] == true;
      }
      if (data['vendorRegistered'] != null) {
        vendorRegistered.value = data['vendorRegistered'] == true;
      } else if (data['paidToVendorId'] != null &&
          data['paidToVendorId'].toString().isNotEmpty) {
        vendorRegistered.value = true;
      } else if (data['vendorName'] != null &&
          data['vendorName'].toString().isNotEmpty) {
        vendorRegistered.value = false;
      }

      if (data['paidToVendorId'] != null) {
        selectedPaidToVendorId.value =
            data['paidToVendorId']?.toString() ?? '';
        selectedPaidToVendorName.value =
            data['paidToVendor']?['nameCode']?.toString() ??
                data['paidToVendor']?['vendorName']?.toString() ??
                data['vendor']?['nameCode']?.toString() ??
                '';
        if (selectedPaidToVendorName.value.isEmpty &&
            selectedPaidToVendorId.value.isNotEmpty) {
          _fetchSingleVendor(selectedPaidToVendorId.value);
        }
      }

      vendorNameCtrl.text = data['vendorName']?.toString() ?? '';
      vendorAddressCtrl.text = data['vendorAddress']?.toString() ?? '';
      vendorContactNoCtrl.text = data['vendorContactNo']?.toString() ?? '';
      vendorEmailCtrl.text = data['vendorEmail']?.toString() ?? '';
      if (data['paidAmount'] != null) {
        paidAmountCtrl.text = data['paidAmount']?.toString() ?? '';
      }

      // Pre-populate parts table
      final partsRaw = data['parts'];
      if (partsRaw is List && partsRaw.isNotEmpty) {
        addedParts.clear();
        for (final p in partsRaw) {
          if (p is! Map) continue;
          addedParts.add(FormPartItem.fromJson(Map<String, dynamic>.from(p)));
        }
      }

      // Pre-populate attachments
      final rawAttachments = data['attachments'];
      if (rawAttachments is List) {
        uploadedAttachments.clear();
        final groupedDocs = <String, Map<String, dynamic>>{};

        for (final att in rawAttachments) {
          if (att is! Map) continue;

          if (att.containsKey('files') && att['files'] is List) {
            uploadedAttachments.add(Map<String, dynamic>.from(att));
            continue;
          }

          final docType = att['documentType']?.toString() ?? '';
          final docNo = att['documentNumber']?.toString() ?? '';
          final desc = att['description']?.toString() ?? '';
          final id = att['id']?.toString() ?? '';

          final path = att['signedUrl']?.toString() ??
              att['attachmentUrl']?.toString() ??
              att['url']?.toString() ??
              att['path']?.toString() ??
              '';
          String name =
              att['fileName']?.toString() ?? att['name']?.toString() ?? '';
          if (name.isEmpty && path.isNotEmpty) {
            if (path.startsWith('http://') || path.startsWith('https://')) {
              name = path.split('?').first.split('/').last;
            } else {
              name = path.split(RegExp(r'[/\\]')).last;
            }
          }
          final size = att['fileSize'] ?? att['size'] ?? 0;

          final fileEntry = {
            'id': id,
            'path': path,
            'name': name,
            'size': size,
            'documentNumber': docNo,
          };

          final groupKey = '${docType}_$docNo';
          if (groupedDocs.containsKey(groupKey)) {
            final existing = groupedDocs[groupKey]!;
            final List<dynamic> existingFiles =
                existing['files'] as List<dynamic>;
            existingFiles.add(fileEntry);
          } else {
            groupedDocs[groupKey] = {
              'id': id.isNotEmpty
                  ? id
                  : DateTime.now().millisecondsSinceEpoch.toString(),
              'transactionDocumentId': docType,
              'transactionDocument': docType,
              'documentNumber': docNo,
              'description': desc,
              'files': [fileEntry],
            };
          }
        }

        if (groupedDocs.isNotEmpty) {
          uploadedAttachments.addAll(groupedDocs.values.toList());
        }
      }
    } catch (e) {
      debugPrint('OrmFormController populating error: $e');
    }
  }

  Map<String, dynamic> _buildCommonSubmitPayload({
    required bool submitFlag,
    required double? latVal,
    required double? lngVal,
  }) {
    final gpsText = gpsLocationCtrl.text.trim();
    final isUnregVendor = !paidByDriver.value && !vendorRegistered.value;
    final vName = vendorNameCtrl.text.trim();
    final vAddr = vendorAddressCtrl.text.trim();
    final vPhone = vendorContactNoCtrl.text.trim();
    final vEmail = vendorEmailCtrl.text.trim();
    final paidAmtText = paidAmountCtrl.text.trim();

    return <String, dynamic>{
      'submit': submitFlag,
      'ormDate': ormDate.value?.toUtc().toIso8601String(),
      'ormPlace': ormPlaceCtrl.text.trim(),
      'lat': latVal,
      'lng': lngVal,
      'approxAmount': double.tryParse(approxAmountCtrl.text.trim()) ?? 0.0,
      'approvedAmount': double.tryParse(approvedAmountCtrl.text.trim()) ?? 0.0,
      'driverComments': driverCommentsCtrl.text.trim(),
      'fleetSupervisorRemarks': fleetSupervisorRemarksCtrl.text.trim(),
      'maintenanceSupervisorRemarks':
          maintenanceSupervisorRemarksCtrl.text.trim(),
      'remark': remarksCtrl.text.trim(),
      'verificationRemarks': remarksCtrl.text.trim(),
      'paidByDriver': paidByDriver.value,
      'vendorRegistered': vendorRegistered.value,
      'registeredVendor': vendorRegistered.value,
      'isVendorRegister': vendorRegistered.value,
      'paidToVendorId': (!paidByDriver.value &&
              vendorRegistered.value &&
              selectedPaidToVendorId.value.isNotEmpty)
          ? selectedPaidToVendorId.value
          : null,
      'vendorName': (isUnregVendor && vName.isNotEmpty) ? vName : null,
      'vendorAddress': (isUnregVendor && vAddr.isNotEmpty) ? vAddr : null,
      'vendorContactNo': (isUnregVendor && vPhone.isNotEmpty) ? vPhone : null,
      'vendorPhone': (isUnregVendor && vPhone.isNotEmpty) ? vPhone : null,
      'vendorEmail': (isUnregVendor && vEmail.isNotEmpty) ? vEmail : null,
      'paidAmount':
          paidAmtText.isNotEmpty ? double.tryParse(paidAmtText) : null,
      'gpsLocation': gpsText.isEmpty ? null : gpsText,
      'currentGPSLocation': gpsText.isEmpty ? null : gpsText,
      'parts': addedParts.map((p) => p.toPayloadJson()).toList(),
    };
  }

  // Submit ORM Form
  Future<void> submit({required bool submitFlag}) async {
    final bool hasVehicle = isTripSheetRequired.value
        ? (selectedTripSheetId.value.trim().isNotEmpty &&
            selectedVehicleId.value.trim().isNotEmpty &&
            selectedVehicleNumber.value.trim().isNotEmpty)
        : (selectedVehicleId.value.trim().isNotEmpty &&
            selectedVehicleNumber.value.trim().isNotEmpty);
    if (!hasVehicle) {
      showCommonDialog(
        title: 'Validation',
        message: 'Please select a vehicle',
        isError: true,
      );
      return;
    }
    if (selectedSupervisorId.value.isEmpty) {
      showCommonDialog(
        title: 'Validation',
        message: 'Please select a Maintenance Supervisor',
        isError: true,
      );
      return;
    }
    if (ormDate.value == null || ormDateCtrl.text.trim().isEmpty) {
      showCommonDialog(
        title: 'Validation',
        message: 'Please select an ORM date',
        isError: true,
      );
      return;
    }
    if (selectedOrmTypeId.value.isEmpty) {
      showCommonDialog(
        title: 'Validation',
        message: 'Please select an ORM Type',
        isError: true,
      );
      return;
    }
    if (selectedOrmNatureId.value.isEmpty) {
      showCommonDialog(
        title: 'Validation',
        message: 'Please select an ORM Nature',
        isError: true,
      );
      return;
    }
    if (selectedWorkGroupId.value.isEmpty) {
      showCommonDialog(
        title: 'Validation',
        message: 'Please select an Item Sub Group',
        isError: true,
      );
      return;
    }
    if (approxAmountCtrl.text.trim().isEmpty) {
      showCommonDialog(
        title: 'Validation',
        message: 'Please enter requested amount',
        isError: true,
      );
      return;
    }
    if (!paidByDriver.value) {
      if (vendorRegistered.value) {
        if (selectedPaidToVendorId.value.isEmpty) {
          showCommonDialog(
            title: 'Validation',
            message: 'Please select a vendor',
            isError: true,
          );
          return;
        }
      } else {
      if (vendorNameCtrl.text.trim().isEmpty) {
        showCommonDialog(
          title: 'Validation',
          message: 'Please enter vendor name',
          isError: true,
        );
        return;
      }
      if (vendorAddressCtrl.text.trim().isEmpty) {
        showCommonDialog(
          title: 'Validation',
          message: 'Please enter vendor address',
          isError: true,
        );
        return;
      }
      final contactNo = vendorContactNoCtrl.text.trim();
      if (contactNo.isEmpty) {
        vendorContactNoError.value = 'Contact number is required';
        showCommonDialog(
          title: 'Validation',
          message: 'Please enter vendor contact no',
          isError: true,
        );
        return;
      }
      if (!_mobile10DigitRegex.hasMatch(contactNo)) {
        vendorContactNoError.value = 'Must be 10 digits';
        showCommonDialog(
          title: 'Validation',
          message: 'Vendor contact number must be exactly 10 digits',
          isError: true,
        );
        return;
      }
      vendorContactNoError.value = null;
      final email = vendorEmailCtrl.text.trim();
      if (email.isNotEmpty && !_emailRegex.hasMatch(email)) {
        vendorEmailError.value = 'Invalid email (e.g. joye@gmail.com)';
        showCommonDialog(
          title: 'Validation',
          message:
              'Please enter a valid vendor email address (e.g. joye@gmail.com)',
          isError: true,
        );
        return;
      }
    }
    }

    vendorEmailError.value = null;
    final paidAmountText = paidAmountCtrl.text.trim();
    if (paidAmountText.isEmpty) {
      paidAmountError.value = 'Amount paid is required';
      showCommonDialog(
        title: 'Validation',
        message: 'Please enter amount paid',
        isError: true,
      );
      return;
    }
    paidAmountError.value = null;
    if (submitFlag) {
      isSubmitting.value = true;
    } else {
      isSaving.value = true;
    }
    try {
      double? latVal = selectedLat.value;
      double? lngVal = selectedLng.value;
      if (latVal == null || lngVal == null) {
        final text = gpsLocationCtrl.text.trim();
        final regExp = RegExp(r'[Ll]at:\s*([-\d.]+),\s*[Ll]ng:\s*([-\d.]+)');
        final match = regExp.firstMatch(text);
        if (match != null && match.groupCount >= 2) {
          latVal = double.tryParse(match.group(1) ?? '');
          lngVal = double.tryParse(match.group(2) ?? '');
        }
      }

      final commonPayload = _buildCommonSubmitPayload(
        submitFlag: submitFlag,
        latVal: latVal,
        lngVal: lngVal,
      );

      final Map<String, dynamic> payload;
      if (isEditMode) {
        payload = commonPayload;
      } else {
        payload = <String, dynamic>{
          'tripSheetId': selectedTripSheetId.value.isEmpty
              ? null
              : selectedTripSheetId.value,
          'maintenanceSupervisorId': selectedSupervisorId.value.isEmpty
              ? null
              : selectedSupervisorId.value,
          'tripsheetNo': tripsheetNoCtrl.text.trim().isEmpty
              ? null
              : tripsheetNoCtrl.text.trim(),
          'vehicleNumber': selectedVehicleNumber.value.isEmpty
              ? null
              : selectedVehicleNumber.value,
          'vehicleId': selectedVehicleId.value,
          'tripId': selectedTripId.value.isEmpty ? null : selectedTripId.value,
          'tripNumber':
              tripNoCtrl.text.trim().isEmpty ? null : tripNoCtrl.text.trim(),
          'driverId':
              selectedDriverId.value.isEmpty ? null : selectedDriverId.value,
          'driverName': driverNameCtrl.text.trim().isEmpty
              ? null
              : driverNameCtrl.text.trim(),
          'driverMobile': driverMobileCtrl.text.trim().isEmpty
              ? null
              : driverMobileCtrl.text.trim(),
          'tripStatus': tripStatusCtrl.text.trim().isEmpty
              ? null
              : tripStatusCtrl.text.trim(),
          'maintenanceSupervisorName': selectedSupervisorId.value.isNotEmpty
              ? (selectedSupervisorName.value.isNotEmpty
                  ? selectedSupervisorName.value
                  : supervisors
                      .firstWhere(
                        (element) =>
                            element['id'] == selectedSupervisorId.value,
                        orElse: () => {},
                      )['nameCode']
                      ?.toString())
              : null,
          'fleetTrafficName': fleetTrafficCtrl.text.trim().isEmpty
              ? null
              : fleetTrafficCtrl.text.trim(),
          'fleetSupervisor': fleetSupervisorCtrl.text.trim().isEmpty
              ? null
              : fleetSupervisorCtrl.text.trim(),
          'fleetSupervisorName': fleetSupervisorCtrl.text.trim().isEmpty
              ? null
              : fleetSupervisorCtrl.text.trim(),
          'ormTypeId':
              selectedOrmTypeId.value.isEmpty ? null : selectedOrmTypeId.value,
          'workGroupId': selectedWorkGroupId.value.isEmpty
              ? null
              : selectedWorkGroupId.value,
          'workItemId': selectedWorkItemId.value.isEmpty
              ? null
              : selectedWorkItemId.value,
          'nearestCityId': selectedNearestCityId.value.isEmpty
              ? null
              : selectedNearestCityId.value,
          'nearestBranch': nearestBranchCtrl.text.trim(),
          'ormNatureId': selectedOrmNatureId.value.isEmpty
              ? null
              : selectedOrmNatureId.value,
          ...commonPayload,
        };
      }

      // 1. Prepare files and filesMeta from the uploadedAttachments list
      final uploadFiles = <MultipartFilePath>[];
      final filesMetaList = <Map<String, dynamic>>[];

      for (final doc in uploadedAttachments) {
        final docTypeId = doc['transactionDocumentId']?.toString() ?? '';
        final docNo = doc['documentNumber']?.toString() ?? '';
        final desc = doc['description']?.toString() ?? '';
        final rawFiles = doc['files'];

        if (rawFiles is List) {
          for (final f in rawFiles) {
            if (f is Map) {
              final path = f['path']?.toString() ?? '';
              final name = f['name']?.toString() ?? '';
              final size = f['size'] as num? ?? 0;

              if (path.isNotEmpty && !path.startsWith('http')) {
                String cleanPath = path;
                if (cleanPath.startsWith('file://')) {
                  cleanPath = cleanPath.replaceFirst('file://', '');
                }

                final file = File(cleanPath);
                if (file.existsSync()) {
                  final uniqueId = doc['id']?.toString() ??
                      DateTime.now().millisecondsSinceEpoch.toString();
                  final filenameWithPrefix = '${uniqueId}_$name';
                  uploadFiles.add(
                    MultipartFilePath(
                      field: 'files',
                      path: cleanPath,
                      filename: filenameWithPrefix,
                    ),
                  );

                  filesMetaList.add({
                    'documentNumber': docNo,
                    'documentType': docTypeId,
                    'description': desc,
                    'id': uniqueId,
                    'uniqueId': uniqueId,
                    'name': name,
                    'size': size,
            'documentNumber': docNo,
                  });
                }
              }
            }
          }
        }
      }

      // Build filesInfo for edit mode (retained vs deleted files)
      final filesInfo = <String, dynamic>{
        'deleted': documentsToDelete.toList(),
        'retained': uploadedAttachments
            .where((doc) {
              final id = doc['id']?.toString() ?? '';
              return id.isNotEmpty &&
                  id.length > 15 &&
                  !documentsToDelete.contains(id);
            })
            .map((doc) => {
                  'id': doc['id'],
                  'documentNumber': doc['documentNumber'],
                  'documentType':
                      doc['transactionDocumentId'] ?? doc['transactionDocument'],
                  'description': doc['description'],
                })
            .toList(),
      };

      // 2. Put metadata lists into form fields
      final fields = <String, String>{
        'data': jsonEncode(payload),
        if (filesMetaList.isNotEmpty)
          'filesMeta': jsonEncode(
            filesMetaList.length == 1 ? filesMetaList.first : filesMetaList,
          ),
        if (isEditMode) 'filesInfo': jsonEncode(filesInfo),
      };

      dynamic response;
      if (isEditMode) {
        if (uploadFiles.isEmpty) {
          final jsonPayload = Map<String, dynamic>.from(payload);
          jsonPayload['filesInfo'] = filesInfo;
          response = await _repository.updateOrm(ormId.value, jsonPayload);
        } else {
          response = await _repository.updateOrmMultipart(
            id: ormId.value,
            fields: fields,
            files: uploadFiles,
          );
        }
      } else {
        if (uploadFiles.isEmpty) {
          response = await _repository.createOrm(payload);
        } else {
          response = await _repository.createOrmMultipart(
            fields: fields,
            files: uploadFiles,
          );
        }
      }

      if (response is Map && response['status'] == 'success') {
        showCommonDialog(
          title: 'Success',
          message: isEditMode
              ? 'ORM Record updated successfully'
              : 'ORM Record created successfully',
          onConfirm: () {
            try {
              final mainCtrl = Get.find<OrmController>();
              mainCtrl.refreshList();
            } catch (_) {}
            Get.back();
          },
        );
      } else {
        final msg = response?['message']?.toString() ?? 'Operation failed';
        showCommonDialog(title: 'Error', message: msg, isError: true);
      }
    } catch (e) {
      showCommonDialog(title: 'Error', message: e.toString(), isError: true);
    } finally {
      isSaving.value = false;
      isSubmitting.value = false;
    }
  }

  void clearDocumentForm() {
    selectedDocTypeId.value = '';
    docNoCtrl.clear();
    docDescCtrl.clear();
    documentFiles.clear();
    editingDocumentIndex.value = null;
    update();
  }

  bool validateDocumentForm(List<dynamic> existingFiles) {
    if (selectedDocTypeId.value.isEmpty) {
      Get.snackbar(
        'Required Field',
        'Transaction Document type is required.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
      );
      return false;
    }
    if (docNoCtrl.text.trim().isEmpty) {
      Get.snackbar(
        'Required Field',
        'Document Number is required.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
      );
      return false;
    }
    if (documentFiles.isEmpty && existingFiles.isEmpty) {
      Get.snackbar(
        'Required Field',
        'Please select a document file to upload first.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
      );
      return false;
    }
    return true;
  }

  Future<void> pickDocumentFile(BuildContext context) async {
    final docTypeId = selectedDocTypeId.value.trim();
    final docNo = docNoCtrl.text.trim();
    if (docTypeId.isEmpty || docNo.isEmpty) {
      Get.snackbar(
        'Error',
        'Select document type and enter document number first',
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(ctx).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Upload Files',
              style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildPickerOption(ctx, Icons.camera_alt, 'Camera', () async {
                  Navigator.pop(ctx);
                  if (await AppPermissionHandler().requestCameraPermission()) {
                    if (ctx.mounted) {
                      final file = await CameraService.openCustomCamera(ctx);
                      if (file != null) {
                        documentFiles.add(file);
                        update();
                      }
                    }
                  }
                }),
                _buildPickerOption(
                  ctx,
                  Icons.photo_library,
                  'Gallery',
                  () async {
                    Navigator.pop(ctx);
                    try {
                      final pickerResult = await FilePicker.platform.pickFiles(
                        allowMultiple: true,
                      );
                      if (pickerResult != null) {
                        for (final file in pickerResult.files) {
                          if (file.path != null) {
                            documentFiles.add(File(file.path!));
                          }
                        }
                        update();
                      }
                    } catch (e) {
                      debugPrint('Error picking document: $e');
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildPickerOption(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: Theme.of(context).primaryColor),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  void addDocument() {
    final docTypeId = selectedDocTypeId.value.trim();
    final docNo = docNoCtrl.text.trim();
    if (docTypeId.isEmpty || docNo.isEmpty) {
      Get.snackbar(
        'Error',
        'Please fill all required fields',
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    final editIdx = editingDocumentIndex.value;
    final existingDoc = (editIdx != null &&
            editIdx >= 0 &&
            editIdx < uploadedAttachments.length)
        ? uploadedAttachments[editIdx]
        : null;

    final existingFiles = (existingDoc != null && existingDoc['files'] is List)
        ? List<Map<String, dynamic>>.from(existingDoc['files'] as List)
        : <Map<String, dynamic>>[];

    if (documentFiles.isEmpty && existingFiles.isEmpty) {
      Get.snackbar(
        'Error',
        'Please upload at least one file',
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    final localFiles = documentFiles.map((f) {
      final name = f.path.split(RegExp(r'[/\\]')).last;
      final Map<String, dynamic> entry = {'path': f.path, 'name': name, 'documentNumber': docNo};
      try {
        entry['size'] = f.lengthSync();
      } catch (_) {}
      return entry;
    }).toList();

    final remoteFiles = existingFiles.where((f) {
      final path = f['path']?.toString() ?? '';
      return path.startsWith('http') || path.isEmpty;
    }).toList();

    final allFiles = [...remoteFiles, ...localFiles];

    final docData = {
      'id': existingDoc != null
          ? existingDoc['id']
          : DateTime.now().millisecondsSinceEpoch.toString(),
      'transactionDocumentId': docTypeId,
      'transactionDocument': docTypeId,
      'documentNumber': docNo,
      'description': docDescCtrl.text.trim(),
      'files': allFiles,
    };

    if (editIdx != null &&
        editIdx >= 0 &&
        editIdx < uploadedAttachments.length) {
      uploadedAttachments[editIdx] = docData;
      editingDocumentIndex.value = null;
    } else {
      uploadedAttachments.add(docData);
    }
    clearDocumentForm();
    update();
  }

  void removeDocument(int index) {
    if (index < 0 || index >= uploadedAttachments.length) return;
    final doc = uploadedAttachments[index];
    final id = doc['id']?.toString() ?? '';
    if (id.isNotEmpty && id.length > 15) {
      documentsToDelete.add(id);
    }
    if (editingDocumentIndex.value == index) {
      clearDocumentForm();
    } else if (editingDocumentIndex.value != null &&
        editingDocumentIndex.value! > index) {
      editingDocumentIndex.value = editingDocumentIndex.value! - 1;
    }
    uploadedAttachments.removeAt(index);
    update();
  }

  void editDocument(int index) {
    if (index < 0 || index >= uploadedAttachments.length) return;
    final d = uploadedAttachments[index];
    editingDocumentIndex.value = index;

    selectedDocTypeId.value = d['transactionDocumentId']?.toString() ?? '';
    docNoCtrl.text = d['documentNumber']?.toString() ?? '';
    docDescCtrl.text = d['description']?.toString() ?? '';

    documentFiles.clear();
    final rawFiles = d['files'];
    if (rawFiles is List) {
      for (final f in rawFiles) {
        if (f is Map) {
          final path = f['path']?.toString() ?? '';
          if (path.isNotEmpty && !path.startsWith('http')) {
            final file = File(path);
            if (file.existsSync()) {
              documentFiles.add(file);
            }
          }
        }
      }
    }
    update();
  }

  void removeExistingFileFromDoc(
      Map<String, dynamic> docToUpdate, dynamic fileEntry) {
    if (fileEntry is Map) {
      final path = fileEntry['path']?.toString() ?? '';
      final fileId = fileEntry['id']?.toString() ?? '';
      if (fileId.isNotEmpty && path.startsWith('http')) {
        deleteAttachment(fileId);
      }
    }
    final filesList = List<Map<String, dynamic>>.from(docToUpdate['files']);
    filesList.remove(fileEntry);
    docToUpdate['files'] = filesList;
    update();
    uploadedAttachments.refresh();
  }

  void deleteCategorizedFile(Map<String, dynamic> fileEntry) {
    final path = fileEntry['path']?.toString() ?? '';
    final parentDoc = fileEntry['parentDoc'];
    if (parentDoc is Map) {
      final indexInList = uploadedAttachments.indexOf(parentDoc);
      if (indexInList != -1) {
        final filesList =
            List<Map<String, dynamic>>.from(parentDoc['files'] as List);
        filesList.removeWhere((f) => f['path'] == path);

        if (filesList.isEmpty) {
          removeDocument(indexInList);
        } else {
          final updatedDoc = Map<String, dynamic>.from(parentDoc);
          updatedDoc['files'] = filesList;
          uploadedAttachments[indexInList] = updatedDoc;
          uploadedAttachments.refresh();
        }
      }
    }
  }

  Map<String, List<Map<String, dynamic>>> get categorizedAttachments {
    final Map<String, List<Map<String, dynamic>>> categorizedDocs = {};
    for (final doc in uploadedAttachments) {
      final docType = (doc['transactionDocument'] ?? '').toString().trim();
      final folderName = docType.isEmpty ? 'General' : docType;
      final filesList = (doc['files'] is List) ? (doc['files'] as List) : [];

      for (final file in filesList) {
        if (file is Map) {
          final fileMap = Map<String, dynamic>.from(file);
          fileMap['parentDoc'] = doc;
          fileMap['documentNumber'] = fileMap['documentNumber'] ?? doc['documentNumber'];
          categorizedDocs.putIfAbsent(folderName, () => []).add(fileMap);
        }
      }
    }
    return categorizedDocs;
  }

  Future<void> deleteAttachment(String fileId) async {
    try {
      final response = await _repository.deleteAttachment(fileId);
      final status = response is Map ? response['status']?.toString() : null;
      final message = response is Map ? response['message']?.toString() : null;
      if (status?.toLowerCase() == 'success') {
        Get.snackbar(
          'Success',
          message ?? 'File deleted successfully',
          snackPosition: SnackPosition.TOP,
        );
      } else {
        Get.snackbar(
          'Error',
          message ?? 'Failed to delete file',
          snackPosition: SnackPosition.TOP,
        );
      }
    } catch (e) {
      debugPrint('Error deleting attachment: $e');
      Get.snackbar(
        'Error',
        'Failed to delete file: $e',
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  Future<Uint8List> loadPdfBytes(String path) async {
    if (path.startsWith('http')) {
      return _repository.fetchRemoteFileBytes(path);
    }
    return File(path).readAsBytes();
  }

  @override
  void onClose() {
    _locationDebounce?.cancel();
    ormDateCtrl.dispose();
    tripsheetNoCtrl.dispose();
    tripNoCtrl.dispose();
    tripStatusCtrl.dispose();
    driverNameCtrl.dispose();
    fleetTrafficCtrl.dispose();
    fleetSupervisorCtrl.dispose();
    gpsLocationCtrl.dispose();
    ormPlaceCtrl.dispose();
    approxAmountCtrl.dispose();
    approvedAmountCtrl.dispose();
    driverCommentsCtrl.dispose();
    fleetSupervisorRemarksCtrl.dispose();
    maintenanceSupervisorRemarksCtrl.dispose();
    remarksCtrl.dispose();
    docNoCtrl.dispose();
    docDescCtrl.dispose();
    partQtyCtrl.dispose();
    partAvailableQtyCtrl.dispose();
    partUnitRateCtrl.dispose();
    partTaxableAmountCtrl.dispose();
    partGstPercentageCtrl.dispose();
    partGstAmountCtrl.dispose();
    partTotalAmountCtrl.dispose();
    driverMobileCtrl.dispose();
    nearestBranchCtrl.dispose();
    paidAmountCtrl.dispose();
    vendorNameCtrl.dispose();
    vendorAddressCtrl.dispose();
    vendorContactNoCtrl.dispose();
    vendorEmailCtrl.dispose();
    super.onClose();
  }
}