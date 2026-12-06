  import 'package:transportation/core/utils/camera/camera_service.dart';
  import 'package:transportation/core/utils/permissions/permission_handler.dart';
  import 'package:file_picker/file_picker.dart';
  import 'dart:async';
  import 'dart:convert';
  import 'dart:io';
  import 'dart:io' as io;
  import 'package:flutter/material.dart';
  import 'package:get/get.dart';
  import 'package:intl/intl.dart';
  import 'package:transportation/core/services/api/api_service.dart';
  import 'package:transportation/core/services/api/endpoints.dart';
  import 'package:transportation/core/utils/local_storage/storage_helper.dart';
  import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
  import 'job_sheet_controller.dart';
  import '../models/job_sheet_models.dart';
  import '../repositories/job_sheet_repository.dart';
  import 'dart:math' as math;
  import 'package:record/record.dart';
  import 'package:audioplayers/audioplayers.dart';
  import 'package:path_provider/path_provider.dart';
  import 'package:permission_handler/permission_handler.dart';
  import 'package:http_parser/http_parser.dart';

  String generateUniqueId() {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final rand = math.Random();
    return List.generate(19, (index) => chars[rand.nextInt(chars.length)]).join();
  }

  class ComplaintItem {
    final String? id;
    final String uniqueId;
    final TextEditingController dateController;
    final RxString selectedWorkGroupId;
    final RxString selectedWorkGroupLabel;
    final RxString selectedWorkItemId;
    final RxString selectedWorkItemLabel;
    final RxBool moveToWorkList;
    final TextEditingController complaintController;
    final TextEditingController remarksController;
    final RxBool isSelected;
    final RxString localAudioPath;
    final RxString localFilePath;
    final RxString localFileName;
    final RxList<Map<String, dynamic>> attachments;
    final RxString workStatus;

    final RxList<Map<String, dynamic>> workItemsList = <Map<String, dynamic>>[].obs;
    final RxBool isLoadingWorkItems = false.obs;

    ComplaintItem({
      this.id,
      String? uid,
      String? date,
      String workGroupId = '',
      String workGroupLabel = '',
      String workItemId = '',
      String workItemLabel = '',
      bool move = false,
      String complaint = '',
      String remarks = '',
      bool selected = true,
      String audioPath = '',
      String filePath = '',
      String fileName = '',
      List<Map<String, dynamic>> initialAttachments = const [],
      String workStatusVal = 'Pending',
    })  : uniqueId = (uid != null && uid.isNotEmpty)
            ? uid
            : ((id != null && id.isNotEmpty) ? id : generateUniqueId()),
          dateController = TextEditingController(text: date ?? DateFormat('dd-MMM-yyyy HH:mm').format(DateTime.now())),
          selectedWorkGroupId = workGroupId.obs,
          selectedWorkGroupLabel = workGroupLabel.obs,
          selectedWorkItemId = workItemId.obs,
          selectedWorkItemLabel = workItemLabel.obs,
          moveToWorkList = move.obs,
          complaintController = TextEditingController(text: complaint),
          remarksController = TextEditingController(text: remarks),
          isSelected = selected.obs,
          localAudioPath = audioPath.obs,
          localFilePath = filePath.obs,
          localFileName = fileName.obs,
          attachments = RxList<Map<String, dynamic>>.from(initialAttachments.map((att) => Map<String, dynamic>.from(att))),
          workStatus = (workStatusVal.isNotEmpty ? workStatusVal : 'Pending').obs {
      if (attachments.isEmpty) {
        if (audioPath.isNotEmpty) {
          int size = 0;
          try {
            final fPath = audioPath.startsWith('file://') ? audioPath.replaceFirst('file://', '') : audioPath;
            final f = io.File(fPath);
            if (f.existsSync()) size = f.lengthSync();
          } catch (_) {}
          final cleanPath = audioPath.split('?').first.toLowerCase();
          final ext = cleanPath.contains('.') ? cleanPath.split('.').last : 'wav';
          attachments.add({
            'name': 'Audio_Complaint_${workItemId.isNotEmpty ? workItemId : 'recorded'}_${DateTime.now().millisecondsSinceEpoch}.$ext',
            'path': audioPath,
            'size': size,
            'isUploaded': audioPath.startsWith('http'),
          });
        }
        if (filePath.isNotEmpty) {
          attachments.add({
            'name': fileName.isNotEmpty ? fileName : filePath.split('/').last,
            'path': filePath,
            'isUploaded': filePath.startsWith('http'),
          });
        }
      }

      // Sync legacy fields
      _syncLegacyFields();

      // Keep legacy fields in sync when attachments change
      attachments.listen((_) {
        _syncLegacyFields();
      });
    }

    void _syncLegacyFields() {
      final audioAtt = attachments.firstWhereOrNull((att) {
        final path = att['path']?.toString() ?? '';
        final name = att['name']?.toString() ?? '';
        final cleanPath = path.split('?').first.toLowerCase();
        return cleanPath.endsWith('.wav') ||
            cleanPath.endsWith('.mp3') ||
            cleanPath.endsWith('.m4a') ||
            cleanPath.endsWith('.aac') ||
            name.toLowerCase().contains('audio') ||
            cleanPath.contains('audio');
      });
      localAudioPath.value = audioAtt?['path']?.toString() ?? '';

      final fileAtt = attachments.firstWhereOrNull((att) {
        final path = att['path']?.toString() ?? '';
        final name = att['name']?.toString() ?? '';
        final cleanPath = path.split('?').first.toLowerCase();
        final isAudio = cleanPath.endsWith('.wav') ||
            cleanPath.endsWith('.mp3') ||
            cleanPath.endsWith('.m4a') ||
            cleanPath.endsWith('.aac') ||
            name.toLowerCase().contains('audio') ||
            cleanPath.contains('audio');
        return path.isNotEmpty && !isAudio;
      });
      localFilePath.value = fileAtt?['path']?.toString() ?? '';
      localFileName.value = fileAtt?['name']?.toString() ?? '';
    }
  }

  class PMChecklistItem {
    String? id;
    String scheduleDetailId;
    final RxBool isSelected;
    final RxBool isRemoved;
    bool isPreventive;
    final String workGroupDesc;
    final String workItemName;
    final String? everyRunKm;
    final String? periodDays;
    final String? dueKm;
    final String? dueDate;
    final String? overdueKm;
    final String? overdueDays;
    final RxString remarks;
    final RxString reason;
    final bool isMandatory;
    final String workGroupId;
    final String workItemId;
    final bool additional;
    final String uniqueId;
    final String? lastJobDate;
    final int? lastJobKmRun;
    final RxList<Map<String, dynamic>> attachments;
    final RxString localAudioPath;
    final RxString localFilePath;
    final RxString localFileName;
    final RxString workStatus;
    final RxBool isDriverComplaint;

    PMChecklistItem({
      this.id,
      required this.scheduleDetailId,
      required bool selected,
      bool isRemoved = false,
      this.isPreventive = false,
      bool isDriverComplaint = false,
      required this.workGroupDesc,
      required this.workItemName,
      this.everyRunKm,
      this.periodDays,
      this.dueKm,
      this.dueDate,
      this.overdueKm,
      this.overdueDays,
      required String remarksVal,
      String reasonVal = '',
      required this.isMandatory,
      required this.workGroupId,
      required this.workItemId,
      this.additional = false,
      String? uniqueId,
      this.lastJobDate,
      this.lastJobKmRun,
      List<Map<String, dynamic>> initialAttachments = const [],
      String workStatusVal = 'Pending',
    })  : uniqueId = (uniqueId != null && uniqueId.isNotEmpty)
            ? uniqueId
            : ((id != null && id.isNotEmpty) ? id : generateUniqueId()),
          isSelected = selected.obs,
          isRemoved = isRemoved.obs,
          isDriverComplaint = isDriverComplaint.obs,
          remarks = remarksVal.obs,
          reason = reasonVal.obs,
          attachments = RxList<Map<String, dynamic>>.from(initialAttachments.map((att) => Map<String, dynamic>.from(att))),
          localAudioPath = ''.obs,
          localFilePath = ''.obs,
          localFileName = ''.obs,
          workStatus = (workStatusVal.isNotEmpty ? workStatusVal : 'Pending').obs {
      _syncLegacyFields();
      attachments.listen((_) {
        _syncLegacyFields();
      });
    }

    void _syncLegacyFields() {
      final audioAtt = attachments.firstWhereOrNull((att) {
        final path = att['path']?.toString() ?? '';
        final name = att['name']?.toString() ?? '';
        final cleanPath = path.split('?').first.toLowerCase();
        return cleanPath.endsWith('.wav') || cleanPath.endsWith('.mp3') || cleanPath.endsWith('.m4a') || name.toLowerCase().contains('audio');
      });
      localAudioPath.value = audioAtt?['path']?.toString() ?? '';

      final fileAtt = attachments.firstWhereOrNull((att) {
        final path = att['path']?.toString() ?? '';
        final name = att['name']?.toString() ?? '';
        final cleanPath = path.split('?').first.toLowerCase();
        final isAudio = cleanPath.endsWith('.wav') || cleanPath.endsWith('.mp3') || cleanPath.endsWith('.m4a') || name.toLowerCase().contains('audio');
        return path.isNotEmpty && !isAudio;
      });
      localFilePath.value = fileAtt?['path']?.toString() ?? '';
      localFileName.value = fileAtt?['name']?.toString() ?? '';
    }
  }

  class MaterialRequirementItem {
    String? id;
    final int? lineNo;
    final String storeId;
    final String storeName;
    final String itemGroupId;
    final String itemGroupName;
    final String itemSubGroupId;
    final String itemSubGroupName;
    final String itemId;
    final String itemNameCode;
    final int availableQty;
    final int requiredQty;
    final int approvedQty;
    final int issuedQty;
    final int pendingQty;
    final String uom;
    final String remarks;
    final String? make;
    final String? model;
    final String? workItemId;
    final String? workItemName;
    final String? stockStatusId;
    final String? stockStatusName;
    final String? inventoryStatusId;
    final String? inventoryStatusName;
    final num returnedQty;
    final num consumedQty;
    final num toBeReturned;
    final num totalAmount;

    MaterialRequirementItem({
      this.id,
      this.lineNo,
      required this.storeId,
      required this.storeName,
      required this.itemGroupId,
      required this.itemGroupName,
      required this.itemSubGroupId,
      required this.itemSubGroupName,
      required this.itemId,
      required this.itemNameCode,
      required this.availableQty,
      required this.requiredQty,
      this.approvedQty = 0,
      this.issuedQty = 0,
      this.pendingQty = 0,
      required this.uom,
      required this.remarks,
      this.make,
      this.model,
      this.workItemId,
      this.workItemName,
      this.stockStatusId,
      this.stockStatusName,
      this.inventoryStatusId,
      this.inventoryStatusName,
      this.returnedQty = 0,
      this.consumedQty = 0,
      this.toBeReturned = 0,
      this.totalAmount = 0,
    });
  }

  class ToolVerificationHistory {
    final String id;
    final String? jobSheetId;
    final String verificationStatus;
    final bool isVerified;
    final String? verifiedBy;
    final String? verifiedById;
    final String? verifiedAt;
    final String? remarks;
    final num? quantity;
    final num? issueQty;

    ToolVerificationHistory({
      required this.id,
      this.jobSheetId,
      required this.verificationStatus,
      this.isVerified = false,
      this.verifiedBy,
      this.verifiedById,
      this.verifiedAt,
      this.remarks,
      this.quantity,
      this.issueQty,
    });

    factory ToolVerificationHistory.fromJson(Map<String, dynamic> json) {
      return ToolVerificationHistory(
        id: json['id']?.toString() ?? '',
        jobSheetId: json['jobSheetId']?.toString(),
        verificationStatus: json['verificationStatus']?.toString() ?? 'Pending',
        isVerified: json['isVerified'] == true,
        verifiedBy: json['verifiedBy']?.toString(),
        verifiedById: json['verifiedById']?.toString(),
        verifiedAt: json['verifiedAt']?.toString(),
        remarks: json['remarks']?.toString(),
        quantity: json['quantity'] is num ? (json['quantity'] as num) : num.tryParse(json['quantity']?.toString() ?? ''),
        issueQty: json['issueQty'] is num ? (json['issueQty'] as num) : num.tryParse(json['issueQty']?.toString() ?? ''),
      );
    }
  }

  class VehicleToolItem {
    final String id;
    final String? vehicleToolId;
    final String? vehicleId;
    final String? itemId;
    final String? itemGroupId;
    final String? itemSubGroupId;
    final String? serialNo;
    final num? quantity;
    final Rx<num?> currentQty;
    final String? uom;
    final String? materialRequestId;
    final String? mrDetailId;
    final String? issuedAt;
    final String? status;
    final bool? isActive;
    final String itemName;
    final String itemCode;
    final String itemNameCode;
    final String itemGroupName;
    final String itemSubGroupName;
    final String mrNumber;
    final List<ToolVerificationHistory> verificationHistories;

    final RxBool isVerified;
    final RxString verificationStatus;

    VehicleToolItem({
      required this.id,
      this.vehicleToolId,
      this.vehicleId,
      this.itemId,
      this.itemGroupId,
      this.itemSubGroupId,
      this.serialNo,
      this.quantity,
      num? currentQty,
      this.uom,
      this.materialRequestId,
      this.mrDetailId,
      this.issuedAt,
      this.status,
      this.isActive,
      required this.itemName,
      required this.itemCode,
      required this.itemNameCode,
      required this.itemGroupName,
      required this.itemSubGroupName,
      required this.mrNumber,
      this.verificationHistories = const [],
      bool isVerified = false,
      String verificationStatus = 'Pending',
    })  : currentQty = Rx<num?>(currentQty ?? (verificationStatus.toLowerCase() == 'missing' ? 0 : quantity)),
          isVerified = isVerified.obs,
          verificationStatus = verificationStatus.obs;

    factory VehicleToolItem.fromJson(Map<String, dynamic> json, {String? currentJobSheetId}) {
      final itemMap = json['item'] is Map ? Map<String, dynamic>.from(json['item'] as Map) : <String, dynamic>{};
      final groupMap = json['itemGroup'] is Map ? Map<String, dynamic>.from(json['itemGroup'] as Map) : <String, dynamic>{};
      final subGroupMap = json['itemSubGroup'] is Map ? Map<String, dynamic>.from(json['itemSubGroup'] as Map) : <String, dynamic>{};
      final mrMap = json['materialRequest'] is Map ? Map<String, dynamic>.from(json['materialRequest'] as Map) : <String, dynamic>{};

      final itemNameCode = itemMap['nameCode']?.toString() ??
          json['nameCode']?.toString() ??
          itemMap['itemName']?.toString() ??
          '';
      final itemName = itemMap['itemName']?.toString() ?? itemNameCode;
      final itemCode = itemMap['itemCode']?.toString() ?? '';

      final itemGroupName = groupMap['itemGroupName']?.toString() ?? groupMap['nameCode']?.toString() ?? '';
      final itemSubGroupName = subGroupMap['itemSubGroupName']?.toString() ?? subGroupMap['nameCode']?.toString() ?? '';
      final mrNumber = mrMap['mrNumber']?.toString() ?? '';

      // Parse verificationHistories
      final rawHistories = json['verificationHistories'];
      final List<ToolVerificationHistory> histories = (rawHistories is List)
          ? rawHistories
              .whereType<Map>()
              .map((e) => ToolVerificationHistory.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : <ToolVerificationHistory>[];

      String initialStatus = 'Pending';
      bool initialVerified = false;

      // 1. Direct status / verified from details-jobSheet or verify-tools
      final directStatus = json['verificationStatus']?.toString();
      if (directStatus != null && directStatus.isNotEmpty && directStatus.toLowerCase() != 'pending') {
        initialStatus = directStatus;
        initialVerified = true;
      } else if (json['isVerified'] == true) {
        initialVerified = true;
        initialStatus = 'Present';
      }

      // 2. Only check verificationHistories if there is an entry specifically matching the current jobSheetId
      if (!initialVerified && currentJobSheetId != null && currentJobSheetId.isNotEmpty) {
        final match = histories.firstWhereOrNull((h) => h.jobSheetId == currentJobSheetId);
        if (match != null && match.verificationStatus.isNotEmpty && match.verificationStatus.toLowerCase() != 'pending') {
          initialStatus = match.verificationStatus;
          initialVerified = true;
        }
      }

      String? vToolId = json['vehicleToolId']?.toString();
      if (vToolId == null || vToolId.isEmpty) {
        if (json['vehicleTool'] is Map) {
          vToolId = json['vehicleTool']['id']?.toString();
        } else if (json['vehicleTool'] is String) {
          vToolId = json['vehicleTool']?.toString();
        }
      }
      if (vToolId == null || vToolId.isEmpty) {
        vToolId = json['id']?.toString();
      }

      final eqQty = json['quantity'] is num ? (json['quantity'] as num) : (num.tryParse(json['quantity']?.toString() ?? '') ?? 1);
      final cQty = json['currentQty'] is num
          ? (json['currentQty'] as num)
          : (num.tryParse(json['currentQty']?.toString() ?? '') ??
              (json['currentQuantity'] is num
                  ? (json['currentQuantity'] as num)
                  : (num.tryParse(json['currentQuantity']?.toString() ?? '') ?? eqQty)));

      return VehicleToolItem(
        id: json['id']?.toString() ?? '',
        vehicleToolId: vToolId,
        vehicleId: json['vehicleId']?.toString(),
        itemId: json['itemId']?.toString() ?? itemMap['id']?.toString(),
        itemGroupId: json['itemGroupId']?.toString() ?? groupMap['id']?.toString(),
        itemSubGroupId: json['itemSubGroupId']?.toString() ?? subGroupMap['id']?.toString(),
        serialNo: json['serialNo']?.toString(),
        quantity: eqQty,
        currentQty: cQty,
        uom: json['uom']?.toString() ?? itemMap['uom']?.toString() ?? 'Each',
        materialRequestId: json['materialRequestId']?.toString() ?? mrMap['id']?.toString(),
        mrDetailId: json['mrDetailId']?.toString(),
        issuedAt: json['verifiedAt']?.toString() ?? json['issuedDate']?.toString() ?? json['issuedAt']?.toString(),
        status: json['status']?.toString(),
        isActive: json['isActive'] is bool ? json['isActive'] as bool : null,
        itemName: itemName,
        itemCode: itemCode,
        itemNameCode: itemNameCode,
        itemGroupName: itemGroupName,
        itemSubGroupName: itemSubGroupName,
        mrNumber: mrNumber,
        verificationHistories: histories,
        isVerified: initialVerified,
        verificationStatus: initialStatus,
      );
    }
  }

  class JobSheetFormController extends GetxController {
    final JobSheetRepository _repository = Get.isRegistered<JobSheetRepository>()
        ? Get.find<JobSheetRepository>()
        : Get.put(JobSheetRepository());

    final RxInt currentStep = 0.obs;
    final RxBool isLoading = false.obs;
    final RxList<VehicleToolItem> vehicleTools = <VehicleToolItem>[].obs;
    final RxBool isLoadingVehicleTools = false.obs;
    final RxBool isVerifyingTool = false.obs;
    final RxBool isSubmitting = false.obs;
    final RxString selectedJobSheetTypeLabel = ''.obs;
    final RxString selectedStoreName = ''.obs;
    final RxString selectedSupervisorName = ''.obs;
    final RxString selectedTyreSupervisorName = ''.obs;
    final RxString selectedLocationName = ''.obs;
    final RxString selectedWorkshopVendorId = ''.obs;
    final RxInt vehicleInitialKm = 0.obs;
    final Rxn<DateTime> vehiclePurchaseDate = Rxn<DateTime>();
    final RxString selectedWorkshopVendorName = ''.obs;
    final RxString supervisorRoleName = 'Hub Supervisor'.obs;
    final RxString tyreSupervisorRoleName = 'Tyre Supervisor'.obs;
    final RxString activeBranchIdFromStorage = ''.obs;
    final RxString docNumber = ''.obs;
    final RxString tempDocFileName = ''.obs;
    final RxString tempDocFilePath = ''.obs;
    final RxInt tempDocFileSize = 0.obs;
    final RxList<Map<String, dynamic>> tempDocFiles = <Map<String, dynamic>>[].obs;
    final RxString jobSheetId = ''.obs;
    final RxString jobSheetNumber = ''.obs;
    final RxString jobSheetStatus = ''.obs;
    bool _isEditModeRequested = false;
    bool get isEditMode => _isEditModeRequested;
    bool get isSubmitted {
      final s = jobSheetStatus.value.trim().toUpperCase();
      return s == 'SUBMITTED' ||
          s.contains('CLOSED') ||
          s == 'CANCELLED' ||
          s == 'COMPLETED' ||
          s == 'APPROVED' ||
          (s.isNotEmpty && s != 'DRAFT');
    }

    bool get isVehicleDisabled => isSubmitted || isStep1Disabled;

    bool get hasIssuedMaterials {
      return addedMaterials.any((m) {
        return (m.issuedQty > 0) || (m.returnedQty > 0) || (m.consumedQty > 0);
      });
    }

    bool get hasMechanicStartedWorking {
      // 1. Any mechanic assigned to work items
      if (assignedMechanics.isNotEmpty) return true;

      // 2. Any mechanic task has started or status is not pending
      final hasStartedMech = assignedMechanics.any((m) {
        final start = m['startDate']?.toString().trim();
        if (start != null && start.isNotEmpty && start != '—' && start != '-') return true;
        final st = (m['statusCode'] ?? m['status']?['codeValue'] ?? m['status'])?.toString().trim().toLowerCase();
        if (st != null && st.isNotEmpty && st != 'pending' && st != '—' && st != '-') return true;
        return false;
      });
      if (hasStartedMech) return true;

      // 3. Any work item (complaint, PM checklist, manual task) has non-pending workStatus
      final hasActiveComplaint = complaints.any((c) {
        final ws = c.workStatus.value.trim().toLowerCase();
        return ws.isNotEmpty && ws != 'pending' && ws != '—' && ws != '-';
      });
      if (hasActiveComplaint) return true;

      final hasActivePm = pmChecklist.any((pm) {
        final ws = pm.workStatus.value.trim().toLowerCase();
        return ws.isNotEmpty && ws != 'pending' && ws != '—' && ws != '-';
      });
      if (hasActivePm) return true;

      final hasActiveManual = manualWorkItems.any((m) {
        final ws = (m['workStatus'] ?? m['status'])?.toString().trim().toLowerCase() ?? '';
        return ws.isNotEmpty && ws != 'pending' && ws != '—' && ws != '-';
      });
      if (hasActiveManual) return true;

      return false;
    }

    bool get isStep1Disabled => hasIssuedMaterials || hasMechanicStartedWorking;

    String get step1DisabledReason {
      if (hasIssuedMaterials && hasMechanicStartedWorking) {
        return 'Basic details cannot be changed because materials have already been issued and mechanics are assigned or working on items.';
      }
      if (hasIssuedMaterials) {
        return 'Basic details cannot be changed because materials have already been issued for this Job Sheet.';
      }
      if (hasMechanicStartedWorking) {
        return 'Basic details cannot be changed because mechanics have been assigned or started working on items.';
      }
      return '';
    }


    // Lookup data lists
    final RxList<Map<String, dynamic>> locations = <Map<String, dynamic>>[].obs;
    final RxList<Map<String, dynamic>> jobSheetTypes = <Map<String, dynamic>>[].obs;
    final RxList<Map<String, dynamic>> vehicles = <Map<String, dynamic>>[].obs;
    final RxList<Map<String, dynamic>> supervisors = <Map<String, dynamic>>[].obs;
    final RxList<Map<String, dynamic>> tyreSupervisors = <Map<String, dynamic>>[].obs;
    final RxList<Map<String, dynamic>> workGroups = <Map<String, dynamic>>[].obs;

    // Selected vehicle identifiers
    final RxString selectedLocationId = ''.obs;
    final RxString selectedMainStoreId = ''.obs;
    final RxString selectedDriverId = ''.obs;
    final RxString selectedJobSheetTypeId = ''.obs;
    final RxString selectedVehicleId = ''.obs;
    final RxString selectedVehicleNumber = ''.obs;
    final RxInt vehicleDropdownVersion = 0.obs;
    String? pendingVehicleId;
    String? pendingVehicleNumber;
    bool isConfirmingVehicleChange = false;
    final RxString selectedWorkshopType = ''.obs;
    final RxString selectedSupervisorId = ''.obs;
    final RxString selectedTyreSupervisorId = ''.obs;
    final RxString lastClosedJobDate = ''.obs;

    final Rx<DateTime?> vehicleInDate = Rx<DateTime?>(null);
    final Rx<DateTime?> expectedCompletionDate = Rx<DateTime?>(null);


    final TextEditingController vehicleModelCtrl = TextEditingController();
    final TextEditingController totalTyresCtrl = TextEditingController();
    final TextEditingController prevKmReadingCtrl = TextEditingController(text: '');
    final TextEditingController kmRunCtrl = TextEditingController(text: '');
    final TextEditingController driverCodeCtrl = TextEditingController();
    final TextEditingController driverNameCtrl = TextEditingController();
    final TextEditingController driverLicCtrl = TextEditingController();
    final TextEditingController driverLicExpiryCtrl = TextEditingController();
    final TextEditingController currentKmCtrl = TextEditingController();
    final FocusNode currentKmFocusNode = FocusNode();
    final Rx<String?> currentKmError = Rx<String?>(null);
    Timer? _currentKmDebounceTimer;
    final TextEditingController addKmRunCtrl = TextEditingController();
    final TextEditingController remarksCtrl = TextEditingController();
    final TextEditingController tripSheetNumberCtrl = TextEditingController();
    final TextEditingController tripSheetStatusCtrl = TextEditingController();
    final TextEditingController lastJobSheetNoCtrl = TextEditingController();

    // Tab 2: Complaints List
    final RxList<ComplaintItem> complaints = <ComplaintItem>[].obs;

    // Form fields for adding/editing a complaint
    final TextEditingController formComplaintDateCtrl = TextEditingController(text: DateFormat('dd-MMM-yyyy HH:mm').format(DateTime.now()));
    final RxString formSelectedWorkGroupId = ''.obs;
    final RxString formSelectedWorkGroupLabel = ''.obs;
    final RxString formSelectedWorkItemId = ''.obs;
    final RxString formSelectedWorkItemLabel = ''.obs;
    final TextEditingController formComplaintTextCtrl = TextEditingController();
    final TextEditingController formActionRemarksCtrl = TextEditingController();
    final RxBool formMoveToWorkList = false.obs;

    // Local list of work items for the form's work group selection
    final RxList<Map<String, dynamic>> formWorkItemsList = <Map<String, dynamic>>[].obs;
    final RxBool formIsLoadingWorkItems = false.obs;

    // Index of the complaint being edited (-1 if adding a new one)
    final RxInt editingComplaintIndex = (-1).obs;

    Future<void> fetchWorkItemsForForm(String workGroupId) async {
      if (workGroupId.isEmpty) {
        formWorkItemsList.clear();
        return;
      }
      formIsLoadingWorkItems.value = true;
      try {
        final payload = {
          'page': 1,
          'limit': 10,
          'sortBy': 'nameCode',
          'sortOrder': 'asc',
          'select': {
            'id': true,
            'nameCode': true,
            'itemName': true,
            'itemCode': true,
            'itemSubGroupId': true,
            'workSubGroupId': true,
            'item': true,
          },
          'filters': {
            'itemSubGroupId': workGroupId,
            'goodsService': {
              'codeValue': 'Services',
            },
          },
        };
        /*
      try {
        final payload = {
          'page': 1,
          'limit': 100,
          'sortBy': 'nameCode',
          'sortOrder': 'asc',
          'filters': {
            'itemSubGroupId': {'equals': workGroupId},
            'goodsService': {
              'codeValue': {'equals': 'Services'},
            },
          },
        };
        */
        debugPrint('==================== WORK ITEM API CALL ====================');
        debugPrint('URL: ${Endpoints.searchItem()}');
        debugPrint('PAYLOAD: ${jsonEncode(payload)}');

        final res = await _repository.searchItems(payload);

        final String jsonResponse = jsonEncode(res);
        debugPrint('RESPONSE:');
        for (int i = 0; i < jsonResponse.length; i += 800) {
          final end = (i + 800 < jsonResponse.length) ? i + 800 : jsonResponse.length;
          debugPrint(jsonResponse.substring(i, end));
        }
        debugPrint('===========================================================');

        if (res is Map && res['status'] == 'success') {
          final list = res['data']?['data'];
          if (list is List) {
            formWorkItemsList.value = list
                .map((e) => Map<String, dynamic>.from(e))
                .toList();
          }
        }
      } catch (e) {
        debugPrint('Error fetching work items for form: $e');
      } finally {
        formIsLoadingWorkItems.value = false;
      }
    }

    Future<void> uploadDocumentsToServer() async {
      if (jobSheetId.value.isEmpty) {
        debugPrint('uploadDocumentsToServer: Job Sheet ID is empty. Cannot upload yet.');
        return;
      }

      final pendingDocs = uploadedDocs.where((doc) {
        final path = doc['filePath']?.toString() ?? '';
        final isUploaded = doc['isUploaded'] == true || path.startsWith('http');
        return !isUploaded && doc['id'] == null;
      }).toList();

      if (pendingDocs.isEmpty) {
        debugPrint('uploadDocumentsToServer: No pending documents in list to upload.');
        return;
      }

      isLoading.value = true;
      try {
        for (var doc in pendingDocs) {
          if (doc['isUploaded'] == true || doc['filePath'].toString().startsWith('http')) {
            debugPrint('Document ${doc['fileName']} is already uploaded. Skipping.');
            continue;
          }

          final fileId = doc['uniqueId'] ?? generateUniqueId();
          doc['uniqueId'] = fileId;

          final fileName = doc['fileName']?.toString() ?? 'Document';
          final extension = fileName.contains('.') ? fileName.split('.').last.toLowerCase() : '';

          String mimeType = 'image/jpeg';
          if (extension == 'pdf') {
            mimeType = 'application/pdf';
          } else if (extension == 'png') {
            mimeType = 'image/png';
          } else if (extension == 'jpg' || extension == 'jpeg') {
            mimeType = 'image/jpeg';
          }

          String cleanPath = doc['filePath']?.toString() ?? '';
          if (cleanPath.startsWith('file://')) {
            cleanPath = cleanPath.replaceFirst('file://', '');
          }

          final file = File(cleanPath);
          if (!file.existsSync()) {
            debugPrint('uploadDocumentsToServer: File does not exist at path: $cleanPath');
            continue;
          }

          final fileSize = doc['fileSize'] ?? await file.length();

          final filesMetaObj = {
            "id": fileId,
            "name": fileName,
            "size": fileSize,
            "type": mimeType,
            "lastModified": DateTime.now().millisecondsSinceEpoch,
            "objectURL": "",
            "originalFile": {},
            "documentType": doc['category'],
            "documentNumber": doc['docNumber'],
            "description": doc['description'] ?? '',
            "uniqueId": fileId,
          };

          final fields = {
            "data": "{}",
            "filesMeta": jsonEncode(filesMetaObj),
          };

          final targetUri = Uri.parse('${Endpoints.baseUrl}/jobSheet/update-jobSheet/${jobSheetId.value}');

          debugPrint('=== [API CALL: UPLOAD DOCUMENT (MULTIPART)] ===');
          debugPrint('URL: $targetUri');
          debugPrint('FilesMeta: ${jsonEncode(filesMetaObj)}');
          debugPrint('FilePath: $cleanPath');

          final response = await _repository.updateJobSheetMultipart(
            jobSheetId.value,
            fields: fields,
            files: [
              MultipartFilePath(
                field: 'files',
                path: cleanPath,
                filename: '${fileId}_$fileName',
                contentType: MediaType.parse(mimeType),
              )
            ],
          );

          debugPrint('=== [API RESPONSE: UPLOAD DOCUMENT] ===');
          debugPrint(jsonEncode(response));

          final isSuccess = response != null && (
            response['status'] == 'success' ||
            response['status'] == 'success_uploaded' ||
            response['success'] == true
          );

          if (isSuccess) {
            doc['isUploaded'] = true;
            doc['uniqueId'] = fileId;
          } else {
            throw Exception('Upload failed for $fileName: ${response?['message'] ?? 'Unknown Error'}');
          }
        }

        // Fetch real database IDs for all newly uploaded documents
        await _refreshAttachmentsFromServer();
        lastSavedPayload = buildPayload();

      } catch (e) {
        debugPrint("Error uploading documents: $e");
        showCommonDialog(
          title: 'Upload Error',
          message: 'Failed to upload some documents: ${e.toString()}',
          isError: true,
        );
        rethrow;
      } finally {
        isLoading.value = false;
      }
    }

    bool isWorkItemInPreventive({
      required String workItemId,
      required String workItemLabel,
    }) {
      final cleanId = workItemId.trim().toLowerCase();
      final cleanLabel = workItemLabel.trim().toLowerCase();
      final baseLabel = cleanLabel.contains('(')
          ? cleanLabel.split('(').first.trim()
          : cleanLabel;

      if (cleanId.isNotEmpty && fetchedPmWorkItemIds.contains(cleanId)) {
        return true;
      }
      if (cleanLabel.isNotEmpty && (fetchedPmWorkItemNames.contains(cleanLabel) || (baseLabel.isNotEmpty && fetchedPmWorkItemNames.contains(baseLabel)))) {
        return true;
      }

      return pmChecklist.any((pm) {
        if (pm.isRemoved.value) return false;
        // Only consider true PM items, not additional driver complaints
        if (!pm.isPreventive || pm.additional || pm.isDriverComplaint.value || pm.scheduleDetailId.isEmpty || pm.scheduleDetailId == 'null') return false;

        // 1. Match by workItemId if both are non-empty
        final pmItemId = pm.workItemId.trim().toLowerCase();
        if (cleanId.isNotEmpty && pmItemId.isNotEmpty && pmItemId == cleanId) {
          return true;
        }

        // 2. Match by workItemName / label
        final pmName = pm.workItemName.trim().toLowerCase();
        if (pmName.isNotEmpty) {
          final basePmName = pmName.contains('(')
              ? pmName.split('(').first.trim()
              : pmName;

          if (cleanLabel.isNotEmpty) {
            if (cleanLabel == pmName) return true;
            if (baseLabel.isNotEmpty && baseLabel == basePmName) return true;
            if (cleanLabel == basePmName || baseLabel == pmName) return true;
          }
        }

        return false;
      });
    }

    bool isComplaintInPreventive(ComplaintItem c) {
      final ids = c.selectedWorkItemId.value
          .split(',')
          .map((e) => e.trim().toLowerCase())
          .where((e) => e.isNotEmpty)
          .toList();
      final labels = c.selectedWorkItemLabel.value
          .split(',')
          .map((e) => e.trim().toLowerCase())
          .where((e) => e.isNotEmpty)
          .toList();

      if (ids.isEmpty && labels.isEmpty) {
        return false;
      }

      // A complaint is only "in preventive" if it matches an active, scheduled PM task that is displayed in the PM section
      return pmChecklist.any((pm) {
        if (pm.isRemoved.value) return false;
        if (!pm.isPreventive || pm.additional || pm.isDriverComplaint.value || pm.scheduleDetailId.isEmpty || pm.scheduleDetailId == 'null') {
          return false;
        }

        final pmId = pm.workItemId.trim().toLowerCase();
        if (pmId.isNotEmpty && ids.contains(pmId)) {
          return true;
        }

        final pmName = pm.workItemName.trim().toLowerCase();
        if (pmName.isNotEmpty) {
          final basePmName = pmName.contains('(') ? pmName.split('(').first.trim() : pmName;
          for (final label in labels) {
            final baseLabel = label.contains('(') ? label.split('(').first.trim() : label;
            if (label == pmName || (baseLabel.isNotEmpty && baseLabel == basePmName)) {
              return true;
            }
          }
        }

        return false;
      });
    }

    bool isPmOverriddenByMovedComplaint(PMChecklistItem pm) {
      if (pm.isDriverComplaint.value || !pm.isPreventive || pm.scheduleDetailId.isEmpty || pm.scheduleDetailId == 'null') return true;
      final pmId = pm.workItemId.trim().toLowerCase();
      final pmName = pm.workItemName.trim().toLowerCase();
      final basePmName = pmName.contains('(') ? pmName.split('(').first.trim() : pmName;

      return complaints.any((c) {
        if (!c.moveToWorkList.value) return false;
        final cIds = c.selectedWorkItemId.value.split(',').map((e) => e.trim().toLowerCase()).where((e) => e.isNotEmpty);
        if (pmId.isNotEmpty && cIds.contains(pmId)) return true;

        final cLabels = c.selectedWorkItemLabel.value.split(',').map((e) => e.trim().toLowerCase()).where((e) => e.isNotEmpty);
        for (final cName in cLabels) {
          if (cName == pmName) return true;
          final baseCName = cName.contains('(') ? cName.split('(').first.trim() : cName;
          if (baseCName.isNotEmpty && baseCName == basePmName) return true;
          if (cName == basePmName || baseCName == pmName) return true;
        }
        return false;
      });
    }

    bool isWorkItemInComplaints({
      required String workItemId,
      required String workItemLabel,
      String? excludeUniqueId,
    }) {
      final cleanId = workItemId.trim().toLowerCase();
      final cleanLabel = workItemLabel.trim().toLowerCase();
      final baseLabel = cleanLabel.contains('(')
          ? cleanLabel.split('(').first.trim()
          : cleanLabel;

      return complaints.any((c) {
        if (!c.moveToWorkList.value) return false;
        if (excludeUniqueId != null && c.uniqueId == excludeUniqueId) return false;

        // Check by workItemId
        final cItemId = c.selectedWorkItemId.value.trim().toLowerCase();
        if (cleanId.isNotEmpty && cItemId.isNotEmpty && cItemId == cleanId) {
          return true;
        }

        // Check by label
        final cName = c.selectedWorkItemLabel.value.trim().toLowerCase();
        if (cName.isNotEmpty && cleanLabel.isNotEmpty) {
          final baseCName = cName.contains('(') ? cName.split('(').first.trim() : cName;
          if (cleanLabel == cName || (baseLabel.isNotEmpty && baseLabel == baseCName)) {
            return true;
          }
          if (cleanLabel == baseCName || baseLabel == cName) {
            return true;
          }
        }

        return false;
      });
    }

    Future<bool> addOrUpdateFormComplaint() async {
      if (formComplaintTextCtrl.text.isEmpty) {
        showCommonDialog(title: 'Validation Error', message: 'Complaint details are required', isError: true);
        return false;
      }
      if (isRecording.value) {
        await stopRecording();
      }

      // Parse multiple selected work items (default to single empty string if nothing selected)
      final ids = formSelectedWorkItemId.value.isNotEmpty
          ? formSelectedWorkItemId.value.split(',').map((e) => e.trim()).toList()
          : <String>[''];
      final labels = formSelectedWorkItemLabel.value.isNotEmpty
          ? formSelectedWorkItemLabel.value.split(',').map((e) => e.trim()).toList()
          : <String>[''];

      // Ensure PM checklist is loaded if vehicle is selected
      if (!isEditMode && pmChecklist.isEmpty && selectedVehicleId.value.isNotEmpty) {
        await fetchPmChecklistAndHistory();
      }

      // Validation: Check if the complaint text and the work item together is unique
      final newComplaintText = formComplaintTextCtrl.text.trim().toLowerCase();
      if (newComplaintText.isNotEmpty) {
        for (final splitId in ids) {
          final isDuplicate = complaints.asMap().entries.any((entry) {
            final idx = entry.key;
            final c = entry.value;
            if (editingComplaintIndex.value == idx) {
              return false; // Skip the item currently being edited
            }
            final sameWorkItem = c.selectedWorkItemId.value.trim() == splitId.trim();
            final sameComplaintText = c.complaintController.text.trim().toLowerCase() == newComplaintText;
            return sameWorkItem && sameComplaintText;
          });

          if (isDuplicate) {
            Get.snackbar(
              'Warning',
              'This complaint already exists.',
              snackPosition: SnackPosition.TOP,
              backgroundColor: const Color(0xFFFFF9E6), // Light warning yellow
              colorText: const Color(0xFF8A6D3B),       // Dark warning amber/gold
              icon: const Icon(Icons.warning_amber_rounded, color: Color(0xFF8A6D3B)),
              duration: const Duration(seconds: 3),
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            );
            return false;
          }
        }
      }

      if (editingComplaintIndex.value != -1) {
        // Edit Mode: Update first item, and add any other selected items as new cards
        final firstId = ids.isNotEmpty ? ids.first : '';
        final firstLabel = labels.isNotEmpty ? labels.first : '';

        final complaint = ComplaintItem(
          id: complaints[editingComplaintIndex.value].id,
          uid: complaints[editingComplaintIndex.value].uniqueId,
          date: formComplaintDateCtrl.text,
          workGroupId: formSelectedWorkGroupId.value,
          workGroupLabel: formSelectedWorkGroupLabel.value,
          workItemId: firstId,
          workItemLabel: firstLabel,
          move: formMoveToWorkList.value,
          complaint: formComplaintTextCtrl.text,
          remarks: formActionRemarksCtrl.text,
          initialAttachments: formComplaintAttachments.map((e) => Map<String, dynamic>.from(e)).toList(),
        );
        complaint.workItemsList.value = List<Map<String, dynamic>>.from(formWorkItemsList);
        complaints[editingComplaintIndex.value] = complaint;
        complaints.refresh();

        // Add remaining items as new cards
        for (int i = 1; i < ids.length; i++) {
          final splitId = ids[i];
          final splitLabel = i < labels.length ? labels[i] : splitId;
          final extraComplaint = ComplaintItem(
            id: null,
            uid: null,
            date: formComplaintDateCtrl.text,
            workGroupId: formSelectedWorkGroupId.value,
            workGroupLabel: formSelectedWorkGroupLabel.value,
            workItemId: splitId,
            workItemLabel: splitLabel,
            move: formMoveToWorkList.value,
            complaint: formComplaintTextCtrl.text,
            remarks: formActionRemarksCtrl.text,
            initialAttachments: formComplaintAttachments.map((e) => Map<String, dynamic>.from(e)).toList(),
          );
          extraComplaint.workItemsList.value = List<Map<String, dynamic>>.from(formWorkItemsList);
          complaints.add(extraComplaint);
        }
      } else {
        // Add Mode: Insert all selected work items as separate cards in the list
        for (int i = 0; i < ids.length; i++) {
          final splitId = ids[i];
          final splitLabel = i < labels.length ? labels[i] : splitId;
          final newComplaint = ComplaintItem(
            id: null,
            uid: null,
            date: formComplaintDateCtrl.text,
            workGroupId: formSelectedWorkGroupId.value,
            workGroupLabel: formSelectedWorkGroupLabel.value,
            workItemId: splitId,
            workItemLabel: splitLabel,
            move: formMoveToWorkList.value,
            complaint: formComplaintTextCtrl.text,
            remarks: formActionRemarksCtrl.text,
            initialAttachments: formComplaintAttachments.map((e) => Map<String, dynamic>.from(e)).toList(),
          );
          newComplaint.workItemsList.value = List<Map<String, dynamic>>.from(formWorkItemsList);
          complaints.add(newComplaint);
        }
      }

      clearComplaintForm();
      return true;
    }

    void clearComplaintForm() {
      formComplaintDateCtrl.text = DateFormat('dd-MMM-yyyy HH:mm').format(DateTime.now());
      formSelectedWorkGroupId.value = '';
      formSelectedWorkGroupLabel.value = '';
      formSelectedWorkItemId.value = '';
      formSelectedWorkItemLabel.value = '';
      formComplaintTextCtrl.clear();
      formActionRemarksCtrl.clear();
      formMoveToWorkList.value = false;
      formWorkItemsList.clear();
      editingComplaintIndex.value = -1;
      currentRecordPath.value = '';
      formComplaintAttachments.clear();
    }

    Future<void> pickComplaintFileFromCamera(BuildContext context) async {
      try {
        if (!await AppPermissionHandler().requestCameraPermission()) return;
        if (!context.mounted) return;
        final file = await CameraService.openCustomCamera(context);
        if (file != null) {
          formComplaintAttachments.add({
            'name': 'Camera_Capture_${DateTime.now().millisecondsSinceEpoch}.jpg',
            'path': file.path,
            'size': await file.length(),
          });
        }
      } catch (e) {
        debugPrint('Error picking camera image for complaint: $e');
      }
    }

    Future<void> pickComplaintFileFromGallery() async {
      try {
        FilePickerResult? pickerResult = await FilePicker.platform.pickFiles();
        if (pickerResult != null && pickerResult.files.single.path != null) {
          formComplaintAttachments.add({
            'name': pickerResult.files.single.name,
            'path': pickerResult.files.single.path!,
            'size': pickerResult.files.single.size,
          });
        }
      } catch (e) {
        debugPrint('Error picking gallery file for complaint: $e');
      }
    }

    void startEditingComplaint(int idx) {
      if (idx < 0 || idx >= complaints.length) return;
      final complaint = complaints[idx];
      editingComplaintIndex.value = idx;

      formComplaintDateCtrl.text = complaint.dateController.text;
      formSelectedWorkGroupId.value = complaint.selectedWorkGroupId.value;
      formSelectedWorkGroupLabel.value = complaint.selectedWorkGroupLabel.value;
      formSelectedWorkItemId.value = complaint.selectedWorkItemId.value;
      formSelectedWorkItemLabel.value = complaint.selectedWorkItemLabel.value;
      formComplaintTextCtrl.text = complaint.complaintController.text;
      formActionRemarksCtrl.text = complaint.remarksController.text;
      formMoveToWorkList.value = complaint.moveToWorkList.value;
      currentRecordPath.value = '';
      formComplaintAttachments.assignAll(complaint.attachments.map((e) => Map<String, dynamic>.from(e)));

      formWorkItemsList.value = List<Map<String, dynamic>>.from(complaint.workItemsList);
      if (formSelectedWorkGroupId.value.isNotEmpty) {
        fetchWorkItemsForForm(formSelectedWorkGroupId.value);
      }
    }



    // Tab 3: ORM History List
    final RxList<Map<String, dynamic>> orms = <Map<String, dynamic>>[].obs;
    final RxBool isLoadingOrms = false.obs;

    // Tab 4: Preventive Maintenance Checklists
    final RxList<PMChecklistItem> pmChecklist = <PMChecklistItem>[].obs;
    final RxList<PMChecklistItem> deletedPmChecklist = <PMChecklistItem>[].obs;
    final RxBool hasRevertedPmItem = false.obs;
    final RxString activePmRecordId = ''.obs;
    final RxSet<String> fetchedPmWorkItemIds = <String>{}.obs;
    final RxSet<String> fetchedPmWorkItemNames = <String>{}.obs;

    // Tab 4 (Work List): Manual Work Items & Mechanics
    final RxString manualSelectedWorkGroupId = ''.obs;
    final RxString manualSelectedWorkGroupLabel = ''.obs;
    final RxString manualSelectedWorkItemId = ''.obs;
    final RxString manualSelectedWorkItemLabel = ''.obs;
    final TextEditingController manualRemarksCtrl = TextEditingController();
    final RxList<Map<String, dynamic>> manualWorkItems = <Map<String, dynamic>>[].obs;
    final RxBool manualIsLoadingWorkItems = false.obs;
    final RxBool showAddManuallyForm = false.obs;
    final RxBool complaintsCollapsed = true.obs;
    final RxBool pmScheduleCollapsed = true.obs;
    final RxBool manualTasksCollapsed = true.obs;
    final Rxn<ComplaintItem> manualEditingItem = Rxn<ComplaintItem>();
    bool get isManualEditing => manualEditingItem.value != null;

    final RxList<Map<String, dynamic>> assignedMechanics = <Map<String, dynamic>>[].obs;
    final RxList<Map<String, dynamic>> popupMechanicOptions = <Map<String, dynamic>>[].obs;
    final RxBool isLoadingPopupMechanics = false.obs;
    final RxString selectedPopupMechanicId = ''.obs;

    // Tab 5: Material Requirements
    final RxString selectedStoreId = ''.obs;
    final RxList<Map<String, dynamic>> stores = <Map<String, dynamic>>[].obs;
    final RxList<Map<String, dynamic>> itemGroups = <Map<String, dynamic>>[].obs;
    final RxList<Map<String, dynamic>> itemSubGroups = <Map<String, dynamic>>[].obs;
    final RxList<Map<String, dynamic>> filteredItems = <Map<String, dynamic>>[].obs;

    // Form selections for adding parts
    final RxString selectedPartGroupId = ''.obs;
    final RxString selectedPartSubGroupId = ''.obs;
    final RxString selectedPartSubGroupLabel = ''.obs;
    final RxString selectedPartItemId = ''.obs;
    final RxString selectedPartItemLabel = ''.obs;
    final RxInt availablePartQty = 0.obs;
    final TextEditingController requiredPartQtyCtrl = TextEditingController(text: '');
    final TextEditingController partRemarksCtrl = TextEditingController();
    final RxString partUom = ''.obs;
    Map<String, dynamic>? lastSavedPayload;
    final RxString partModel = ''.obs;
    final RxString partManufacturer = ''.obs;

    // Form selections for Stock Status & Inventory Status
    final RxString selectedStockStatusId = ''.obs;
    final RxMap<String, dynamic> selectedStockStatusOption = <String, dynamic>{}.obs;

    final RxString selectedInventoryStatusId = ''.obs;
    final RxMap<String, dynamic> selectedInventoryStatusOption = <String, dynamic>{}.obs;

    final RxList<MaterialRequirementItem> addedMaterials = <MaterialRequirementItem>[].obs;
    final RxMap<String, dynamic> resolvedItemGroup = <String, dynamic>{}.obs;

    // Documents Tab State Variables
    final RxList<String> documentCategories = <String>[].obs;
    final RxBool isLoadingDocumentTypes = false.obs;
    final RxString selectedDocType = ''.obs;
    final TextEditingController docNumberCtrl = TextEditingController();
    final TextEditingController docDescriptionCtrl = TextEditingController();
    final RxList<Map<String, dynamic>> uploadedDocs = <Map<String, dynamic>>[].obs;

    // Material Edit index and helper getter
    final RxnInt editingMaterialIndex = RxnInt();
    bool get isEditingMaterial => editingMaterialIndex.value != null;

    // Driver Counselling variables
    final RxList<Map<String, dynamic>> driverCounsellings = <Map<String, dynamic>>[].obs;
    final RxBool isLoadingCounselling = false.obs;

    // Persistent TextEditingControllers for material prefill fields
    final TextEditingController partManufacturerCtrl = TextEditingController();
    final TextEditingController partModelCtrl = TextEditingController();
    final TextEditingController availablePartQtyCtrl = TextEditingController(text: '0');
    final TextEditingController partUomCtrl = TextEditingController(text: '');


    // Audio Recording State Variables
    final AudioRecorder _audioRecorder = AudioRecorder();
    final AudioPlayer _audioPlayer = AudioPlayer();
    final RxBool isRecording = false.obs;
    final RxString currentRecordPath = ''.obs;
    final RxList<Map<String, dynamic>> formComplaintAttachments = <Map<String, dynamic>>[].obs;

    // Audio Playback Tracking State Variables
    final Rx<Duration> audioDuration = Duration.zero.obs;
    final Rx<Duration> audioPosition = Duration.zero.obs;
    final Rx<PlayerState> audioPlayerState = PlayerState.stopped.obs;
    final RxString currentlyPlayingPath = ''.obs;


    final RxString selectedMaterialWorkItemId = ''.obs;

    final RxString selectedMaterialWorkItemLabel = ''.obs;
    final TextEditingController approvedPartQtyCtrl = TextEditingController(text: '');
    final TextEditingController issuedPartQtyCtrl = TextEditingController(text: '');
    final TextEditingController pendingPartQtyCtrl = TextEditingController(text: '');

    late final PageController pageController;

    @override
    void onInit() {
      super.onInit();
      pageController = PageController(initialPage: currentStep.value);

      // Force audio playback to route to the speaker instead of the earpiece
      try {
        final audioContext = AudioContext(
          android: AudioContextAndroid(
            isSpeakerphoneOn: true,
            stayAwake: true,
            contentType: AndroidContentType.music,
            usageType: AndroidUsageType.media,
            audioFocus: AndroidAudioFocus.gain,
          ),
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.playAndRecord,
            options: {
              AVAudioSessionOptions.defaultToSpeaker,
              AVAudioSessionOptions.mixWithOthers,
            },
          ),
        );
        AudioPlayer.global.setAudioContext(audioContext);
      } catch (e) {
        debugPrint('Error setting global audio context: $e');
      }

      // Listen to audio player streams to update duration, position and state
      _audioPlayer.onDurationChanged.listen((d) {
        audioDuration.value = d;
      });
      _audioPlayer.onPositionChanged.listen((p) {
        audioPosition.value = p;
      });
      _audioPlayer.onPlayerStateChanged.listen((s) {
        audioPlayerState.value = s;
        if (s == PlayerState.completed) {
          audioPosition.value = Duration.zero;
        }
      });

      // Add listeners to dynamically calculate KM Run
      currentKmCtrl.addListener(_calculateKmRun);
      currentKmCtrl.addListener(_onCurrentKmChanged);
      addKmRunCtrl.addListener(_calculateKmRun);
      prevKmReadingCtrl.addListener(_calculateKmRun);
      prevKmReadingCtrl.addListener(() {
        if (currentKmCtrl.text.trim().isNotEmpty) {
          validateCurrentKm();
        }
      });
      currentKmFocusNode.addListener(() {
        if (!currentKmFocusNode.hasFocus) {
          _currentKmDebounceTimer?.cancel();
          validateCurrentKm();
        }
      });

      // Automatically fetch closing KM if Date or Vehicle changes during edit
      ever(vehicleInDate, (DateTime? date) {
        if (date != null &&
            expectedCompletionDate.value != null &&
            expectedCompletionDate.value!.isBefore(date)) {
          expectedCompletionDate.value = date;
        }
        if (!isLoading.value && date != null && selectedVehicleNumber.value.isNotEmpty) {
          onVehicleInDateChanged();
        }
      });

      ever(selectedVehicleNumber, (String? vehicleNum) {
        if (!isLoading.value && vehicleNum != null && vehicleNum.isNotEmpty && vehicleInDate.value != null) {
          onVehicleInDateChanged();
        }
      });



      final args = Get.arguments;
      if (args is String && args.isNotEmpty) {
        jobSheetId.value = args;
        _isEditModeRequested = true;
      } else if (args is Map) {
        jobSheetId.value = args['id']?.toString() ?? args['jobSheetId']?.toString() ?? '';
        final statusArg = args['status']?.toString() ?? '';
        if (statusArg.isNotEmpty) {
          jobSheetStatus.value = statusArg;
        }
        if (jobSheetId.value.isNotEmpty) {
          _isEditModeRequested = true;
        }
      }
      setDefaultStatusValues();
      _bootstrap();
    }

    void setDefaultStatusValues() {
      selectedStockStatusId.value = 'f8111986-8936-44c0-a22d-0bcbbad21479';
      selectedStockStatusOption.value = {
        'id': 'f8111986-8936-44c0-a22d-0bcbbad21479',
        'nameCode': 'Available (AVL)',
      };
      selectedInventoryStatusId.value = 'c1428db2-f80a-4029-b908-cec9f89879b9';
      selectedInventoryStatusOption.value = {
        'id': 'c1428db2-f80a-4029-b908-cec9f89879b9',
        'nameCode': 'New (NEW)',
      };
    }

    @override
    void onClose() {
      currentKmCtrl.removeListener(_calculateKmRun);
      currentKmCtrl.removeListener(_onCurrentKmChanged);
      _currentKmDebounceTimer?.cancel();
      currentKmFocusNode.dispose();
      addKmRunCtrl.removeListener(_calculateKmRun);
      prevKmReadingCtrl.removeListener(_calculateKmRun);

      currentKmCtrl.dispose();
      addKmRunCtrl.dispose();
      prevKmReadingCtrl.dispose();
      kmRunCtrl.dispose();

      approvedPartQtyCtrl.dispose();
      issuedPartQtyCtrl.dispose();
      pendingPartQtyCtrl.dispose();

      partRemarksCtrl.dispose();
      partManufacturerCtrl.dispose();
      partModelCtrl.dispose();
      availablePartQtyCtrl.dispose();
      partUomCtrl.dispose();

      tripSheetNumberCtrl.dispose();
      tripSheetStatusCtrl.dispose();
      lastJobSheetNoCtrl.dispose();
      _audioPlayer.dispose();
      _audioRecorder.dispose();
      super.onClose();
    }

    Future<void> fetchWorkItemsForComplaint(ComplaintItem complaint, String workGroupId) async {
      if (workGroupId.isEmpty) {
        complaint.workItemsList.clear();
        return;
      }
      complaint.isLoadingWorkItems.value = true;
      try {
        final res = await _repository.searchItems({
          'page': 1,
          'limit': 100,
          'sortBy': 'nameCode',
          'sortOrder': 'asc',
          'filters': {
            'itemSubGroupId': {'equals': workGroupId},
            'goodsService': {
              'codeValue': {'equals': 'Services'},
            },
          },
        });
        if (res is Map && res['status'] == 'success') {
          final list = res['data']?['data'];
          if (list is List) {
            complaint.workItemsList.value = list
                .map((e) => Map<String, dynamic>.from(e))
                .toList();
          }
        }
      } catch (e) {
        debugPrint('Error fetching work items for complaint: $e');
      } finally {
        complaint.isLoadingWorkItems.value = false;
      }
    }

    void _calculateKmRun() {
      if (currentKmCtrl.text.isEmpty && addKmRunCtrl.text.isEmpty) {
        kmRunCtrl.text = '';
        return;
      }
      final currentKm = int.tryParse(currentKmCtrl.text) ?? 0;
      final addKm = int.tryParse(addKmRunCtrl.text) ?? 0;
      final prevKm = int.tryParse(prevKmReadingCtrl.text) ?? 0;

      final run = (currentKm + addKm) - prevKm;
      final newText = run > 0 ? run.toString() : '';
      if (kmRunCtrl.text != newText) {
        kmRunCtrl.text = newText;
      }
    }

    void validateCurrentKm() {
      final text = currentKmCtrl.text.trim();
      if (text.isEmpty) {
        currentKmError.value = null;
        return;
      }
      final currentKm = int.tryParse(text);
      final prevKm = int.tryParse(prevKmReadingCtrl.text.trim()) ?? 0;
      if (currentKm != null && prevKm > 0 && currentKm < prevKm) {
        currentKmError.value = 'Current KM cannot be less than last KM ($prevKm)';
      } else {
        currentKmError.value = null;
      }
    }

    void _onCurrentKmChanged() {
      _currentKmDebounceTimer?.cancel();
      final text = currentKmCtrl.text.trim();
      if (text.isEmpty) {
        currentKmError.value = null;
        return;
      }
      final currentKm = int.tryParse(text);
      final prevKm = int.tryParse(prevKmReadingCtrl.text.trim()) ?? 0;
      if (currentKm != null && prevKm > 0 && currentKm >= prevKm) {
        currentKmError.value = null;
      } else {
        currentKmError.value = null;
        _currentKmDebounceTimer = Timer(const Duration(milliseconds: 500), () {
          validateCurrentKm();
        });
      }
    }

    Future<void> _fetchSingleVendor(String vendorId) async {
      if (vendorId.isEmpty) return;
      try {
        final res = await _repository.searchVendors({
          'page': 1,
          'limit': 1,
          'filters': {
            'id': {'equals': vendorId}
          }
        });
        if (res is Map && res['status'] == 'success') {
          final list = res['data']?['data'];
          if (list is List && list.isNotEmpty) {
            selectedWorkshopVendorName.value =
                list.first['nameCode']?.toString() ??
                    list.first['vendorName']?.toString() ??
                    '';
          }
        }
      } catch (_) {}
    }

    // Add these helper methods inside the controller class:
    Future<void> _fetchSingleJobSheetType(String typeId) async {
      try {
        final res = await _repository.searchGeneralCodes({
          'page': 1,
          'limit': 1,
          'filters': {
            'id': {'equals': typeId}
          }
        });
        if (res is Map && res['status'] == 'success') {
          final list = res['data']?['data'];
          if (list is List && list.isNotEmpty) {
            selectedJobSheetTypeLabel.value = list.first['codeValue']?.toString() ?? '';
          }
        }
      } catch (_) {}
    }

    Future<void> _fetchSingleStore(String storeId) async {
      try {
        final res = await _repository.searchStores({
          'page': 1,
          'limit': 1,
          'filters': {
            'id': storeId
          }
        });
        if (res is Map && res['status'] == 'success') {
          final list = res['data']?['data'];
          if (list is List && list.isNotEmpty) {
            selectedStoreName.value = list.first['storeName']?.toString() ?? '';
          }
        }
      } catch (_) {}
    }

    void goToStep(int step) {
      if (step >= 0 && step <= 8) {
        currentStep.value = step;

        // Lazy-load step data when navigating
        // if (step == 3) {
        //   fetchPmChecklistAndHistory();
        // }
        if (step == 4) {
          fetchMaterialsAgainstJobSheet();
        }
        if (step == 5) {
          fetchActiveToolsByVehicle();
        }
        if (step == 6) {
          fetchDocumentTypes();
        }

        if (pageController.hasClients) {
          pageController.animateToPage(
            step,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
      }
    }

    Future<void> _bootstrap() async {
      isLoading.value = true;
      try {
        // Reset state lists to prevent memory carry-over from previous forms
        uploadedDocs.clear();
        complaints.clear();
        pmChecklist.clear();
        deletedPmChecklist.clear();
        fetchedPmWorkItemIds.clear();
        fetchedPmWorkItemNames.clear();
        hasRevertedPmItem.value = false;
        addedMaterials.clear();
        assignedMechanics.clear();

        final branchId = await StorageHelper.getSelectedBranchId();
        if (branchId != null) {
          activeBranchIdFromStorage.value = branchId;
        }

        await Future.wait([
          _fetchLocations(),
          _fetchWorkGroups(),
          resolveItemGroupAndFetchSubGroups(),
        ]);

        if (isEditMode) {
          await _fetchAndPopulateRecord(jobSheetId.value);
        } else {
          if (selectedLocationId.value.isNotEmpty) {
            await fetchStoresForLocation(selectedLocationId.value);
          }
        }
        // Capture the initial form state after bootstrap and population
        lastSavedPayload = buildPayload();
      } catch (e) {
        debugPrint('Bootstrap error: $e');
      } finally {
        isLoading.value = false;
      }
    }

    Future<void> _refreshAttachmentsFromServer() async {
      if (jobSheetId.value.isEmpty) return;
      try {
        final response = await _repository.fetchJobSheetDetailsCustom(
            jobSheetId.value,
            {
              "include": {
                "attachments": true
              }
            }
        );
        if (response is Map && response['status'] == 'success') {
          final detail = response['data']?['data'] ?? response['data'];
          if (detail != null) {
            final attachmentsList = detail['attachments'] as List? ?? [];
            debugPrint('=== [DEBUG] REFRESH ATTACHMENTS - SERVER LIST: ===');
            _printLongString(jsonEncode(attachmentsList));

            final alreadyUsedIds = uploadedDocs
                .map((d) => d['id']?.toString())
                .where((id) => id != null && id.isNotEmpty)
                .toSet();

            for (var doc in uploadedDocs) {
              if (doc['id'] == null) {
                final originalName = doc['fileName']?.toString() ?? '';
                final baseName = originalName.contains('.')
                    ? originalName.substring(0, originalName.lastIndexOf('.'))
                    : originalName;
                final uniqueId = doc['uniqueId']?.toString() ?? '';
                final cat = doc['category']?.toString() ?? '';

                debugPrint('=== [DEBUG] REFRESH ATTACHMENTS - SEARCHING FOR uniqueId: "$uniqueId", baseName: "$baseName" ===');

                // Find matching attachment from server
                final match = attachmentsList.firstWhereOrNull((att) {
                  if (att is! Map) return false;
                  final attId = att['id']?.toString();
                  if (attId == null || alreadyUsedIds.contains(attId)) return false;
                  final url = att['attachmentUrl']?.toString() ?? '';
                  final docType = att['documentType']?.toString() ?? '';

                  final matchesUrl = (uniqueId.isNotEmpty && url.contains(uniqueId)) ||
                      (baseName.isNotEmpty && url.contains(baseName));
                  final matchesMeta = cat.isNotEmpty && docType.toLowerCase() == cat.toLowerCase();

                  return matchesUrl || matchesMeta;
                });

                debugPrint('=== [DEBUG] REFRESH ATTACHMENTS - MATCH RESULT: ${jsonEncode(match)} ===');

                if (match != null) {
                  final attId = match['id']?.toString();
                  doc['id'] = attId;
                  if (attId != null) alreadyUsedIds.add(attId);
                  doc['isUploaded'] = true;
                  final serverUrl = match['signedUrl']?.toString() ?? '';
                  if (serverUrl.startsWith('http')) {
                    doc['filePath'] = serverUrl;
                  }
                }
              }
            }
            // Reactive update of the file list
            uploadedDocs.refresh();
          }
        }
      } catch (e) {
        debugPrint('Error refreshing attachments from server: $e');
      }
    }


    Future<void> _fetchSingleLocation(String locationId) async {
      try {
        final res = await _repository.searchLocations({
          'page': 1,
          'limit': 1,
          'filters': {
            'id': locationId
          },
          'include': {
            'company': {
              'select': {'name': true}
            }
          }
        });
        if (res is Map && res['status'] == 'success') {
          final list = res['data']?['data'];
          if (list is List && list.isNotEmpty) {
            final item = list.first;
            final branchName = item['branchName']?.toString() ?? item['name']?.toString() ?? '';
            final branchCode = item['branchCode']?.toString() ?? '';
            if (branchName.isNotEmpty && branchCode.isNotEmpty) {
              selectedLocationName.value = '$branchName ($branchCode)';
            } else if (branchName.isNotEmpty) {
              selectedLocationName.value = branchName;
            } else if (branchCode.isNotEmpty) {
              selectedLocationName.value = branchCode;
            } else {
              selectedLocationName.value = item['nameCode']?.toString() ?? '';
            }
          }
        }
      } catch (_) {}
    }

    Future<void> onLocationSelected(String locationId, [String locationName = '']) async {
      if (isStep1Disabled) return;
      selectedLocationId.value = locationId;
      if (locationName.isNotEmpty) {
        selectedLocationName.value = locationName;
      }
      selectedLocationId.value = locationId;
      selectedMainStoreId.value = '';
      selectedStoreId.value = '';
      await fetchStoresForLocation(locationId);
    }

    Future<void> fetchStoresForLocation(String locationId) async {
      if (locationId.isEmpty) {
        stores.clear();
        return;
      }
      try {
        final res = await _repository.searchStores({
          "page": 1,
          "limit": 25,
          "sortBy": "createdAt",
          "sortOrder": "desc",
          "filters": {
            "locationId": locationId
          },
          "include": {
            "contactPerson": {
              "select": {"nameCode": true}
            },
            "location": {
              "select": {"nameCode": true}
            }
          }
        });
        if (res is Map && res['status'] == 'success') {
          final list = res['data']?['data'];
          if (list is List) {
            stores.value = list.map((e) => Map<String, dynamic>.from(e)).toList();
          }
        }
      } catch (e) {
        debugPrint('Error fetching stores for location: $e');
      }
    }

    // --- API Dropdown Fetching Functions ---

    Future<void> _fetchLocations() async {
      try {
        // 1. Read User Session Data from local storage
        final userData = await StorageHelper.getUserData();
        if (userData != null && userData.userCompany != null) {
          final List<Map<String, dynamic>> loadedLocations = [];
          final Set<String> uniqueBranchIds = {};

          // 2. Iterate through authorized companies and their branches
          for (final company in userData.userCompany!) {
            final companyName = company.company?.name ?? '';
            if (company.userBranch != null) {
              for (final userBranch in company.userBranch!) {
                final branchId = userBranch.branchId;
                final branchName = userBranch.branch?.branchName;
                final branchCode = userBranch.branch?.branchCode;
                final displayBranch = (branchCode != null && branchCode.isNotEmpty) ? branchCode : branchName;

                if (branchId != null && (branchName != null || branchCode != null)) {
                  // Deduplicate branch options
                  if (uniqueBranchIds.contains(branchId)) continue;
                  uniqueBranchIds.add(branchId);

                  // 3. Build option label: "BranchName (BranchCode)" (e.g. Gurgaon (GGN))
                  final String label;
                  if (branchName != null && branchName.isNotEmpty && branchCode != null && branchCode.isNotEmpty) {
                    label = '$branchName ($branchCode)';
                  } else if (branchName != null && branchName.isNotEmpty) {
                    label = branchName;
                  } else if (branchCode != null && branchCode.isNotEmpty) {
                    label = branchCode;
                  } else {
                    label = displayBranch ?? '';
                  }

                  loadedLocations.add({
                    'id': branchId,
                    'locationName': label,
                  });
                }
              }
            }
          }

          locations.value = loadedLocations;

          // 4. Pre-fill with the currently active Branch selected in the app's top bar
          if (!isEditMode) {
            final activeBranchId = await StorageHelper.getSelectedBranchId();
            if (activeBranchId != null && activeBranchId.isNotEmpty) {
              final match = loadedLocations.firstWhere(
                    (l) => l['id'] == activeBranchId,
                orElse: () => <String, dynamic>{},
              );
              if (match.isNotEmpty) {
                selectedLocationId.value = activeBranchId;
                selectedLocationName.value = match['locationName']?.toString() ?? '';
                await fetchStoresForLocation(activeBranchId);
              }
            }
          }
        }
      } catch (e) {
        debugPrint('Error loading local locations: $e');
      }
    }

    Future<void> _fetchSingleSupervisor(String userId) async {
      if (userId.isEmpty) return;
      try {
        final res = await _repository.searchUsers({
          'page': 1,
          'limit': 1,
          'filters': {
            'id': {'equals': userId}
          }
        });
        if (res is Map && res['status'] == 'success') {
          final list = res['data']?['data'];
          if (list is List && list.isNotEmpty) {
            selectedSupervisorName.value = list.first['nameCode']?.toString() ?? list.first['name']?.toString() ?? '';
          }
        }
      } catch (_) {}
    }

    Future<void> _fetchSingleTyreSupervisor(String userId) async {
      if (userId.isEmpty) return;
      try {
        final res = await _repository.searchUsers({
          'page': 1,
          'limit': 1,
          'filters': {
            'id': {'equals': userId}
          }
        });
        if (res is Map && res['status'] == 'success') {
          final list = res['data']?['data'];
          if (list is List && list.isNotEmpty) {
            selectedTyreSupervisorName.value = list.first['nameCode']?.toString() ?? list.first['name']?.toString() ?? '';
          }
        }
      } catch (_) {}
    }



    Future<void> fetchRolesFromProcessLevels() async {
      try {
        final res = await _repository.searchProcessLevels({
          "page": 1,
          "limit": 10,
          "sortBy": "createdAt",
          "sortOrder": "desc",
          "filters": {
            "parameterName": {
              "in": ["Fleet-Maintenance-Supervisor-Role", "Tyre-Supervisor-Role"]
            }
          }
        });
        if (res is Map && res['status'] == 'success') {
          final list = res['data']?['data'];
          if (list is List) {
            for (final item in list) {
              final paramName = item['parameterName']?.toString();
              final paramValue = item['parameterValue']?.toString();
              if (paramName == 'Fleet-Maintenance-Supervisor-Role' && paramValue != null) {
                supervisorRoleName.value = paramValue;
              } else if (paramName == 'Tyre-Supervisor-Role' && paramValue != null) {
                tyreSupervisorRoleName.value = paramValue;
              }
            }
          }
        }
      } catch (e) {
        debugPrint('Error fetching roles from processLevel: $e');
      }
    }

    Future<void> _fetchVehicles() async {
      try {
        final res = await _repository.searchTripSheets({
          'page': 1,
          'limit': 100,
          'sortBy': 'vehicle.vehicleNumber',
          'sortOrder': 'asc',
          'filters': {'toDate': null},
          'include': {
            'vehicle': {
              'select': {
                'id': true,
                'vehicleNumber': true,
                'initialKm': true,
                'gpsLastLocation': true,
                'totalTyres': true,
                'registrationDate': true,
                'modelId': true,
                'makeId': true,
                'model': {
                  'select': {
                    'id': true,
                    'modelName': true
                  }
                },
                'make': {
                  'select': {
                    'nameCode': true,
                    'id': true
                  }
                }
              }
            },
            'driver': {
              'select': {
                'nameCode': true,
                'id': true,
                "licenseNumber": true
              }
            },
            'status': {
              'select': {
                'codeValue': true
              }
            },
            'trips': {
              'select': {
                'id': true,
                'endDate': true,
                'startDate': true
              }
            }
          }
        });
        if (res is Map && res['status'] == 'success') {
          vehicles.value = (res['data']?['data'] as List? ?? []).map((e) => Map<String, dynamic>.from(e)).toList();
        }
      } catch (_) {}
    }

    Future<void> _fetchSupervisors() async {
      try {
        // 1. Fetch Maintenance Supervisors using your exact payload
        final resSup = await _repository.searchEmployees({
          'page': 1,
          'limit': 100,
          'sortBy': 'nameCode',
          'sortOrder': 'asc',
          'filters': {
            'designation': {'codeValue': 'MaintainanceSuperviser'}
          }
        });
        if (resSup is Map && resSup['status'] == 'success') {
          supervisors.value = (resSup['data']?['data'] as List? ?? []).map((e) => Map<String, dynamic>.from(e)).toList();
        }

        // 2. Fetch Tyre Supervisors using your exact payload
        final resTyre = await _repository.searchEmployees({
          'page': 1,
          'limit': 100,
          'sortBy': 'nameCode',
          'sortOrder': 'asc',
          'filters': {
            'designation': {'codeValue': 'TyreSuperviser'} // <-- Exact requested payload
          }
        });
        if (resTyre is Map && resTyre['status'] == 'success') {
          tyreSupervisors.value = (resTyre['data']?['data'] as List? ?? []).map((e) => Map<String, dynamic>.from(e)).toList();
        } else {
          // Fallback to all employees if no specific Tyre Supervisors exist
          final resAll = await _repository.searchEmployees({
            'page': 1,
            'limit': 100,
            'sortBy': 'nameCode',
            'sortOrder': 'asc'
          });
          if (resAll is Map && resAll['status'] == 'success') {
            tyreSupervisors.value = (resAll['data']?['data'] as List? ?? []).map((e) => Map<String, dynamic>.from(e)).toList();
          }
        }
      } catch (e) {
        debugPrint('Error loading supervisors: $e');
      }
    }

    Future<void> _fetchWorkGroups() async {
      try {
        final res = await _repository.searchItemSubGroups({
          "sortOrder": "asc",
          "sortBy": "nameCode",
          "page": 1,
          "limit": 100,
          "select": {
            "id": true,
            "itemSubGroupName": true,
            "nameCode": true,
            "itemGroup": {
              "select": {
                "itemGroupName": true,
              },
            },
          },
          "filters": {
            "itemGroup": {
              "itemGroupName": "Fleet Maintenance",
            },
          },
        });
        if (res is Map && res['status'] == 'success') {
          workGroups.value = (res['data']?['data'] as List? ?? []).map((e) => Map<String, dynamic>.from(e)).toList();
        }
      } catch (_) {}
    }

    /*
          "page": 0,
          "limit": 25,
          "select": {
            "id": true,
            "itemWorkGroupMasterId": true,
            "itemWorkSubGroup": {
              "select": {
                "id": true,
                "codeType": true,
                "codeValue": true
              }
            }
          },
          "filters": {
            "itemWorkGroupMaster": {
              "itemWorkGroup": {
                "codeValue": "Fleet Maintenance"
              }
            }
          }
        });
        if (res is Map && res['status'] == 'success') {
          workGroups.value = (res['data']?['data'] as List? ?? []).map((e) => Map<String, dynamic>.from(e)).toList();
        }
      } catch (_) {}
    }

    */
    Future<void> _fetchStores() async {
      try {
        final res = await _repository.searchStores({'page': 1, 'limit': 100});
        if (res is Map && res['status'] == 'success') {
          stores.value = (res['data']?['data'] as List? ?? []).map((e) => Map<String, dynamic>.from(e)).toList();
        }
      } catch (_) {}
    }

    Future<void> _fetchItemGroups() async {
      try {
        final res = await _repository.searchItemGroups({'page': 1, 'limit': 100});
        if (res is Map && res['status'] == 'success') {
          itemGroups.value = (res['data']?['data'] as List? ?? []).map((e) => Map<String, dynamic>.from(e)).toList();
        }
      } catch (_) {}
    }

    Future<void> resolveItemGroupAndFetchSubGroups() async {
      String? itemGroupParamVal;
      try {
        final plPayload = {
          "page": 1,
          "limit": 1,
          "sortBy": "createdAt",
          "sortOrder": "desc",
          "select": {
            "id": true,
            "parameterName": true,
            "parameterValue": true
          },
          "filters": {
            "parameterName": "Fleet-Maintenance-Item-Group"
          }
        };
        final plRes = await _repository.searchProcessLevels(plPayload);
        if (plRes is Map && plRes['status'] == 'success') {
          final list = plRes['data']?['data'] as List? ?? [];
          if (list.isNotEmpty) {
            itemGroupParamVal = list[0]['parameterValue']?.toString();
          }
        }
      } catch (e) {
        debugPrint('Error fetching Fleet-Maintenance-Item-Group process level: $e');
      }

      if (itemGroupParamVal == null || itemGroupParamVal.isEmpty) {
        itemGroupParamVal = "Fleet Maintenance"; // fallback
      }

      String? itemGroupId;
      try {
        final igPayload = {
          "page": 1,
          "limit": 1,
          "sortBy": "nameCode",
          "sortOrder": "asc",
          "filters": {
            "nameCode": {
              "contains": itemGroupParamVal
            }
          }
        };
        final igRes = await _repository.searchItemGroups(igPayload);
        if (igRes is Map && igRes['status'] == 'success') {
          final list = igRes['data']?['data'] as List? ?? [];
          if (list.isNotEmpty) {
            resolvedItemGroup.value = Map<String, dynamic>.from(list[0]);
            itemGroupId = list[0]['id']?.toString();
          }
        }
      } catch (e) {
        debugPrint('Error fetching itemGroup for Fleet Maintenance: $e');
      }

      if (itemGroupId != null && itemGroupId.isNotEmpty) {
        selectedPartGroupId.value = itemGroupId;
        await onItemGroupChanged(itemGroupId);
      }
    }

    Future<void> onItemGroupChanged(String? groupId) async {
      if (groupId == null) return;
      selectedPartGroupId.value = groupId;
      selectedPartSubGroupId.value = '';
      selectedPartItemId.value = '';
      itemSubGroups.clear();
      filteredItems.clear();
      availablePartQty.value = 0;

      try {
        final res = await _repository.searchItemSubGroups({
          'page': 1,
          'limit': 100,
          'sortBy': 'nameCode',
          'sortOrder': 'asc',
          'filters': {'itemGroupId': groupId}
        });
        if (res is Map && res['status'] == 'success') {
          itemSubGroups.value = (res['data']?['data'] as List? ?? []).map((e) => Map<String, dynamic>.from(e)).toList();
        }
      } catch (e) {
        debugPrint('Error loading sub groups: $e');
      }
    }

    Future<void> onItemSubGroupChanged(String? subGroupId) async {
      if (subGroupId == null) return;
      selectedPartSubGroupId.value = subGroupId;
      selectedPartItemId.value = '';
      filteredItems.clear();
      availablePartQty.value = 0;

      try {
        final res = await _repository.searchItems({
          'page': 1,
          'limit': 100,
          'sortBy': 'nameCode',
          'sortOrder': 'asc',
          'select': {
            'id': true,
            'nameCode': true,
            'itemName': true,
            'itemCode': true,
            'uom': true,
            'make': {
              'select': {'nameCode': true}
            },
            'model': {
              'select': {'modelName': true}
            }
          },
          'filters': {'itemSubGroupId': subGroupId}
        });
        if (res is Map && res['status'] == 'success') {
          filteredItems.value = (res['data']?['data'] as List? ?? []).map((e) => Map<String, dynamic>.from(e)).toList();
        }
      } catch (e) {
        debugPrint('Error loading items: $e');
      }
    }

    Future<void> onItemCodeChanged(String? itemId) async {
      selectedStoreId.value = selectedMainStoreId.value;
      if (itemId == null || itemId.isEmpty) {
        selectedPartItemId.value = '';
        availablePartQty.value = 0;
        partModel.value = '';
        partManufacturer.value = '';
        partUom.value = '';
        approvedPartQtyCtrl.text = '';
        issuedPartQtyCtrl.text = '';
        pendingPartQtyCtrl.text = '';
        requiredPartQtyCtrl.text = '';
        setDefaultStatusValues();
        return;
      }
      selectedPartItemId.value = itemId;

      final item = filteredItems.firstWhereOrNull((i) => i['id']?.toString() == itemId);
      if (item != null) {
        final modelObj = item['model'] ?? {};
        final makeObj = item['make'] ?? {};

        partModel.value = modelObj['modelName']?.toString() ?? item['partModel']?.toString() ?? '-';
        partManufacturer.value = makeObj['nameCode']?.toString() ?? makeObj['name']?.toString() ?? '-';
        partUom.value = item['uom']?.toString() ?? 'QTY';

        requiredPartQtyCtrl.text = '1';
        approvedPartQtyCtrl.text = '0';
        issuedPartQtyCtrl.text = '0';
        pendingPartQtyCtrl.text = '0';
      }

      // Set default dropdown states and fetch inventory when item code changes
      setDefaultStatusValues();
      fetchOnHandInventory();
    }

    // Fetch stock level from OnHandInventory based on the selected Status IDs
    Future<void> fetchOnHandInventory() async {
      if (selectedPartItemId.value.isEmpty ||
          selectedLocationId.value.isEmpty ||
          selectedStoreId.value.isEmpty ||
          selectedInventoryStatusId.value.isEmpty) {
        availablePartQty.value = 0;
        return;
      }

      try {
        final payload = {
          'page': 1,
          'limit': 25,
          'sortBy': 'locationId',
          'sortOrder': 'desc',
          'select': {
            'id': true,
            'item': {
              'select': {'nameCode': true, 'id': true, 'itemId': true}
            },
            'stockQty': true,
            'uom': true,
            'stockStatus': {
              'select': {'id': true, 'nameCode': true}
            },
            'inventoryStatus': {
              'select': {'id': true, 'nameCode': true}
            },
            'totalValue': true,
            'onHandInventoryLot': {
              'select': {'totalValue': true}
            }
          },
          'filters': {
            'stockStatus': {
              'code': 'AVL'
            },
            'locationId': selectedLocationId.value,
            'storeId': selectedStoreId.value,
            'itemId': selectedPartItemId.value,
            'itemSubGroupId': selectedPartSubGroupId.value,
            'inventoryStatusId': selectedInventoryStatusId.value,
          }
        };

        debugPrint('==================== ON HAND INVENTORY API CALL ====================');
        debugPrint('URL: ${Endpoints.searchOnHandInventory()}');
        debugPrint('PAYLOAD: ${jsonEncode(payload)}');

        final res = await _repository.searchOnHandInventory(payload);

        // Chunked printing to avoid Logcat truncation
        final String jsonResponse = jsonEncode(res);
        debugPrint('RESPONSE:');
        for (int i = 0; i < jsonResponse.length; i += 800) {
          final end = (i + 800 < jsonResponse.length) ? i + 800 : jsonResponse.length;
          debugPrint(jsonResponse.substring(i, end));
        }
        debugPrint('===================================================================');

        if (res is Map && res['status'] == 'success') {
          final list = res['data']?['data'] as List? ?? [];
          if (list.isNotEmpty) {
            final firstItem = list.first;
            availablePartQty.value = int.tryParse(firstItem['stockQty']?.toString() ?? '0') ?? 0;

            // Pick the stockStatus id & nameCode from the OnHandInventory response
            if (firstItem['stockStatus'] is Map && firstItem['stockStatus']['id'] != null) {
              final ss = firstItem['stockStatus'];
              selectedStockStatusId.value = ss['id'].toString();
              selectedStockStatusOption.value = {
                'id': ss['id'].toString(),
                'nameCode': ss['nameCode']?.toString() ?? 'Available (AVL)',
              };
            }
          } else {
            availablePartQty.value = 0;
          }
        } else {
          availablePartQty.value = 0;
        }
      } catch (e) {
        debugPrint('Error searching OnHandInventory: $e');
        availablePartQty.value = 0;
      }

      // If Required Qty is empty, default to 1 for convenience
      if (requiredPartQtyCtrl.text.trim().isEmpty) {
        requiredPartQtyCtrl.text = '1';
      }
    }

    void onStockStatusChanged(String? val, Map<String, dynamic>? optionData) {
      selectedStockStatusId.value = val ?? '';
      selectedStockStatusOption.value = optionData ?? {};
      fetchOnHandInventory();
    }

    void onInventoryStatusChanged(String? val, Map<String, dynamic>? optionData) {
      selectedInventoryStatusId.value = val ?? '';
      selectedInventoryStatusOption.value = optionData ?? {};
      fetchOnHandInventory();
    }

    // Fetch latest job sheet date, then query matching driver counselling records
    Future<void> fetchDriverCounselling() async {
      if (selectedVehicleId.value.isEmpty || selectedVehicleNumber.value.isEmpty) {
        driverCounsellings.clear();
        return;
      }

      isLoadingCounselling.value = true;
      try {
        // 1. Fetch last work items to get the last job sheet date
        String? lastJobSheetDate;
        try {
          final workItemsRes = await _repository.searchWorkItems({
            "page": 1,
            "limit": 1,
            "sortBy": "currentDate",
            "sortOrder": "desc",
            "select": {
              "jobSheetId": true,
              "jobSheet": {
                "select": {"jobSheetNumber": true}
              },
              "kmReading": true,
              "currentDate": true
            },
            "filters": {
              "vehicleId": selectedVehicleId.value
            }
          });

          if (workItemsRes is Map && workItemsRes['status'] == 'success') {
            final list = workItemsRes['data']?['data'] as List? ?? [];
            if (list.isNotEmpty) {
              lastJobSheetDate = list.first['currentDate']?.toString();
            }
          }
        } catch (e) {
          debugPrint('Error fetching last job sheet date for counselling: $e');
        }

        // If no previous job sheet date is found, default to 30 days ago
        DateTime gteDate = lastJobSheetDate != null
            ? (DateTime.tryParse(lastJobSheetDate) ?? DateTime.now().subtract(const Duration(days: 30)))
            : DateTime.now().subtract(const Duration(days: 30));

        final lteStr = DateTime.now().toUtc().toIso8601String();
        final gteStr = gteDate.toUtc().toIso8601String();

        // 2. Fetch driver counselling records
        final payload = {
          "page": 1,
          "limit": 50,
          "sortBy": "createdAt",
          "sortOrder": "desc",
          "select": {
            "id": true,
            "counceillingDate": true,
            "docNumber": true,
            "fleetName": true,
            "segmentName": true,
            "fleetSupervisorName": true,
            "fleetSupervisorRemarks": true,
            "docType": {
              "select": {"codeValue": true}
            },
            "driver": {
              "select": {"nameCode": true}
            }
          },
          "filters": {
            "counceillingDate": {
              "lte": lteStr,
              "gte": gteStr
            },
            "vehicle": {
              "vehicleNumber": selectedVehicleNumber.value
            }
          }
        };

        final res = await _repository.searchDriverCounselling(payload);

        if (res is Map && res['status'] == 'success') {
          final list = res['data']?['data'] as List? ?? [];
          driverCounsellings.assignAll(list.map((e) => Map<String, dynamic>.from(e)).toList());
        } else {
          driverCounsellings.clear();
        }
      } catch (e) {
        debugPrint('Error fetching driver counselling: $e');
        driverCounsellings.clear();
      } finally {
        isLoadingCounselling.value = false;
      }
    }

    void addComplaint() {
      complaints.add(ComplaintItem());
    }

    void removeComplaint(int idx) {
      if (idx < 0 || idx >= complaints.length) return;
      complaints.removeAt(idx);
    }

    bool addPartMaterial() {
      selectedStoreId.value = selectedMainStoreId.value; // Sync with Tab 1 Store
      if (selectedStoreId.value.isEmpty || selectedPartItemId.value.isEmpty) {
        showCommonDialog(title: 'Error', message: 'Please select a Store on Tab 1 and a Material first', isError: true);
        return false;
      }


      // Ensure Stock Status is populated
      if (selectedStockStatusId.value.isEmpty) {
        selectedStockStatusId.value = 'f8111986-8936-44c0-a22d-0bcbbad21479';
        selectedStockStatusOption.value = {
          'id': 'f8111986-8936-44c0-a22d-0bcbbad21479',
          'nameCode': 'Available (AVL)',
        };
      }

      // Add Inventory Status validation
      if (selectedInventoryStatusId.value.isEmpty) {
        showCommonDialog(title: 'Required Field', message: 'Inventory Status is required.', isError: true);
        return false;
      }

      final storeObj = stores.firstWhereOrNull((s) => s['id']?.toString() == selectedStoreId.value);
      final groupObj = resolvedItemGroup;
      final subObj = itemSubGroups.firstWhereOrNull((s) => s['id']?.toString() == selectedPartSubGroupId.value);
      final itemObj = filteredItems.firstWhereOrNull((i) => i['id']?.toString() == selectedPartItemId.value);

      final newItem = MaterialRequirementItem(
        id: isEditingMaterial ? addedMaterials[editingMaterialIndex.value!].id : null,
        lineNo: isEditingMaterial ? addedMaterials[editingMaterialIndex.value!].lineNo : null,
        storeId: selectedStoreId.value,
        storeName: storeObj?['storeName'] ?? '-',
        itemGroupId: selectedPartGroupId.value,
        itemGroupName: groupObj['nameCode'] ?? groupObj['itemGroupName'] ?? 'Fleet Maintenance',
        itemSubGroupId: selectedPartSubGroupId.value,
        itemSubGroupName: selectedPartSubGroupLabel.value.isNotEmpty
            ? selectedPartSubGroupLabel.value
            : (subObj?['nameCode'] ?? subObj?['itemSubGroupName'] ?? '-'),
        itemId: selectedPartItemId.value,
        itemNameCode: selectedPartItemLabel.value.isNotEmpty
            ? selectedPartItemLabel.value
            : (itemObj?['nameCode'] ?? '-'),
        availableQty: availablePartQty.value,
        requiredQty: int.tryParse(requiredPartQtyCtrl.text) ?? 1,
        approvedQty: isEditingMaterial ? addedMaterials[editingMaterialIndex.value!].approvedQty : 0,
        issuedQty: isEditingMaterial ? addedMaterials[editingMaterialIndex.value!].issuedQty : 0,
        pendingQty: isEditingMaterial ? addedMaterials[editingMaterialIndex.value!].pendingQty : 0,
        uom: partUom.value,
        remarks: partRemarksCtrl.text,
        make: partManufacturer.value == '-' ? null : partManufacturer.value,
        model: partModel.value == '-' ? null : partModel.value,
        stockStatusId: selectedStockStatusId.value,
        stockStatusName: selectedStockStatusOption['nameCode']?.toString(),
        inventoryStatusId: selectedInventoryStatusId.value,
        inventoryStatusName: selectedInventoryStatusOption['nameCode']?.toString(),
        returnedQty: isEditingMaterial ? addedMaterials[editingMaterialIndex.value!].returnedQty : 0,
        consumedQty: isEditingMaterial ? addedMaterials[editingMaterialIndex.value!].consumedQty : 0,
        toBeReturned: isEditingMaterial ? addedMaterials[editingMaterialIndex.value!].toBeReturned : 0,
        totalAmount: isEditingMaterial ? addedMaterials[editingMaterialIndex.value!].totalAmount : 0,
      );

      if (isEditingMaterial) {
        addedMaterials[editingMaterialIndex.value!] = newItem;
        editingMaterialIndex.value = null;
      } else {
        addedMaterials.add(newItem);
      }

      selectedPartSubGroupId.value = '';
      selectedPartItemId.value = '';
      availablePartQty.value = 0;
      availablePartQtyCtrl.text = '';
      requiredPartQtyCtrl.text = '';
      partRemarksCtrl.clear();
      partModelCtrl.text = '';
      partManufacturerCtrl.text = '';
      partUomCtrl.text = '';
      partModel.value = '';
      partManufacturer.value = '';
      partUom.value = '';
      approvedPartQtyCtrl.text = '';
      issuedPartQtyCtrl.text = '';
      pendingPartQtyCtrl.text = '';
      setDefaultStatusValues();

      return true;
    }

    void removeAddedMaterial(int idx) {
      if (idx >= 0 && idx < addedMaterials.length) {
        final item = addedMaterials[idx];
        if (item.issuedQty > 0 || item.returnedQty > 0 || item.consumedQty > 0) {
          showCommonDialog(
            title: 'Cannot Delete',
            message: 'Issued materials cannot be deleted.',
            isError: true,
          );
          return;
        }
        addedMaterials.removeAt(idx);
      }
    }


    void clearMaterialForm() {
      editingMaterialIndex.value = null;
      selectedPartSubGroupId.value = '';
      selectedPartSubGroupLabel.value = '';
      selectedPartItemId.value = '';
      selectedPartItemLabel.value = '';
      availablePartQty.value = 0;
      availablePartQtyCtrl.text = '';
      requiredPartQtyCtrl.text = '';
      partRemarksCtrl.clear();
      partModelCtrl.text = '';
      partManufacturerCtrl.text = '';
      partUomCtrl.text = '';
      partModel.value = '';
      partManufacturer.value = '';
      partUom.value = '';
      approvedPartQtyCtrl.text = '';
      issuedPartQtyCtrl.text = '';
      pendingPartQtyCtrl.text = '';
      setDefaultStatusValues();
    }

    Future<void> startRecording() async {
      try {
        if (await _audioRecorder.hasPermission()) {
          final directory = await getApplicationDocumentsDirectory();
          final String filePath = '${directory.path}/audio_${DateTime.now().millisecondsSinceEpoch}.wav';

          await _audioRecorder.start(
            const RecordConfig(
              encoder: AudioEncoder.wav,
              sampleRate: 16000,
              numChannels: 1,
            ),
            path: filePath,
          );
          isRecording.value = true;
          currentRecordPath.value = filePath;
        }
      } catch (e) {
        debugPrint('Start recording error: $e');
      }
    }

    Future<void> stopRecording() async {
      try {
        final path = await _audioRecorder.stop();
        isRecording.value = false;
        if (path != null) {
          currentRecordPath.value = path;
          await Future.delayed(const Duration(milliseconds: 300));
          final file = io.File(path);
          if (file.existsSync()) {
            final size = await file.length();
            debugPrint('Stopped recording. File saved at $path (Size: $size bytes)');
            if (currentStep.value == 1) {
              formComplaintAttachments.add({
                'name': 'Audio_Record_${DateTime.now().millisecondsSinceEpoch}.wav',
                'path': path,
                'size': size,
              });
            }
          }
        }
      } catch (e) {
        debugPrint('Stop recording error: $e');
      }
    }

    Future<void> playAudio(String path) async {
      try {
        if (path.isEmpty) return;

        if (currentlyPlayingPath.value == path) {
          if (audioPlayerState.value == PlayerState.playing) {
            await _audioPlayer.pause();
          } else {
            if (audioPlayerState.value == PlayerState.completed ||
                audioPlayerState.value == PlayerState.stopped) {
              final localFile = io.File(path);
              if (localFile.existsSync()) {
                debugPrint('Replaying local audio file: $path');
                await _audioPlayer.play(DeviceFileSource(path));
              } else {
                String fullUrl = path;
                if (!path.startsWith('http')) {
                  final String rootUrl = Endpoints.baseUrl.replaceAll('/api', '');
                  final cleanPath = path.startsWith('/') ? path.substring(1) : path;
                  fullUrl = '$rootUrl/$cleanPath';
                }
                debugPrint('Replaying remote audio URL: $fullUrl');
                await _audioPlayer.play(UrlSource(fullUrl));
              }
            } else {
              await _audioPlayer.resume();
            }
          }
          return;
        }

        await _audioPlayer.stop();
        currentlyPlayingPath.value = path;
        audioPosition.value = Duration.zero;
        audioDuration.value = Duration.zero;

        final localFile = io.File(path);
        if (localFile.existsSync()) {
          debugPrint('Playing local audio file: $path');
          await _audioPlayer.play(DeviceFileSource(path));
        } else {
          // Play remote server file
          String fullUrl = path;
          if (!path.startsWith('http')) {
            final String rootUrl = Endpoints.baseUrl.replaceAll('/api', '');
            final cleanPath = path.startsWith('/') ? path.substring(1) : path;
            fullUrl = '$rootUrl/$cleanPath';
          }
          debugPrint('Playing remote audio URL: $fullUrl');
          await _audioPlayer.play(UrlSource(fullUrl));
        }
      } catch (e) {
        debugPrint('Play audio error: $e');
      }
    }

    Future<void> seekAudio(Duration pos) async {
      try {
        await _audioPlayer.seek(pos);
      } catch (e) {
        debugPrint('Seek audio error: $e');
      }
    }


    Future<void> onVehicleInDateChanged() async {
      final vehicleNumber = selectedVehicleNumber.value;
      final inDate = vehicleInDate.value;

      debugPrint('=== [onVehicleInDateChanged CALLED] ===');
      debugPrint('Active Vehicle Number: "$vehicleNumber"');
      debugPrint('Active Vehicle In Date: "$inDate"');

      if (vehicleNumber.isEmpty || inDate == null) {
        debugPrint('Skipped: Vehicle number is empty or date is null.');
        return;
      }

      bool kmSet = false;

      try {
        final formattedDate = DateFormat('yyyy-MM-dd').format(inDate);

        final dailyKmPayload = {
          "page": 1,
          "limit": 1,
          "sortBy": "date",
          "sortOrder": "desc",
          "filters": {
            "vehicleNumber": vehicleNumber,
            "date": {
              "lte": formattedDate,
            }
          }
        };

        // Print API Call details
        debugPrint('=== [API CALL: VEHICLE DAILY KILOMETER (POST)] ===');
        debugPrint('URL: ${Endpoints.searchVehicleDailyKilometer()}');
        debugPrint('Payload data: ${jsonEncode(dailyKmPayload)}');

        final dailyKmRes = await _repository.searchVehicleDailyKilometer(
          dailyKmPayload,
        );

        // Print API Response details (Uses _printLongString to avoid logcat truncation)
        debugPrint('=== [API RESPONSE: VEHICLE DAILY KILOMETER] ===');
        _printLongString(jsonEncode(dailyKmRes));

        if (dailyKmRes is Map && dailyKmRes['status'] == 'success') {
          final dataMap = dailyKmRes['data'];
          if (dataMap is Map) {
            final list = List<Map<String, dynamic>>.from(dataMap['data'] as List? ?? []);
            if (list.isNotEmpty) {
             final cb = list.first['cbKilometer'];
                if (cb != null) {
                  final numVal = num.tryParse(cb.toString()) ?? 0;
                  if (numVal > 0) {
                    currentKmCtrl.text = numVal is int ? numVal.toString() : numVal.round().toString();
                    kmSet = true;
                    debugPrint('Found daily cbKilometer: $cb. Applied to Current KM: ${currentKmCtrl.text}');
                }
              }
            }
          }
        }
      } catch (e) {
        debugPrint('Error fetching vehicle daily kilometer: $e');
      }

      // If not found, keep Current KM empty so user can enter manually (do NOT fallback to vehicle initialKm)
      if (!kmSet) {
        debugPrint('No daily kilometer record found for $vehicleNumber up to date. Keeping Current KM empty.');
        currentKmCtrl.text = '';
      }
    }

    int _vehicleSelectionVersion = 0;

    void resetFieldsAfterVehicleChange({bool clearVehicleData = false}) {
      // 1. Clear vehicle details
      if (clearVehicleData) {
        selectedVehicleId.value = '';
        selectedVehicleNumber.value = '';
      }
      vehicleModelCtrl.clear();
      totalTyresCtrl.clear();
      tripSheetStatusCtrl.clear();
      tripSheetNumberCtrl.clear();
      lastJobSheetNoCtrl.clear();
      selectedDriverId.value = '';
      driverCodeCtrl.clear();
      driverNameCtrl.clear();
      driverLicCtrl.clear();
      driverLicExpiryCtrl.clear();
      vehicleInitialKm.value = 0;
      vehiclePurchaseDate.value = null;
      lastClosedJobDate.value = '';

      // 2. Step 1 (Basic Details) fields AFTER Vehicle:
      // Note: Location and Job Sheet Type are positioned BEFORE Vehicle, so they are preserved.
      selectedWorkshopType.value = 'OWN';
      selectedWorkshopVendorId.value = '';
      selectedWorkshopVendorName.value = '';

      selectedMainStoreId.value = '';
      selectedStoreName.value = '';

      vehicleInDate.value = null;
      currentKmCtrl.clear();
      currentKmError.value = null;
      addKmRunCtrl.clear();
      expectedCompletionDate.value = null;

      prevKmReadingCtrl.clear();
      kmRunCtrl.clear();

      selectedSupervisorId.value = '';
      selectedSupervisorName.value = '';
      selectedTyreSupervisorId.value = '';
      selectedTyreSupervisorName.value = '';

      remarksCtrl.clear();

      // 3. Tab 2: Driver Complaints
      complaints.clear();
      clearComplaintForm();
      if (isRecording.value) {
        _audioRecorder.stop();
        isRecording.value = false;
      }
      if (audioPlayerState.value == PlayerState.playing) {
        _audioPlayer.stop();
      }

      // 4. Tab 3: ORM Details
      orms.clear();
      isLoadingOrms.value = false;

      // 5. Tab 4: Work List
      // Preventive Maintenance Checklists
      pmChecklist.clear();
      deletedPmChecklist.clear();
      fetchedPmWorkItemIds.clear();
      fetchedPmWorkItemNames.clear();
      hasRevertedPmItem.value = false;
      activePmRecordId.value = '';

      // Manual Work Items & Mechanics
      clearManualForm();
      manualWorkItems.clear();
      manualEditingItem.value = null;
      showAddManuallyForm.value = false;
      complaintsCollapsed.value = true;
      pmScheduleCollapsed.value = true;
      manualTasksCollapsed.value = true;

      assignedMechanics.clear();
      selectedPopupMechanicId.value = '';

      // 6. Tab 5: Material Requirements
      addedMaterials.clear();
      clearMaterialForm();
      selectedStoreId.value = '';
      // selectedPartGroupId.value = '';
      selectedMaterialWorkItemId.value = '';
      selectedMaterialWorkItemLabel.value = '';
      // resolvedItemGroup.clear();
      itemSubGroups.clear();
      filteredItems.clear();

      // 7. Tab 6: Tools Verification
      vehicleTools.clear();
      isLoadingVehicleTools.value = false;
      isVerifyingTool.value = false;

      // 8. Tab 7: Upload Documents
      uploadedDocs.clear();
      tempDocFiles.clear();
      selectedDocType.value = '';
      docNumberCtrl.clear();
      docNumber.value = '';
      docDescriptionCtrl.clear();
      tempDocFileName.value = '';
      tempDocFilePath.value = '';
      tempDocFileSize.value = 0;

      // 9. Driver Counselling
      driverCounsellings.clear();
    }

    Future<void> onVehicleSelected(String? vehicleId, {bool isInitialPopulation = false}) async {
      if ((isSubmitted || isStep1Disabled) && !isInitialPopulation) return;

      // If vehicle was cleared
      if (vehicleId == null || vehicleId.isEmpty) {
        if (!isInitialPopulation) {
          resetFieldsAfterVehicleChange(clearVehicleData: true);
        }
        return;
      }

      final bool isVehicleChanged = !isInitialPopulation && (vehicleId != selectedVehicleId.value);
      if (isVehicleChanged) {
        resetFieldsAfterVehicleChange(clearVehicleData: false);
      }

      selectedVehicleId.value = vehicleId;
      final currentVersion = ++_vehicleSelectionVersion;

      try {
        final vehicleRes = await _repository.searchVehicles({
          'page': 1,
          'limit': 1,
          'filters': {
            'id': vehicleId,
          },
          'select': {
            'vehicleNumber': true,
            'initialKm': true,
            'registrationDate': true,
            'modelId': true,
            'totalTyres': true,
            'model': {
              'select': {'modelName': true}
            }
          }
        });
        if (currentVersion != _vehicleSelectionVersion) return;

        String vehicleNumber = selectedVehicleNumber.value;
        if (vehicleRes is Map && vehicleRes['status'] == 'success') {
          final vList = vehicleRes['data']?['data'];
          if (vList is List && vList.isNotEmpty) {
            final vehicleObj = vList.first;
            selectedVehicleNumber.value = vehicleObj['vehicleNumber']?.toString() ?? '';
            vehicleNumber = selectedVehicleNumber.value;
            vehicleModelCtrl.text = vehicleObj['model']?['modelName']?.toString() ?? '-';
            totalTyresCtrl.text = vehicleObj['totalTyres']?.toString() ?? '-';
            vehicleInitialKm.value = int.tryParse(vehicleObj['initialKm']?.toString() ?? '0') ?? 0;
            if (vehicleObj['registrationDate'] != null) {
              vehiclePurchaseDate.value = DateTime.tryParse(vehicleObj['registrationDate']);
            }
          }
        }

        // 2. Fetch last trip sheet details (Number, Status, Driver details)
        final tripRes = await _repository.searchTripSheets({
          "page": 1,
          "limit": 1,
          "sortBy": "toDate",
          "sortOrder": "desc",
          "filters": {
            "vehicle": {
              "vehicleNumber": vehicleNumber
            }
          },
          "select": {
            "tripSheetNumber": true,
            "status": {
              "select": {"codeValue": true}
            },
            "driver": {
              "select": {
                "nameCode": true,
                "id": true,
                "licenseNumber": true,
                "licenseValidTill": true
              }
            }
          }
        });
        if (currentVersion != _vehicleSelectionVersion) return;

        if (tripRes is Map && tripRes['status'] == 'success') {
          final list = tripRes['data']?['data'];
          if (list is List && list.isNotEmpty) {
            final tripData = list.first;
            tripSheetNumberCtrl.text = tripData['tripSheetNumber']?.toString() ?? '';
            tripSheetStatusCtrl.text = tripData['status']?['codeValue']?.toString() ?? '';

            final driverObj = tripData['driver'] ?? {};
            selectedDriverId.value = driverObj['id']?.toString() ?? '';

            driverCodeCtrl.text = driverObj['driverCode']?.toString() ??
                driverObj['nameCode']?.toString() ??
                '-';
            driverNameCtrl.text = driverObj['name']?.toString() ??
                driverObj['nameCode']?.toString() ??
                '-';
            driverLicCtrl.text = driverObj['licenseNo']?.toString() ??
                driverObj['licenseNumber']?.toString() ??
                '-';
            final expiryRaw = driverObj['licenseExpiry']?.toString() ??
                driverObj['licenseValidTill']?.toString();
            if (expiryRaw != null && expiryRaw.isNotEmpty && expiryRaw != 'null') {
              final parsed = DateTime.tryParse(expiryRaw);
              if (parsed != null) {
                driverLicExpiryCtrl.text = DateFormat('yyyy-MM-dd').format(parsed);
              } else if (expiryRaw.contains(' ')) {
                driverLicExpiryCtrl.text = expiryRaw.split(' ').first;
              } else {
                driverLicExpiryCtrl.text = expiryRaw;
              }
            } else {
              driverLicExpiryCtrl.text = '-';
            }
          } else {
            tripSheetNumberCtrl.text = '-';
            tripSheetStatusCtrl.text = '-';
            selectedDriverId.value = '';
            driverCodeCtrl.text = '-';
            driverNameCtrl.text = '-';
            driverLicCtrl.text = '-';
            driverLicExpiryCtrl.text = '-';
          }
        }

        // 3. Fetch last closed job sheet details for vehicle
        final workItemsRes = await _repository.searchWorkItems({
          "page": 1,
          "limit": 1,
          "sortBy": "currentDate",
          "sortOrder": "desc",
          "select": {
            "jobSheetId": true,
            "jobSheet": {
              "select": {"jobSheetNumber": true}
            },
            "kmReading": true,
            "currentDate": true
          },
          "filters": {
            "vehicleId": vehicleId,
            if (jobSheetId.value.isNotEmpty)
              "jobSheetId": {"not": jobSheetId.value}
          }
        });
        if (currentVersion != _vehicleSelectionVersion) return;

        if (workItemsRes is Map && workItemsRes['status'] == 'success') {
          final wList = workItemsRes['data']?['data'];
          if (wList is List && wList.isNotEmpty) {
            final lastJob = wList.first;
            if (!isInitialPopulation) {
              lastJobSheetNoCtrl.text = lastJob['jobSheet']?['jobSheetNumber']?.toString() ??
                  lastJob['jobSheetId']?.toString() ??
                  '—';
              final kmReadingVal = lastJob['kmReading'];
              final parsedKm = (kmReadingVal != null) ? int.tryParse(kmReadingVal.toString()) : null;
              if (parsedKm != null && parsedKm > 0) {
                prevKmReadingCtrl.text = parsedKm.toString();
              } else {
                // Fallback to vehicle initialKm if kmReading is 0 or null
                prevKmReadingCtrl.text = vehicleInitialKm.value > 0 ? vehicleInitialKm.value.toString() : '';
              }
            }
            lastClosedJobDate.value = lastJob['currentDate']?.toString() ?? '';
          } else {
            // Fallback to vehicle initialKm when no previous job sheet exists
            if (!isInitialPopulation) {
              lastJobSheetNoCtrl.text = '—';
              prevKmReadingCtrl.text = vehicleInitialKm.value > 0 ? vehicleInitialKm.value.toString() : '';
            }
            lastClosedJobDate.value = '';
          }
        } else {
          // Fallback to vehicle initialKm if API failed
          if (!isInitialPopulation) {
            lastJobSheetNoCtrl.text = '—';
            prevKmReadingCtrl.text = vehicleInitialKm.value > 0 ? vehicleInitialKm.value.toString() : '';
          }
          lastClosedJobDate.value = '';
        }

        await fetchVehicleOrmHistory(vehicleId);
        if (currentVersion != _vehicleSelectionVersion) return;

        if (!isInitialPopulation && !isEditMode) {
          // Recalculate schedule if user manually changes vehicle in Create Mode
          await fetchPmChecklistAndHistory();
        }
        if (currentVersion != _vehicleSelectionVersion) return;

        await fetchDriverCounselling();
      } catch (e) {
        debugPrint('Error loading vehicle details: $e');
      }
    }

    Future<void> fetchVehicleOrmHistory(String vId) async {
      if (vId.isEmpty) return;
      isLoadingOrms.value = true;
      try {
        final ormFilters = <String, dynamic>{
          'vehicleId': {'equals': vId},
          'status': {'codeValue': 'Approved'},
        };

        final lteVal = DateTime.now().toUtc().toIso8601String();
        if (lastClosedJobDate.value.isNotEmpty) {
          ormFilters['ormDate'] = {
            'gte': lastClosedJobDate.value,
            'lte': lteVal,
          };
        } else {
          ormFilters['ormDate'] = {
            'lte': lteVal,
          };
        }

        final payload = {
          'page': 1,
          'limit': 100,
          'sortBy': 'ormDate',
          'sortOrder': 'desc',
          'filters': ormFilters,
          'include': {
            'status': {
              'select': {'codeValue': true}
            },
            'parts': {
              'select': {
                'itemGroup': {
                  'select': {'nameCode': true}
                },
                'itemWorkSubGroup': true,
                'item': {
                  'select': {'nameCode': true}
                },
                'qty': true,
                'oldPartsRequired': true
              }
            },
            'attachments': true,
            'ormNature': {
              'select': {'codeValue': true}
            },
            'ormType': {
              'select': {'codeValue': true}
            },
            'vehicle': {
              'select': {'vehicleNumber': true, 'ownershipType': true}
            },
            'workGroup': {
              'select': {
                'itemWorkSubGroup': {
                  'select': {'codeValue': true}
                }
              }
            }
          }
        };

        final res = await _repository.searchOnRoadMaintenance(payload);

        if (res is Map && res['status'] == 'success') {
          orms.value = (res['data']?['data'] as List? ?? []).map((e) => Map<String, dynamic>.from(e)).toList();
        }
      } catch (e) {
        debugPrint('Error fetching ORM history: $e');
      } finally {
        isLoadingOrms.value = false;
      }
    }

    Future<void> fetchPmChecklistAndHistory({bool isEditModeMerge = false}) async {
      if (isEditMode) return;

      final vehicleId = selectedVehicleId.value.trim();
      if (vehicleId.isEmpty) return;

      isLoadingOrms.value = true;
      try {
        final currentKm = (int.tryParse(currentKmCtrl.text.trim()) ?? 0) + (int.tryParse(addKmRunCtrl.text.trim()) ?? 0);
        final cDate = vehicleInDate.value ?? DateTime.now();
        final formattedDate = DateFormat('yyyy-MM-dd').format(cDate);

        final payload = {
          "vehicleId": vehicleId,
          "currentKm": currentKm,
          "currentDate": formattedDate,
        };

        final Uri uri = Uri.parse('${Endpoints.baseUrl}/jobSheet/preventive-work-items');
        debugPrint('=== [API CALL: PREVENTIVE WORK ITEMS] ===');
        debugPrint('URL: $uri');
        debugPrint('Payload: ${jsonEncode(payload)}');

        final res = await _repository.searchPreventiveWorkItems(payload);

        debugPrint('=== [API RESPONSE: PREVENTIVE WORK ITEMS] ===');
        _printLongString(jsonEncode(res));

        if (res is! Map || res['status'] != 'success') return;

        final rawList = res['data']?['data'] as List? ?? [];
        fetchedPmWorkItemIds.clear();
        fetchedPmWorkItemNames.clear();

        for (final d in rawList) {
          if (d is! Map) continue;
          final workItem = d['workItem'] is Map ? d['workItem'] as Map : {};
          final wItemId = d['workItemId']?.toString() ?? workItem['id']?.toString() ?? '';
          if (wItemId.isNotEmpty) {
            fetchedPmWorkItemIds.add(wItemId.trim().toLowerCase());
          }
          final wItemName = workItem['nameCode']?.toString() ??
              workItem['itemName']?.toString() ??
              d['workItemName']?.toString() ?? '';
          if (wItemName.isNotEmpty) {
            final cleanName = wItemName.trim().toLowerCase();
            fetchedPmWorkItemNames.add(cleanName);
            if (cleanName.contains('(')) {
              fetchedPmWorkItemNames.add(cleanName.split('(').first.trim());
            }
          }
        }

        if (rawList.isEmpty) {
          pmChecklist.clear();
          return;
        }

        final List<PMChecklistItem> newItems = [];

        for (final d in rawList) {
          if (d is! Map) continue;

          final workItem = d['workItem'] is Map ? d['workItem'] as Map : {};
          final wItemId = d['workItemId']?.toString() ?? workItem['id']?.toString() ?? '';
          if (wItemId.isEmpty) continue;

          // If this item was deleted/missed by user, keep it in deletedPmChecklist
          final isDeleted = deletedPmChecklist.any((item) => item.workItemId == wItemId);
          if (isDeleted) continue;

          final wItemName = workItem['nameCode']?.toString() ??
              workItem['itemName']?.toString() ??
              d['workItemName']?.toString() ??
              '';
          final wg = d['workGroup'] is Map ? d['workGroup'] as Map : {};
          final subGroup = wg['itemWorkSubGroup'] is Map ? wg['itemWorkSubGroup'] as Map : {};
          final wgLabel = wg['description']?.toString() ??
              subGroup['codeValue']?.toString() ??
              wg['codeValue']?.toString() ??
              '';

          final isMandatory = d['mandatory'] == true || d['mandatory']?.toString() == 'true';
          final existing = pmChecklist.firstWhereOrNull((item) => item.workItemId == wItemId);

          final isSelected = existing?.isSelected.value ?? (d['selected'] == true || d['selected']?.toString() == 'true');
          final remarks = existing != null && existing.remarks.value.isNotEmpty
              ? existing.remarks.value
              : (d['remarks']?.toString() ?? '');
          final reason = existing != null && existing.reason.value.isNotEmpty
              ? existing.reason.value
              : (d['reason']?.toString() ?? '');
          final existingId = existing?.id;
          final isRemovedVal = existing?.isRemoved.value ?? false;
          // Items fetched from preventive schedule are ALWAYS true PM items from the API
          const isPreventiveVal = true;
          const isDriverComplaintVal = false;
          const additionalVal = false;
          final uniqueIdVal = existing?.uniqueId;
          final existingAttachments = existing?.attachments ?? <Map<String, dynamic>>[];

          newItems.add(PMChecklistItem(
            id: existingId,
            scheduleDetailId: d['scheduleDetailId']?.toString() ?? d['id']?.toString() ?? '',
            selected: isSelected,
            isRemoved: isRemovedVal,
            isPreventive: isPreventiveVal,
            isDriverComplaint: isDriverComplaintVal,
            workGroupDesc: wgLabel,
            workItemName: wItemName,
            everyRunKm: d['everyRunKm']?.toString() ?? '—',
            periodDays: d['periodDays']?.toString() ?? '—',
            dueKm: d['dueKm']?.toString(),
            dueDate: d['dueDate']?.toString(),
            overdueKm: d['overdueKm'] != null ? d['overdueKm'].toString() : '—',
            overdueDays: d['overdueDays'] != null ? d['overdueDays'].toString() : '—',
            remarksVal: remarks,
            reasonVal: reason,
            isMandatory: isMandatory,
            workGroupId: d['workGroupId']?.toString() ?? wg['id']?.toString() ?? '',
            workItemId: wItemId,
            additional: additionalVal,
            uniqueId: uniqueIdVal,
            lastJobDate: d['lastJobDate']?.toString(),
            lastJobKmRun: d['lastJobKmRun'] != null ? int.tryParse(d['lastJobKmRun'].toString()) : null,
            initialAttachments: existingAttachments,
            workStatusVal: existing?.workStatus.value ?? d['workStatus']?.toString() ?? 'Pending',
          ));
        }

        // Preserve any existing database records or manually added items
        for (final item in pmChecklist) {
          if (item.additional || (item.id != null && item.id!.isNotEmpty)) {
            final alreadyAdded = newItems.any((n) => n.workItemId == item.workItemId);
            if (!alreadyAdded) {
              final inFetched = fetchedPmWorkItemIds.contains(item.workItemId.toLowerCase().trim());
              if (!inFetched && item.isPreventive) {
                // Rule: "if the item doesn't exist in the preventives we are fetching then never do 'isPreventive': true"
                newItems.add(PMChecklistItem(
                  id: item.id,
                  scheduleDetailId: '',
                  selected: false,
                  isRemoved: item.isRemoved.value,
                  isPreventive: false,
                  isDriverComplaint: true,
                  workGroupDesc: item.workGroupDesc,
                  workItemName: item.workItemName,
                  everyRunKm: item.everyRunKm,
                  periodDays: item.periodDays,
                  dueKm: item.dueKm,
                  dueDate: item.dueDate,
                  overdueKm: item.overdueKm,
                  overdueDays: item.overdueDays,
                  remarksVal: item.remarks.value,
                  reasonVal: item.reason.value,
                  isMandatory: item.isMandatory,
                  workGroupId: item.workGroupId,
                  workItemId: item.workItemId,
                  additional: true,
                  uniqueId: item.uniqueId,
                  lastJobDate: null,
                  lastJobKmRun: null,
                  initialAttachments: item.attachments,
                  workStatusVal: item.workStatus.value,
                ));
              } else {
                newItems.add(item);
              }
            }
          }
        }

        pmChecklist.assignAll(newItems);
      } catch (e, stack) {
        debugPrint('Error loading PM checklist from preventive-work-items: $e');
        debugPrint(stack.toString());
      } finally {
        isLoadingOrms.value = false;
      }
    }

    Future<void> fetchMaterialsAgainstJobSheet() async {
      if (jobSheetId.value.isEmpty) return;

      try {
        final res = await _repository.searchMaterialsAgainstJobSheet({
            "page": 1,
            "limit": 100,
            "sortBy": "createdAt",
            "sortOrder": "desc",
            "select": {
              "issueLotDetails": {
                "select": {
                  "issuedQty": true,
                  "returnedQty": true,
                  "rate": true,
                  "amount": true,
                  "lotNo": true,
                  "lotId": true
                }
              },
              "lineNo": true,
              "id": true,
              "returnedBy": true,
              "totalAmount": true,
              "issuedQty": true,
              "balanceQty": true,
              "issueQty": true,
              "toBeReturnedQty": true,
              "consumedQty": true,
              "approvedQty": true,
              "requiredQty": true,
              "returnedQty": true,
              "isReturned": true,
              "jobSheet": {
                "select": {
                  "jobSheetNumber": true,
                  "locationId": true
                }
              },
              "item": {
                "select": {
                  "itemCode": true,
                  "itemName": true,
                  "id": true
                }
              },
              "store": {
                "select": {
                  "id": true,
                  "storeName": true
                }
              },
              "itemSubGroup": {
                "select": {
                  "id": true
                }
              }
            },
            "filters": {
              "jobSheetId": jobSheetId.value
            }
          },
        );

        if (res is Map && res['status'] == 'success') {
          final resList = res['data']?['data'] as List? ?? [];
          for (final resItem in resList) {
            if (resItem is Map) {
              final itemId = resItem['item']?['id']?.toString() ?? '';
              final lineNo = int.tryParse(resItem['lineNo']?.toString() ?? '') ?? 0;

              final idx = addedMaterials.indexWhere((m) => m.itemId == itemId && m.lineNo == lineNo);
              if (idx != -1) {
                final oldItem = addedMaterials[idx];
                final updatedItem = MaterialRequirementItem(
                  id: oldItem.id,
                  lineNo: oldItem.lineNo,
                  storeId: oldItem.storeId,
                  storeName: oldItem.storeName,
                  itemGroupId: oldItem.itemGroupId,
                  itemGroupName: oldItem.itemGroupName,
                  itemSubGroupId: oldItem.itemSubGroupId,
                  itemSubGroupName: oldItem.itemSubGroupName,
                  itemId: oldItem.itemId,
                  itemNameCode: oldItem.itemNameCode,
                  availableQty: oldItem.availableQty,
                  requiredQty: (double.tryParse(resItem['requiredQty']?.toString() ?? '') ?? oldItem.requiredQty.toDouble()).toInt(),
                  approvedQty: (double.tryParse(resItem['approvedQty']?.toString() ?? '') ?? oldItem.approvedQty.toDouble()).toInt(),
                  issuedQty: (double.tryParse(resItem['issuedQty']?.toString() ?? '') ?? oldItem.issuedQty.toDouble()).toInt(),
                  pendingQty: (double.tryParse(resItem['balanceQty']?.toString() ?? resItem['pendingQty']?.toString() ?? '') ?? oldItem.pendingQty.toDouble()).toInt(),
                  uom: oldItem.uom,
                  remarks: oldItem.remarks,
                  make: oldItem.make,
                  model: oldItem.model,
                  stockStatusId: oldItem.stockStatusId,
                  stockStatusName: oldItem.stockStatusName,
                  inventoryStatusId: oldItem.inventoryStatusId,
                  inventoryStatusName: oldItem.inventoryStatusName,
                  returnedQty: num.tryParse(resItem['returnedQty']?.toString() ?? '') ?? 0,
                  consumedQty: num.tryParse(resItem['consumedQty']?.toString() ?? '') ?? 0,
                  toBeReturned: num.tryParse(resItem['toBeReturnedQty']?.toString() ?? '') ?? 0,
                  totalAmount: num.tryParse(resItem['totalAmount']?.toString() ?? '') ?? 0,
                );
                addedMaterials[idx] = updatedItem;
              }
            }
          }
        }
      } catch (e) {
        debugPrint('Error fetching materials against job sheet: $e');
      }
    }

    Future<void> fetchActiveToolsByVehicle({bool force = false}) async {
      // Once job sheet is submitted / completed, do not call active-tools-by-vehicle
      if (isSubmitted) return;

      // In draft mode: don't re-fetch if we already have tools loaded, unless forced by refresh
      if (vehicleTools.isNotEmpty && !force) return;

      final vehicleId = selectedVehicleId.value.trim();
      if (vehicleId.isEmpty) return;

      isLoadingVehicleTools.value = true;
      try {
        final res = await _repository.fetchActiveToolsByVehicle(vehicleId);
        if (res is Map && res['data'] is List) {
          final currentJsId = jobSheetId.value.trim();
          final Map<String, ({bool isVerified, String status, num? currentQty})> previousVerificationState = {
            for (var t in vehicleTools)
              if (t.isVerified.value || (t.verificationStatus.value.isNotEmpty && t.verificationStatus.value.toLowerCase() != 'pending'))
                (t.vehicleToolId?.isNotEmpty == true ? t.vehicleToolId! : t.id): (
                  isVerified: t.isVerified.value,
                  status: t.verificationStatus.value,
                  currentQty: t.currentQty.value,
                ),
          };
          final List<VehicleToolItem> tools = (res['data'] as List).map((e) {
            final item = VehicleToolItem.fromJson(Map<String, dynamic>.from(e as Map), currentJobSheetId: currentJsId);
            final prev = (item.vehicleToolId != null ? previousVerificationState[item.vehicleToolId] : null) ??
                previousVerificationState[item.id] ??
                (item.serialNo != null && item.serialNo!.isNotEmpty
                    ? vehicleTools.firstWhereOrNull((vt) =>
                            vt.serialNo == item.serialNo &&
                            (vt.isVerified.value || vt.verificationStatus.value.toLowerCase() != 'pending')) != null
                        ? (
                            isVerified: vehicleTools.firstWhere((vt) => vt.serialNo == item.serialNo).isVerified.value,
                            status: vehicleTools.firstWhere((vt) => vt.serialNo == item.serialNo).verificationStatus.value,
                            currentQty: vehicleTools.firstWhere((vt) => vt.serialNo == item.serialNo).currentQty.value,
                          )
                        : null
                    : null);
            if (prev != null && prev.isVerified) {
              item.isVerified.value = true;
              item.verificationStatus.value = prev.status;
              if (prev.currentQty != null) {
                item.currentQty.value = prev.currentQty;
              }
            }
            return item;
          }).toList();
          vehicleTools.assignAll(tools);
        }
      } catch (e) {
        debugPrint('Error fetching active vehicle tools: $e');
      } finally {
        isLoadingVehicleTools.value = false;
      }
    }

    Future<void> reloadToolsFromDetails() async {
      if (!isSubmitted) {
        await fetchActiveToolsByVehicle(force: true);
        return;
      }

      final id = jobSheetId.value.trim();
      if (id.isEmpty) return;

      isLoadingVehicleTools.value = true;
      try {
        final payload = {
          "include": {
            "tools": {
              "select": {
                "id": true,
                "item": {
                  "select": {"id": true, "nameCode": true}
                },
                "itemGroup": {
                  "select": {"id": true, "nameCode": true}
                },
                "itemSubGroup": {
                  "select": {"id": true, "nameCode": true}
                },
                "serialNo": true,
                "isVerified": true,
                "verificationStatus": true,
                "verifiedAt": true,
                "vehicleTool": true
              }
            }
          }
        };
        final res = await _repository.fetchVehicleToolsFromJobSheet(id, payload);
        if (res is Map && res['status'] == 'success') {
          final detail = res['data']?['data'] ?? res['data'];
          if (detail != null && detail['tools'] is List) {
            final List<VehicleToolItem> loaded = (detail['tools'] as List).map((e) {
              return VehicleToolItem.fromJson(Map<String, dynamic>.from(e as Map), currentJobSheetId: id);
            }).toList();
            vehicleTools.assignAll(loaded);
          }
        }
      } catch (e) {
        debugPrint('Error reloading tools from details: $e');
      } finally {
        isLoadingVehicleTools.value = false;
      }
    }

    void toggleToolVerification(VehicleToolItem tool) {
      tool.isVerified.value = !tool.isVerified.value;
      tool.verificationStatus.value = tool.isVerified.value ? 'Present' : 'Pending';
    }

    Future<bool> verifyVehicleTool({
      required VehicleToolItem tool,
      required String status,
      num? currentQty,
    }) async {
      // 1. Ensure Job Sheet ID exists
      if (jobSheetId.value.isEmpty) {
        final saved = await saveIntermediateStepData();
        if (!saved || jobSheetId.value.isEmpty) {
          showCommonDialog(
            title: 'Job Sheet Required',
            message: 'Please complete and save the Job Sheet details before verifying tools.',
            isError: true,
          );
          return false;
        }
      }

      final vehicleId = selectedVehicleId.value.trim();
      final itemId = tool.itemId?.trim() ?? '';
      if (vehicleId.isEmpty || itemId.isEmpty) {
        showCommonDialog(
          title: 'Missing Details',
          message: 'Vehicle ID or Item ID is missing for this tool.',
          isError: true,
        );
        return false;
      }

      final effectiveQty = currentQty ?? (status.toLowerCase() == 'missing' ? 0 : (tool.quantity ?? 1));

      isVerifyingTool.value = true;
      try {
        final List<Map<String, dynamic>> verificationsList = vehicleTools.map((t) {
          final bool isTarget = (tool.serialNo != null && tool.serialNo!.trim().isNotEmpty)
              ? (t.serialNo == tool.serialNo && t.itemId == itemId)
              : (t.id == tool.id || (t.itemId == itemId && (t.serialNo == null || t.serialNo!.trim().isEmpty)));

          if (isTarget) {
            final bool isVer = status.toLowerCase() != 'pending';
            return {
              "itemId": t.itemId?.trim() ?? '',
              "isVerified": isVer,
              "verificationStatus": isVer ? status : "PENDING",
              "currentQty": effectiveQty,
              "qty": t.quantity ?? 1,
              "serialNo": (t.serialNo != null && t.serialNo!.trim().isNotEmpty) ? t.serialNo!.trim() : null,
            };
          } else {
            final bool isVer = t.isVerified.value ||
                (t.verificationStatus.value.isNotEmpty && t.verificationStatus.value.toLowerCase() != 'pending');
            final String vStatus = isVer ? t.verificationStatus.value : "PENDING";
            final num cQty = t.currentQty.value ?? (vStatus.toLowerCase() == 'missing' ? 0 : (t.quantity ?? 1));
            return {
              "itemId": t.itemId?.trim() ?? '',
              "isVerified": isVer,
              "verificationStatus": vStatus,
              "currentQty": cQty,
              "qty": t.quantity ?? 1,
              "serialNo": (t.serialNo != null && t.serialNo!.trim().isNotEmpty) ? t.serialNo!.trim() : null,
            };
          }
        }).toList();

        if (verificationsList.isEmpty) {
          final bool isVer = status.toLowerCase() != 'pending';
          verificationsList.add({
            "itemId": itemId,
            "isVerified": isVer,
            "verificationStatus": isVer ? status : "PENDING",
            "currentQty": effectiveQty,
            "qty": tool.quantity ?? 1,
            "serialNo": (tool.serialNo != null && tool.serialNo!.trim().isNotEmpty) ? tool.serialNo!.trim() : null,
          });
        }

        final payload = {
          "jobSheetId": jobSheetId.value,
          "vehicleId": vehicleId,
          "verifications": verificationsList,
        };

        debugPrint('>>> [API CALL: VERIFY VEHICLE TOOL] >>>');
        debugPrint('Payload: ${jsonEncode(payload)}');

        final res = await _repository.verifyTools(payload);
        debugPrint('<<< [API RESPONSE: VERIFY VEHICLE TOOL] <<<: $res');

        if (res != null && (res['status'] == 'success' || res['success'] == true)) {
          tool.isVerified.value = true;
          tool.verificationStatus.value = status;
          tool.currentQty.value = effectiveQty;
          for (var t in vehicleTools) {
            final bool isMatch = (tool.serialNo != null && tool.serialNo!.isNotEmpty)
                ? (t.serialNo == tool.serialNo && t.itemId == itemId)
                : (t.id == tool.id || (t.itemId == itemId && (t.serialNo == null || t.serialNo!.isEmpty)));
            if (isMatch) {
              t.isVerified.value = true;
              t.verificationStatus.value = status;
              t.currentQty.value = effectiveQty;
            }
          }

          await reloadToolsFromDetails();

          Get.snackbar(
            'Success',
            res['message']?.toString() ?? 'Tool verification recorded successfully',
            snackPosition: SnackPosition.TOP,
            backgroundColor: const Color(0xFFDEF7EC),
            colorText: const Color(0xFF03543F),
            duration: const Duration(seconds: 2),
          );
          return true;
        } else {
          final msg = res?['message']?.toString() ?? 'Failed to record tool verification.';
          showCommonDialog(title: 'Verification Failed', message: msg, isError: true);
          return false;
        }
      } catch (e) {
        debugPrint('Error verifying vehicle tool: $e');
        showCommonDialog(title: 'Verification Error', message: e.toString(), isError: true);
        return false;
      } finally {
        isVerifyingTool.value = false;
      }
    }

    Future<Map<String, dynamic>?> fetchOrmDetails(String ormId) async {
      try {
        final payload = {
          "include": {
            "attachments": true,
            "parts": {
              "select": {
                "qty": true,
                "lineNo": true,
                "oldPartsReturnRequired": true,
                "itemSubGroup": {"select": {"nameCode": true, "id": true}},
                "itemGroup": {"select": {"nameCode": true, "id": true}},
                "item": {"select": {"nameCode": true, "id": true}}
              }
            }
          }
        };
        final response = await _repository.fetchOrmDetails(ormId, payload);
        if (response != null && response['status'] == 'success') {
          return response['data']?['data'] as Map<String, dynamic>?;
        }
      } catch (e) {
        debugPrint('Error fetching ORM details: $e');
      }
      return null;
    }

    Future<List<String>> fetchOrmCategories() async {
      try {
        final payload = {
          "sortBy": "createdAt",
          "sortOrder": "desc",
          "filters": {
            "documentType": {
              "codeValue": {"equals": "ORM"}
            }
          }
        };
        final response = await _repository.searchDocumentTypes(payload);
        if (response != null && response['status'] == 'success') {
          final list = response['data']?['data'] as List?;
          if (list != null && list.isNotEmpty) {
            final categories = list[0]['category'] as List?;
            if (categories != null) {
              return categories.map((e) => e.toString()).toList();
            }
          }
        }
      } catch (e) {
        debugPrint('Error fetching ORM categories: $e');
      }
      return ['Vehicle', 'Invoice'];
    }

    Future<void> verifyOrm(Map<String, dynamic> orm) async {
      final ormId = orm['id']?.toString() ?? '';
      if (ormId.isEmpty) return;

      isLoadingOrms.value = true;
      try {
        final resVerify = await _repository.verifyOrm(ormId);
        bool isAlreadyVerified = false;
        if (resVerify is Map && resVerify['status'] == 'error' && resVerify['message'] == 'Not found.') {
          isAlreadyVerified = true;
        }
        if ((resVerify is Map && resVerify['status'] == 'success') || isAlreadyVerified) {
          await fetchVehicleOrmHistory(selectedVehicleId.value);
          final verifyData = (resVerify is Map && resVerify['status'] == 'success' && resVerify['data'] != null)
              ? resVerify['data']['orm']
              : null;
          final Map<String, dynamic> updatedOrm = verifyData is Map
              ? Map<String, dynamic>.from(verifyData)
              : Map<String, dynamic>.from(orm);

          final ormDateRaw = updatedOrm['ormDate']?.toString() ?? orm['ormDate']?.toString() ?? '';
          String? ormDateIso;
          if (ormDateRaw.isNotEmpty) {
            final parsed = DateTime.tryParse(ormDateRaw);
            if (parsed != null) {
              ormDateIso = parsed.toUtc().toIso8601String();
            }
          }

          final verificationDateRaw = updatedOrm['verifiedDate']?.toString() ?? orm['verifiedDate']?.toString() ?? '';
          String? verificationDateIso;
          if (verificationDateRaw.isNotEmpty) {
            final parsed = DateTime.tryParse(verificationDateRaw);
            if (parsed != null) {
              verificationDateIso = parsed.toUtc().toIso8601String();
            }
          }
          verificationDateIso ??= DateTime.now().toUtc().toIso8601String();

          final ormDetailItem = <String, dynamic>{
            'ormId': ormId,
            'ormNumber': updatedOrm['ormNumber'] ?? orm['ormNumber'] ?? '',
            'ormType': orm['ormType'] is Map
                ? (orm['ormType']['codeValue'] ?? '')
                : (orm['ormType'] ?? ''),
            'ormNature': orm['ormNature'] is Map
                ? (orm['ormNature']['codeValue'] ?? '')
                : (orm['ormNature'] ?? ''),
            'ormPlace': updatedOrm['ormPlace'] ?? orm['ormPlace'] ?? '',
            'ormStatus': 'Verified', // Explicitly marked as Verified
            'ormDate': ormDateIso ?? DateTime.now().toUtc().toIso8601String(),
            'approvedAmount': updatedOrm['approvedAmount'] ?? orm['approvedAmount'],
            'requestedAmount': updatedOrm['approxAmount'] ?? orm['approxAmount'],
            'approxAmount': updatedOrm['approxAmount'] ?? orm['approxAmount'],
            'driverComments': updatedOrm['driverComments'] ?? orm['driverComments'],
            'remarks': updatedOrm['verificationRemarks'] ?? orm['verificationRemarks'] ?? '',
            'fleetSupervisorRemarks': updatedOrm['fleetSupervisorRemarks'] ?? orm['fleetSupervisorRemarks'] ?? '',
            'maintenanceSupervisorRemarks': updatedOrm['maintenanceSupervisorRemarks'] ?? orm['maintenanceSupervisorRemarks'] ?? '',
            'verificationDate': verificationDateIso,
            'verifiedBy': updatedOrm['verifiedBy'] ?? orm['verifiedBy'] ?? '',
            'verificationRemarks': updatedOrm['verificationRemarks'] ?? orm['verificationRemarks'] ?? '',
          };

          final existingIdx = orms.indexWhere((e) => e['id']?.toString() == ormId);
          if (existingIdx == -1) {
            orms.add(ormDetailItem);
          } else {
            orms[existingIdx] = ormDetailItem;
          }

          final updatePayload = {
            'ormDetails': [ormDetailItem]
          };

          final resUpdate = await _repository.updateJobSheetJson(jobSheetId.value, updatePayload);

          if (resUpdate is Map && resUpdate['status'] == 'success') {
            showCommonDialog(
                title: 'Success',
                message: isAlreadyVerified ? 'ORM is already verified. Job sheet synced.' : 'ORM verified successfully.'
            );
          } else {
            showCommonDialog(title: 'Error', message: resUpdate?['message'] ?? 'Error updating job sheet.', isError: true);
          }
        } else {
          showCommonDialog(title: 'Error', message: resVerify?['message'] ?? 'Error verifying ORM.', isError: true);
        }
      } catch (e) {
        showCommonDialog(title: 'Error', message: 'Exception: $e', isError: true);
      } finally {
        isLoadingOrms.value = false;
      }
    }

    // --- Tab 4: Manual Tasks & Mechanics Methods ---

    void onManualWorkGroupChanged(String? val) {
      manualSelectedWorkGroupId.value = val ?? '';
      manualSelectedWorkItemId.value = '';
      manualSelectedWorkItemLabel.value = '';

      final wg = workGroups.firstWhereOrNull((g) => g['id']?.toString() == val);
      final subGroup = wg?['itemWorkSubGroup'] ?? {};
      manualSelectedWorkGroupLabel.value = wg?['nameCode']?.toString() ?? wg?['itemSubGroupName']?.toString() ?? subGroup['codeValue']?.toString() ?? wg?['codeValue']?.toString() ?? '';

      fetchManualWorkItems(manualSelectedWorkGroupId.value);
    }

    Future<void> fetchManualWorkItems(String workGroupId) async {
      if (workGroupId.isEmpty) {
        manualWorkItems.clear();
        return;
      }
      manualIsLoadingWorkItems.value = true;
      try {
        final res = await _repository.searchItems({
          'page': 1,
          'limit': 100,
          'sortBy': 'nameCode',
          'sortOrder': 'asc',
          'filters': {
            'itemSubGroupId': {'equals': workGroupId},
            'goodsService': {
              'codeValue': {'equals': 'Services'},
            },
          }
        });
        if (res is Map && res['status'] == 'success') {
          final list = res['data']?['data'] as List? ?? [];
          manualWorkItems.assignAll(list.map((e) => Map<String, dynamic>.from(e)).toList());
        }
      } catch (e) {
        debugPrint('Error fetching manual work items: $e');
      } finally {
        manualIsLoadingWorkItems.value = false;
      }
    }

    void startEditingManualItem(ComplaintItem item) {
      manualEditingItem.value = item;
      showAddManuallyForm.value = true;

      // Load the audio path of the edited item into the active recorder state
      currentRecordPath.value = item.localAudioPath.value;

      manualSelectedWorkGroupId.value = item.selectedWorkGroupId.value;
      manualSelectedWorkGroupLabel.value = item.selectedWorkGroupLabel.value;

      fetchManualWorkItems(item.selectedWorkGroupId.value).then((_) {
        manualSelectedWorkItemId.value = item.selectedWorkItemId.value;
        manualSelectedWorkItemLabel.value = item.selectedWorkItemLabel.value;
      });

      manualRemarksCtrl.text = item.remarksController.text;
    }

    void clearManualForm() {
      manualEditingItem.value = null;
      manualSelectedWorkGroupId.value = '';
      manualSelectedWorkGroupLabel.value = '';
      manualSelectedWorkItemId.value = '';
      manualSelectedWorkItemLabel.value = '';
      manualRemarksCtrl.clear();
      manualWorkItems.clear();
      currentRecordPath.value = ''; // Reset audio path
    }

    void addManualWorkItem() {
      if (manualSelectedWorkGroupId.value.isEmpty) {
        Get.snackbar(
          'Warning',
          'Please select both Work Group and Work Item.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.amber.shade100,
          colorText: Colors.black,
        );
        return;
      }
      if (manualSelectedWorkItemId.value.isEmpty) {
        Get.snackbar(
          'Warning',
          'Please select both Work Group and Work Item.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.amber.shade100,
          colorText: Colors.black,
        );
        return;
      }

      final ids = manualSelectedWorkItemId.value.isNotEmpty
          ? manualSelectedWorkItemId.value.split(',').map((e) => e.trim()).toList()
          : <String>[''];
      final labels = manualSelectedWorkItemLabel.value.isNotEmpty
          ? manualSelectedWorkItemLabel.value.split(',').map((e) => e.trim()).toList()
          : <String>[''];

      // Validate all items against Preventive Maintenance
      for (int i = 0; i < ids.length; i++) {
        final splitId = ids[i].trim();
        final splitLabel = i < labels.length && labels[i].trim().isNotEmpty ? labels[i].trim() : splitId;
        if (splitId.isNotEmpty || splitLabel.isNotEmpty) {
          if (isWorkItemInPreventive(workItemId: splitId, workItemLabel: splitLabel)) {
            Get.snackbar(
              'Warning',
              'The Work Item "$splitLabel" is already selected in Preventive Maintenance.',
              snackPosition: SnackPosition.TOP,
              backgroundColor: const Color(0xFFFFF9E6),
              colorText: const Color(0xFF8A6D3B),
              icon: const Icon(Icons.warning_amber_rounded, color: Color(0xFF8A6D3B)),
              duration: const Duration(seconds: 3),
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            );
            return;
          }
        }
      }

      if (isManualEditing) {
        final item = manualEditingItem.value!;
        final firstId = ids.isNotEmpty ? ids.first : '';
        final firstLabel = labels.isNotEmpty ? labels.first : '';

        item.selectedWorkGroupId.value = manualSelectedWorkGroupId.value;
        item.selectedWorkGroupLabel.value = manualSelectedWorkGroupLabel.value;
        item.selectedWorkItemId.value = firstId;
        item.selectedWorkItemLabel.value = firstLabel;
        item.remarksController.text = manualRemarksCtrl.text;
        item.complaintController.text = 'Manually Added';

        final audioPath = currentRecordPath.value.trim();
        if (audioPath.isNotEmpty) {
          final existingAudioIdx = item.attachments.indexWhere((att) {
            final aPath = att['path']?.toString() ?? '';
            final aName = att['name']?.toString() ?? '';
            final clean = aPath.split('?').first.toLowerCase();
            return clean.endsWith('.wav') ||
                clean.endsWith('.mp3') ||
                clean.endsWith('.m4a') ||
                clean.endsWith('.aac') ||
                aName.toLowerCase().contains('audio') ||
                clean.contains('audio');
          });

          final file = io.File(audioPath.startsWith('file://') ? audioPath.replaceFirst('file://', '') : audioPath);
          final size = file.existsSync() ? file.lengthSync() : 0;
          final cleanPath = audioPath.split('?').first.toLowerCase();
          final ext = cleanPath.contains('.') ? cleanPath.split('.').last : 'wav';
          final name = 'Audio_Complaint_${firstId.isNotEmpty ? firstId : item.selectedWorkItemId.value}_${DateTime.now().millisecondsSinceEpoch}.$ext';

          final isRemote = audioPath.startsWith('http');
          final audioMap = <String, dynamic>{
            'name': name,
            'path': audioPath,
            'size': size,
            'isUploaded': isRemote,
          };

          if (existingAudioIdx != -1) {
            final existingAtt = item.attachments[existingAudioIdx];
            if (existingAtt['path'] != audioPath) {
              item.attachments[existingAudioIdx] = audioMap;
            }
          } else {
            item.attachments.add(audioMap);
          }
        } else {
          item.attachments.removeWhere((att) {
            final aPath = att['path']?.toString() ?? '';
            final aName = att['name']?.toString() ?? '';
            final clean = aPath.split('?').first.toLowerCase();
            return clean.endsWith('.wav') ||
                clean.endsWith('.mp3') ||
                clean.endsWith('.m4a') ||
                clean.endsWith('.aac') ||
                aName.toLowerCase().contains('audio') ||
                clean.contains('audio');
          });
        }
        item.localAudioPath.value = audioPath;

        // Add remaining items as new cards
        for (int i = 1; i < ids.length; i++) {
          final splitId = ids[i];
          final splitLabel = i < labels.length ? labels[i] : splitId;
          final extraItem = ComplaintItem(
            date: DateFormat('dd-MMM-yyyy HH:mm').format(DateTime.now()),
            workGroupId: manualSelectedWorkGroupId.value,
            workGroupLabel: manualSelectedWorkGroupLabel.value,
            workItemId: splitId,
            workItemLabel: splitLabel,
            move: true,
            complaint: 'Manually Added',
            remarks: manualRemarksCtrl.text,
            audioPath: currentRecordPath.value,
            initialAttachments: item.attachments.map((e) => Map<String, dynamic>.from(e)).toList(),
          );
          complaints.add(extraItem);
        }

        complaints.refresh();
        manualEditingItem.value = null;
      } else {
        for (int i = 0; i < ids.length; i++) {
          final splitId = ids[i];
          final splitLabel = i < labels.length ? labels[i] : splitId;

          final exists = complaints.any((c) =>
          c.selectedWorkGroupId.value == manualSelectedWorkGroupId.value &&
              c.selectedWorkItemId.value == splitId);

          if (exists) {
            Get.snackbar(
              'Warning',
              'The Work Item "$splitLabel" is already selected in the Job Sheet.',
              snackPosition: SnackPosition.TOP,
              backgroundColor: const Color(0xFFFFF9E6),
              colorText: const Color(0xFF8A6D3B),
              icon: const Icon(Icons.warning_amber_rounded, color: Color(0xFF8A6D3B)),
              duration: const Duration(seconds: 3),
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            );
            continue;
          }

          final newItem = ComplaintItem(
            date: DateFormat('dd-MMM-yyyy HH:mm').format(DateTime.now()),
            workGroupId: manualSelectedWorkGroupId.value,
            workGroupLabel: manualSelectedWorkGroupLabel.value,
            workItemId: splitId,
            workItemLabel: splitLabel,
            move: true,
            complaint: 'Manually Added',
            remarks: manualRemarksCtrl.text,
            audioPath: currentRecordPath.value,
          );

          complaints.add(newItem);
        }
      }

      // Reset Form
      manualSelectedWorkGroupId.value = '';
      manualSelectedWorkGroupLabel.value = '';
      manualSelectedWorkItemId.value = '';
      manualSelectedWorkItemLabel.value = '';
      manualRemarksCtrl.clear();
      manualWorkItems.clear();
      showAddManuallyForm.value = false;
      currentRecordPath.value = '';
    }

    bool addOrUpdateManualWorkItem() {
      if (manualSelectedWorkGroupId.value.isEmpty) {
        showCommonDialog(
          title: 'Required Field',
          message: 'Item Sub Group selection is required.',
          isError: true,
        );
        return false;
      }
      if (manualSelectedWorkItemId.value.isEmpty) {
        showCommonDialog(
          title: 'Required Field',
          message: 'Work Item selection is required.',
          isError: true,
        );
        return false;
      }

      final ids = manualSelectedWorkItemId.value.isNotEmpty
          ? manualSelectedWorkItemId.value.split(',').map((e) => e.trim()).toList()
          : <String>[''];
      final labels = manualSelectedWorkItemLabel.value.isNotEmpty
          ? manualSelectedWorkItemLabel.value.split(',').map((e) => e.trim()).toList()
          : <String>[''];

      if (isManualEditing) {
        final item = manualEditingItem.value!;
        final firstId = ids.isNotEmpty ? ids.first : '';
        final firstLabel = labels.isNotEmpty ? labels.first : firstId;

        // Check if item already exists in Preventive Maintenance
        if (isWorkItemInPreventive(workItemId: firstId, workItemLabel: firstLabel)) {
          Get.snackbar(
            'Warning',
            'The Work Item "$firstLabel" is already selected in Preventive Maintenance.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: const Color(0xFFFFF9E6),
            colorText: const Color(0xFF8A6D3B),
            icon: const Icon(Icons.warning_amber_rounded, color: Color(0xFF8A6D3B)),
            duration: const Duration(seconds: 3),
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          );
          return false;
        }

        // Check if item already exists in Complaints/Manual list
        if (isWorkItemInComplaints(workItemId: firstId, workItemLabel: firstLabel, excludeUniqueId: item.uniqueId)) {
          Get.snackbar(
            'Warning',
            'The Work Item "$firstLabel" is already selected in the Job Sheet.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: const Color(0xFFFFF9E6),
            colorText: const Color(0xFF8A6D3B),
            icon: const Icon(Icons.warning_amber_rounded, color: Color(0xFF8A6D3B)),
            duration: const Duration(seconds: 3),
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          );
          return false;
        }

        item.selectedWorkGroupId.value = manualSelectedWorkGroupId.value;
        item.selectedWorkGroupLabel.value = manualSelectedWorkGroupLabel.value;
        item.selectedWorkItemId.value = firstId;
        item.selectedWorkItemLabel.value = firstLabel;
        item.remarksController.text = manualRemarksCtrl.text;

        final audioPath = currentRecordPath.value.trim();
        if (audioPath.isNotEmpty) {
          final existingAudioIdx = item.attachments.indexWhere((att) {
            final aPath = att['path']?.toString() ?? '';
            final aName = att['name']?.toString() ?? '';
            final clean = aPath.split('?').first.toLowerCase();
            return clean.endsWith('.wav') ||
                clean.endsWith('.mp3') ||
                clean.endsWith('.m4a') ||
                clean.endsWith('.aac') ||
                aName.toLowerCase().contains('audio') ||
                clean.contains('audio');
          });

          final file = io.File(audioPath.startsWith('file://') ? audioPath.replaceFirst('file://', '') : audioPath);
          final size = file.existsSync() ? file.lengthSync() : 0;
          final cleanPath = audioPath.split('?').first.toLowerCase();
          final ext = cleanPath.contains('.') ? cleanPath.split('.').last : 'wav';
          final name = 'Audio_Complaint_${firstId.isNotEmpty ? firstId : item.selectedWorkItemId.value}_${DateTime.now().millisecondsSinceEpoch}.$ext';

          final isRemote = audioPath.startsWith('http');
          final audioMap = <String, dynamic>{
            'name': name,
            'path': audioPath,
            'size': size,
            'isUploaded': isRemote,
          };

          if (existingAudioIdx != -1) {
            final existingAtt = item.attachments[existingAudioIdx];
            if (existingAtt['path'] != audioPath) {
              item.attachments[existingAudioIdx] = audioMap;
            }
          } else {
            item.attachments.add(audioMap);
          }
        } else {
          item.attachments.removeWhere((att) {
            final aPath = att['path']?.toString() ?? '';
            final aName = att['name']?.toString() ?? '';
            final clean = aPath.split('?').first.toLowerCase();
            return clean.endsWith('.wav') ||
                clean.endsWith('.mp3') ||
                clean.endsWith('.m4a') ||
                clean.endsWith('.aac') ||
                aName.toLowerCase().contains('audio') ||
                clean.contains('audio');
          });
        }
        item.localAudioPath.value = audioPath;

        // Add remaining items as new cards
        for (int i = 1; i < ids.length; i++) {
          final splitId = ids[i];
          final splitLabel = i < labels.length ? labels[i] : splitId;

          if (isWorkItemInPreventive(workItemId: splitId, workItemLabel: splitLabel)) {
            Get.snackbar(
              'Warning',
              'The Work Item "$splitLabel" is already selected in Preventive Maintenance.',
              snackPosition: SnackPosition.TOP,
              backgroundColor: const Color(0xFFFFF9E6),
              colorText: const Color(0xFF8A6D3B),
              icon: const Icon(Icons.warning_amber_rounded, color: Color(0xFF8A6D3B)),
              duration: const Duration(seconds: 3),
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            );
            continue;
          }

          if (isWorkItemInComplaints(workItemId: splitId, workItemLabel: splitLabel, excludeUniqueId: item.uniqueId)) {
            Get.snackbar(
              'Warning',
              'The Work Item "$splitLabel" is already selected in the Job Sheet.',
              snackPosition: SnackPosition.TOP,
              backgroundColor: const Color(0xFFFFF9E6),
              colorText: const Color(0xFF8A6D3B),
              icon: const Icon(Icons.warning_amber_rounded, color: Color(0xFF8A6D3B)),
              duration: const Duration(seconds: 3),
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            );
            continue;
          }

          final extraItem = ComplaintItem(
            date: DateFormat('dd-MMM-yyyy HH:mm').format(DateTime.now()),
            workGroupId: manualSelectedWorkGroupId.value,
            workGroupLabel: manualSelectedWorkGroupLabel.value,
            workItemId: splitId,
            workItemLabel: splitLabel,
            move: true,
            complaint: 'Manually Added',
            remarks: manualRemarksCtrl.text,
            audioPath: currentRecordPath.value,
            initialAttachments: item.attachments.map((e) => Map<String, dynamic>.from(e)).toList(),
          );
          complaints.add(extraItem);
        }

        complaints.refresh();
        manualEditingItem.value = null;
      } else {
        if (ids.length == 1) {
          final splitId = ids.first;
          final splitLabel = labels.isNotEmpty ? labels.first : splitId;

          if (isWorkItemInPreventive(workItemId: splitId, workItemLabel: splitLabel)) {
            Get.snackbar(
              'Warning',
              'The Work Item "$splitLabel" is already selected in Preventive Maintenance.',
              snackPosition: SnackPosition.TOP,
              backgroundColor: const Color(0xFFFFF9E6),
              colorText: const Color(0xFF8A6D3B),
              icon: const Icon(Icons.warning_amber_rounded, color: Color(0xFF8A6D3B)),
              duration: const Duration(seconds: 3),
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            );
            return false;
          }

          if (isWorkItemInComplaints(workItemId: splitId, workItemLabel: splitLabel)) {
            Get.snackbar(
              'Warning',
              'The Work Item "$splitLabel" is already selected in the Job Sheet.',
              snackPosition: SnackPosition.TOP,
              backgroundColor: const Color(0xFFFFF9E6),
              colorText: const Color(0xFF8A6D3B),
              icon: const Icon(Icons.warning_amber_rounded, color: Color(0xFF8A6D3B)),
              duration: const Duration(seconds: 3),
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            );
            return false;
          }
        }

        int addedCount = 0;
        for (int i = 0; i < ids.length; i++) {
          final splitId = ids[i];
          final splitLabel = i < labels.length ? labels[i] : splitId;

          // Check if item already exists in Preventive Maintenance
          if (isWorkItemInPreventive(workItemId: splitId, workItemLabel: splitLabel)) {
            Get.snackbar(
              'Warning',
              'The Work Item "$splitLabel" is already selected in Preventive Maintenance.',
              snackPosition: SnackPosition.TOP,
              backgroundColor: const Color(0xFFFFF9E6),
              colorText: const Color(0xFF8A6D3B),
              icon: const Icon(Icons.warning_amber_rounded, color: Color(0xFF8A6D3B)),
              duration: const Duration(seconds: 3),
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            );
            continue;
          }

          // Check if item already exists in Complaints/Manual list
          if (isWorkItemInComplaints(workItemId: splitId, workItemLabel: splitLabel)) {
            Get.snackbar(
              'Warning',
              'The Work Item "$splitLabel" is already selected in the Job Sheet.',
              snackPosition: SnackPosition.TOP,
              backgroundColor: const Color(0xFFFFF9E6),
              colorText: const Color(0xFF8A6D3B),
              icon: const Icon(Icons.warning_amber_rounded, color: Color(0xFF8A6D3B)),
              duration: const Duration(seconds: 3),
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            );
            continue;
          }

          final newItem = ComplaintItem(
            date: DateFormat('dd-MMM-yyyy HH:mm').format(DateTime.now()),
            workGroupId: manualSelectedWorkGroupId.value,
            workGroupLabel: manualSelectedWorkGroupLabel.value,
            workItemId: splitId,
            workItemLabel: splitLabel,
            move: true,
            complaint: 'Manually Added',
            remarks: manualRemarksCtrl.text,
            audioPath: currentRecordPath.value,
          );

          complaints.add(newItem);
          addedCount++;
        }

        if (addedCount == 0 && ids.isNotEmpty) {
          return false;
        }
      }

      // Reset Form
      manualSelectedWorkGroupId.value = '';
      manualSelectedWorkGroupLabel.value = '';
      manualSelectedWorkItemId.value = '';
      manualSelectedWorkItemLabel.value = '';
      manualRemarksCtrl.clear();
      manualWorkItems.clear();
      currentRecordPath.value = '';
      showAddManuallyForm.value = false;
      return true;
    }

    Future<void> fetchPopupMechanics(String workGroupId) async {
      popupMechanicOptions.clear();
      selectedPopupMechanicId.value = '';
      isLoadingPopupMechanics.value = true;
      try {
        final payload = {
          'page': 1,
          'limit': 100,
          'sortBy': 'createdAt',
          'sortOrder': 'desc',
          'include': {
            'mechanicType': {
              'select': {'codeValue': true}
            },
            'skillMatrix': {
              'select': {
                'workSubGroupId': true,
                'workSubGroup': {
                  'select': {
                    'itemWorkSubGroupId': true,
                    'itemWorkSubGroup': {
                      'select': {'codeValue': true}
                    }
                  }
                },
                'skillLevel': {
                  'select': {'codeValue': true}
                },
                'fromDate': true,
                'toDate': true,
              }
            }
          },
          'filters': {
            'skillMatrix.workSubGroupId': workGroupId
          }
        };

        final res = await _repository.searchMechanicMaster(payload);

        if (res is Map && res['status'] == 'success') {
          final list = res['data']?['data'] as List? ?? [];
          popupMechanicOptions.assignAll(list.map((e) => Map<String, dynamic>.from(e)).toList());
        }
      } catch (e) {
        debugPrint('Error fetching popup mechanics: $e');
      } finally {
        isLoadingPopupMechanics.value = false;
      }
    }

    String extractMechanicSkill(
      dynamic mechanic, {
      String? targetWorkSubGroupId,
      String? targetWorkGroupLabel,
    }) {
      if (mechanic == null || mechanic is! Map) return '';

      final skillMatrix = mechanic['skillMatrix'] as List? ?? [];
      if (skillMatrix.isEmpty) {
        if (mechanic['skillLevel'] != null) {
          final sl = mechanic['skillLevel'];
          if (sl is Map) return sl['codeValue']?.toString() ?? '';
          return sl.toString();
        }
        return '';
      }

      String getSkillCode(dynamic s) {
        if (s is! Map) return '';
        final sl = s['skillLevel'];
        if (sl is Map) return sl['codeValue']?.toString() ?? '';
        if (sl is String) return sl;
        return '';
      }

      final String targetId = targetWorkSubGroupId?.trim() ?? '';
      String targetLabel = targetWorkGroupLabel?.trim().toLowerCase() ?? '';

      // If label is not provided but ID is, try resolving label from workGroups
      if (targetLabel.isEmpty && targetId.isNotEmpty) {
        final match = workGroups.firstWhereOrNull((g) =>
            g['id']?.toString() == targetId ||
            g['itemWorkSubGroup']?['id']?.toString() == targetId ||
            g['itemWorkSubGroup']?['itemWorkSubGroupId']?.toString() == targetId);
        if (match != null) {
          final sub = match['itemWorkSubGroup'] ?? {};
          targetLabel = (sub['codeValue']?.toString() ?? match['codeValue']?.toString() ?? '').trim().toLowerCase();
        }
      }

      // If ID is not provided but label is, try resolving ID from workGroups
      String resolvedTargetId = targetId;
      if (resolvedTargetId.isEmpty && targetLabel.isNotEmpty) {
        final match = workGroups.firstWhereOrNull((g) {
          final sub = g['itemWorkSubGroup'] ?? {};
          final val = (sub['codeValue']?.toString() ?? g['codeValue']?.toString() ?? '').trim().toLowerCase();
          return val == targetLabel;
        });
        if (match != null) {
          resolvedTargetId = match['id']?.toString() ?? '';
        }
      }

      bool matchesGroup(dynamic s) {
        if (s is! Map) return false;
        final wSubId = s['workSubGroupId']?.toString() ?? '';
        final wSub = s['workSubGroup'] is Map ? s['workSubGroup'] as Map : {};
        final itemSubId = wSub['itemWorkSubGroupId']?.toString() ?? '';
        final wSubObjId = wSub['id']?.toString() ?? '';
        final itemSub = wSub['itemWorkSubGroup'] is Map ? wSub['itemWorkSubGroup'] as Map : {};
        final itemSubInnerId = itemSub['id']?.toString() ?? '';
        final codeVal = (itemSub['codeValue']?.toString() ?? wSub['codeValue']?.toString() ?? '').trim().toLowerCase();

        if (resolvedTargetId.isNotEmpty) {
          if (resolvedTargetId == wSubId ||
              resolvedTargetId == itemSubId ||
              resolvedTargetId == wSubObjId ||
              resolvedTargetId == itemSubInnerId) {
            return true;
          }
        }
        if (targetId.isNotEmpty) {
          if (targetId == wSubId ||
              targetId == itemSubId ||
              targetId == wSubObjId ||
              targetId == itemSubInnerId) {
            return true;
          }
        }
        if (targetLabel.isNotEmpty) {
          if (targetLabel == codeVal) {
            return true;
          }
        }
        return false;
      }

      final bool hasTarget = resolvedTargetId.isNotEmpty || targetId.isNotEmpty || targetLabel.isNotEmpty;

      // 1. If target group is specified, look strictly for matching entry in skillMatrix
      if (hasTarget) {
        final matchingEntries = skillMatrix.where((s) => matchesGroup(s)).toList();
        if (matchingEntries.isNotEmpty) {
          // Priority 1: Active entry for target group (toDate == null)
          final activeMatch = matchingEntries.firstWhereOrNull((s) =>
              s is Map &&
              (s['toDate'] == null || s['toDate'].toString().isEmpty || s['toDate'].toString() == 'null'));
          if (activeMatch != null) {
            final skill = getSkillCode(activeMatch);
            if (skill.isNotEmpty) return skill;
          }

          // Priority 2: Any matching entry for target group (e.g. past dates like Hardik Juneja)
          final skill = getSkillCode(matchingEntries.first);
          if (skill.isNotEmpty) return skill;
        }

        // Target group was specified but not found in mechanic's skillMatrix.
        // DO NOT fall back to another unrelated work group's skill!
        if (mechanic['skillLevel'] != null) {
          final sl = mechanic['skillLevel'];
          if (sl is Map) return sl['codeValue']?.toString() ?? '';
          return sl.toString();
        }
        return '';
      }

      // 2. Only if NO target was specified (general case), fallback to active or first entry
      final firstActive = skillMatrix.firstWhereOrNull((s) =>
          s is Map &&
          (s['toDate'] == null || s['toDate'].toString().isEmpty || s['toDate'].toString() == 'null'));
      if (firstActive != null) {
        final skill = getSkillCode(firstActive);
        if (skill.isNotEmpty) return skill;
      }

      final first = skillMatrix.first;
      if (first is Map) {
        final skill = getSkillCode(first);
        if (skill.isNotEmpty) return skill;
      }

      return '';
    }

    void assignMechanicToItem(
      String workGroupId,
      String workItemId, {
      String? workGroupLabel,
    }) {
      if (selectedPopupMechanicId.value.isEmpty) {
        Get.snackbar(
          'Warning',
          'Please select a mechanic.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.amber.shade100,
          colorText: Colors.black,
        );
        return;
      }

      final mech = popupMechanicOptions.firstWhereOrNull((m) => m['id']?.toString() == selectedPopupMechanicId.value);
      if (mech == null) return;

      final exists = assignedMechanics.any((m) =>
      m['mechanicId'] == selectedPopupMechanicId.value &&
          m['workGroupId'] == workGroupId &&
          m['workItemId'] == workItemId);

      if (exists) {
        Get.snackbar(
          'Warning',
          'This mechanic is already assigned to this task.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.amber.shade100,
          colorText: Colors.black,
        );
        return;
      }

      final wg = workGroups.firstWhereOrNull((g) => g['id']?.toString() == workGroupId);
      final subGroup = wg?['itemWorkSubGroup'] ?? {};
      final wgLabel = workGroupLabel?.isNotEmpty == true
          ? workGroupLabel!
          : (subGroup['codeValue']?.toString() ?? wg?['codeValue']?.toString() ?? '');
      final skill = extractMechanicSkill(
        mech,
        targetWorkSubGroupId: workGroupId,
        targetWorkGroupLabel: wgLabel,
      );

      String? fromDate;
      String? toDate;
      final skillMatrixList = mech['skillMatrix'] as List? ?? [];
      final matchingSkill = skillMatrixList.firstWhereOrNull((s) {
        if (s is! Map) return false;
        final sId = s['workSubGroupId']?.toString() ??
            s['workSubGroup']?['id']?.toString() ??
            s['workSubGroup']?['itemWorkSubGroupId']?.toString() ?? '';
        return sId.isNotEmpty && (sId == workGroupId);
      });
      if (matchingSkill is Map) {
        fromDate = cleanString(matchingSkill['fromDate']?.toString());
        toDate = cleanString(matchingSkill['toDate']?.toString());
      } else if (skillMatrixList.isNotEmpty && skillMatrixList.first is Map) {
        fromDate = cleanString((skillMatrixList.first as Map)['fromDate']?.toString());
        toDate = cleanString((skillMatrixList.first as Map)['toDate']?.toString());
      }
      fromDate ??= cleanString(mech['fromDate']?.toString());
      toDate ??= cleanString(mech['toDate']?.toString());

      assignedMechanics.add({
        'id': null,
        'mechanicId': mech['id']?.toString() ?? '',
        'name': mech['name']?.toString() ?? '',
        'email': cleanString(mech['email']?.toString()),
        'phone': cleanString(mech['phone']?.toString()),
        'mechanicType': mech['mechanicType']?['codeValue']?.toString() ??
            (mech['mechanicType'] is String ? mech['mechanicType'] : 'Own'),
        'skillLevel': cleanString(skill),
        'fromDate': fromDate,
        'toDate': toDate,
        'startDate': fromDate,
        'endDate': toDate,
        'workGroupId': workGroupId,
        'workGroupLabel': wgLabel,
        'workSubGroupId': workGroupId,
        'workSubGroupName': wgLabel,
        'workItemId': workItemId,
      });

      selectedPopupMechanicId.value = '';
    }

    void removeMechanicFromItem(String mechanicId, String workGroupId, String workItemId) {
      final pm = pmChecklist.firstWhereOrNull((p) => p.workItemId.trim().toLowerCase() == workItemId.trim().toLowerCase());
      final comp = complaints.firstWhereOrNull((c) => c.selectedWorkItemId.value.split(',').map((e) => e.trim().toLowerCase()).contains(workItemId.trim().toLowerCase()));
      final manual = manualWorkItems.firstWhereOrNull((m) => (m['workItemId'] ?? m['id'])?.toString().trim().toLowerCase() == workItemId.trim().toLowerCase());

      final rawStatus = (pm?.workStatus.value ?? comp?.workStatus.value ?? manual?['workStatus'] ?? manual?['status'])?.toString().trim() ?? '';
      final clean = rawStatus.toLowerCase().replaceAll(' ', '').replaceAll('_', '');
      if (clean.isNotEmpty && clean != 'pending' && clean != '—' && clean != '-') {
        showCommonDialog(
          title: 'Action Not Allowed',
          message: 'Mechanic cannot be removed because the work item status is "$rawStatus".',
          isError: true,
        );
        return;
      }

      assignedMechanics.removeWhere((m) =>
      m['mechanicId'] == mechanicId &&
          (m['workGroupId'] == workGroupId || m['workSubGroupId'] == workGroupId) &&
          m['workItemId'] == workItemId);
    }

    Future<void> fetchDocumentTypes() async {
      isLoadingDocumentTypes.value = true;
      try {
        final response = await _repository.searchDocumentTypes(
          {
            "sortBy": "category",
            "sortOrder": "asc",
            "filters": {
              "documentType": {
                "codeValue": {"equals": "JobSheet"}
              }
            }
          },
        );
        if (response != null && (response['status'] == 'success' || response['success'] == true)) {
          final dataList = response['data']?['data'] as List?;
          if (dataList != null && dataList.isNotEmpty) {
            final docType = dataList.first;
            final categories = docType['category'];

            List<dynamic> catList = [];
            if (categories is List) {
              catList = categories;
            } else if (categories is String) {
              final trimmed = categories.trim();
              if (trimmed.startsWith('[') && trimmed.endsWith(']')) {
                try {
                  catList = jsonDecode(trimmed) as List;
                } catch (_) {}
              } else {
                catList = trimmed.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
              }
            }

            documentCategories.value = catList.map((c) => c.toString()).toList();
          }
        }
      } catch (e) {
        print("Error fetching document types: $e");
      } finally {
        isLoadingDocumentTypes.value = false;
      }
    }

    Future<void> pickDocumentFromCamera(BuildContext context) async {
      if (selectedDocType.value.isEmpty ) {
        showCommonDialog(
          title: 'Validation Error',
          message: 'Please select document type.',
          isError: true,
        );
        return;
      }

      try {
        if (!await AppPermissionHandler().requestCameraPermission()) return;
        if (!context.mounted) return;
        final file = await CameraService.openCustomCamera(context);
        if (file != null) {
          final path = file.path;
          final name = 'Camera_Capture_${DateTime.now().millisecondsSinceEpoch}.jpg';
          final size = await file.length();

          tempDocFiles.add({
            'name': name,
            'path': path,
            'size': size,
          });
        }
      } catch (e) {
        print("Error capturing document: $e");
      }
    }

    Future<void> pickDocumentFromGallery() async {
      await pickAndAddDocument();
    }


    Future<void> pickAndAddDocument() async {
      if (selectedDocType.value.isEmpty ) {
        showCommonDialog(
          title: 'Validation Error',
          message: 'Please select document type.',
          isError: true,
        );
        return;
      }

      try {
        FilePickerResult? pickerResult = await FilePicker.platform.pickFiles(
          allowMultiple: true,
        );
        if (pickerResult != null) {
          for (var file in pickerResult.files) {
            if (file.path != null) {
              tempDocFiles.add({
                'name': file.name,
                'path': file.path!,
                'size': file.size,
              });
            }
          }
        }
      } catch (e) {
        print("Error picking document: $e");
      }
    }

    Future<void> saveSelectedDocument() async {
      if (selectedDocType.value.isEmpty) {
        showCommonDialog(
          title: 'Validation Error',
          message: 'Please select document type.',
          isError: true,
        );
        return;
      }
      if (tempDocFiles.isEmpty) {
        showCommonDialog(
          title: 'Validation Error',
          message: 'Please select or upload at least one document file first.',
          isError: true,
        );
        return;
      }

      for (var file in tempDocFiles) {
        final uniqueId = generateUniqueId();
        final newDoc = {
          'uniqueId': uniqueId,
          'category': selectedDocType.value,
          'docNumber': docNumberCtrl.text,
          'description': docDescriptionCtrl.text,
          'fileName': file['name'],
          'filePath': file['path'],
          'fileSize': file['size'],
          'isUploaded': false,
        };
        uploadedDocs.add(newDoc);
      }

      // Clear fields and temp variables
      docNumberCtrl.clear();
      docNumber.value = '';
      docDescriptionCtrl.clear();
      selectedDocType.value = '';
      tempDocFiles.clear();

      // Upload immediately if Job Sheet ID exists (Edit mode)
      if (jobSheetId.value.isNotEmpty) {
        await uploadDocumentsToServer();
      }
    }

    Future<void> uploadSingleDocument(Map<String, dynamic> doc) async {
      await uploadDocumentsToServer();
    }

    Future<bool> uploadComplaintAttachment(String uniqueId, Map<String, dynamic> att, {String? complaintId}) async {
      if (jobSheetId.value.isEmpty) return false;

      try {
        final path = att['path']?.toString() ?? '';
        final name = att['name']?.toString() ?? 'attachment';

        String cleanPath = path;
        if (cleanPath.startsWith('file://')) {
          cleanPath = cleanPath.replaceFirst('file://', '');
        }

        final file = io.File(cleanPath);
        if (!file.existsSync()) {
          debugPrint("uploadComplaintAttachment: File does not exist at path: $cleanPath");
          return false;
        }

        final cleanPathLower = cleanPath.toLowerCase();
        final extFromName = name.contains('.') ? name.split('.').last.toLowerCase() : '';
        final extFromPath = cleanPathLower.contains('.') ? cleanPathLower.split('.').last.split('?').first : '';
        final extension = extFromName.isNotEmpty ? extFromName : extFromPath;

        String mimeType = 'image/jpeg';
        if (extension == 'pdf') {
          mimeType = 'application/pdf';
        } else if (extension == 'png') {
          mimeType = 'image/png';
        } else if (extension == 'wav' ||
            extension == 'mp3' ||
            extension == 'm4a' ||
            extension == 'aac' ||
            name.toLowerCase().contains('audio') ||
            cleanPathLower.contains('audio')) {
          mimeType = 'audio/wav';
        }

        final fileSize = (att['size'] != null && att['size'] != 0) ? att['size'] : file.lengthSync();

        final complaintDbId = (complaintId != null && complaintId.isNotEmpty) ? complaintId : null;
        final targetId = complaintDbId ?? uniqueId;
        final targetUniqueId = uniqueId.isNotEmpty ? uniqueId : targetId;

        final uploadFiles = [
          MultipartFilePath(
            field: 'files',
            path: cleanPath,
            filename: '${targetUniqueId}_$name',
            contentType: MediaType.parse(mimeType),
          ),
        ];

        final filesMeta = {
          "id": targetId,
          "name": name,
          "size": fileSize,
          "type": mimeType,
          "lastModified": DateTime.now().millisecondsSinceEpoch,
          "objectURL": "",
          "originalFile": {},
          "documentType": "DriverComplaint",
          "documentNumber": jobSheetId.value,
          "description": "",
          "uniqueId": targetUniqueId,
          if (complaintDbId != null) "complaintId": complaintDbId,
          if (complaintDbId != null) "driverComplaintId": complaintDbId,
        };

        debugPrint('=== [API CALL: UPLOAD COMPLAINT ATTACHMENT (MULTIPART)] ===');
        debugPrint('filesMeta: ${jsonEncode(filesMeta)}');

        final res = await _repository.updateJobSheetMultipart(
          jobSheetId.value,
          fields: {
            'data': jsonEncode({}),
            'filesMeta': jsonEncode(filesMeta),
          },
          files: uploadFiles,
        );
        debugPrint('=== [API RESPONSE: UPLOAD COMPLAINT ATTACHMENT] ===: $res');
        return res != null && (
          res['status'] == 'success' ||
          res['status'] == 'success_uploaded' ||
          res['success'] == true ||
          (res is Map && res['data'] != null)
        );
      } catch (e) {
        debugPrint("Error uploading complaint attachment: $e");
        return false;
      }
    }

    Future<void> uploadPendingComplaintAttachments() async {
      for (final c in complaints) {
        for (var att in c.attachments) {
          final path = att['path']?.toString() ?? '';
          final isUploaded = att['isUploaded'] == true || path.startsWith('http') || att['id'] != null;
          if (path.isNotEmpty && !isUploaded) {
            final uploaded = await uploadComplaintAttachment(c.uniqueId, att, complaintId: c.id);
            if (uploaded) {
              att['isUploaded'] = true;
              att['id'] = 'uploaded_${DateTime.now().millisecondsSinceEpoch}';
            }
          }
        }
      }
    }

    Future<bool> uploadPmAttachment(String uniqueId, Map<String, dynamic> att, {String? pmId}) async {
      if (jobSheetId.value.isEmpty) return false;

      try {
        final path = att['path']?.toString() ?? '';
        final name = att['name']?.toString() ?? 'attachment';

        String cleanPath = path;
        if (cleanPath.startsWith('file://')) {
          cleanPath = cleanPath.replaceFirst('file://', '');
        }

        final file = io.File(cleanPath);
        if (!file.existsSync()) {
          debugPrint("uploadPmAttachment: File does not exist at path: $cleanPath");
          return false;
        }

        final cleanPathLower = cleanPath.toLowerCase();
        final extFromName = name.contains('.') ? name.split('.').last.toLowerCase() : '';
        final extFromPath = cleanPathLower.contains('.') ? cleanPathLower.split('.').last.split('?').first : '';
        final extension = extFromName.isNotEmpty ? extFromName : extFromPath;

        String mimeType = 'image/jpeg';
        if (extension == 'pdf') {
          mimeType = 'application/pdf';
        } else if (extension == 'png') {
          mimeType = 'image/png';
        } else if (extension == 'wav' ||
            extension == 'mp3' ||
            extension == 'm4a' ||
            extension == 'aac' ||
            name.toLowerCase().contains('audio') ||
            cleanPathLower.contains('audio')) {
          mimeType = 'audio/wav';
        }

        final fileSize = (att['size'] != null && att['size'] != 0) ? att['size'] : file.lengthSync();

        final pmDbId = (pmId != null && pmId.isNotEmpty) ? pmId : null;
        final targetId = pmDbId ?? uniqueId;
        final targetUniqueId = uniqueId.isNotEmpty ? uniqueId : targetId;

        final uploadFiles = [
          MultipartFilePath(
            field: 'files',
            path: cleanPath,
            filename: '${targetUniqueId}_$name',
            contentType: MediaType.parse(mimeType),
          ),
        ];

        final filesMeta = {
          "id": targetId,
          "name": name,
          "size": fileSize,
          "type": mimeType,
          "lastModified": DateTime.now().millisecondsSinceEpoch,
          "objectURL": "",
          "originalFile": {},
          "documentType": "PreventiveMaintenance",
          "documentNumber": jobSheetId.value,
          "description": "",
          "uniqueId": targetUniqueId,
          if (pmDbId != null) "preventiveMaintenanceId": pmDbId,
          if (pmDbId != null) "pmId": pmDbId,
        };

        debugPrint('=== [API CALL: UPLOAD PM ATTACHMENT (MULTIPART)] ===');
        debugPrint('filesMeta: ${jsonEncode(filesMeta)}');

        final res = await _repository.updateJobSheetMultipart(
          jobSheetId.value,
          fields: {
            'data': jsonEncode({}),
            'filesMeta': jsonEncode(filesMeta),
          },
          files: uploadFiles,
        );
        debugPrint('=== [API RESPONSE: UPLOAD PM ATTACHMENT] ===: $res');
        return res != null && (
          res['status'] == 'success' ||
          res['status'] == 'success_uploaded' ||
          res['success'] == true ||
          (res is Map && res['data'] != null)
        );
      } catch (e) {
        debugPrint("Error uploading PM attachment: $e");
        return false;
      }
    }

    Future<void> uploadPendingPmAttachments() async {
      for (final pm in pmChecklist) {
        for (var att in pm.attachments) {
          final path = att['path']?.toString() ?? '';
          final isUploaded = att['isUploaded'] == true || path.startsWith('http') || att['id'] != null;
          if (path.isNotEmpty && !isUploaded) {
            final uploaded = await uploadPmAttachment(pm.uniqueId, att, pmId: pm.id);
            if (uploaded) {
              att['isUploaded'] = true;
              att['id'] = 'uploaded_${DateTime.now().millisecondsSinceEpoch}';
            }
          }
        }
      }
      for (final pm in deletedPmChecklist) {
        for (var att in pm.attachments) {
          final path = att['path']?.toString() ?? '';
          final isUploaded = att['isUploaded'] == true || path.startsWith('http') || att['id'] != null;
          if (path.isNotEmpty && !isUploaded) {
            final uploaded = await uploadPmAttachment(pm.uniqueId, att, pmId: pm.id);
            if (uploaded) {
              att['isUploaded'] = true;
              att['id'] = 'uploaded_${DateTime.now().millisecondsSinceEpoch}';
            }
          }
        }
      }
    }

    // --- Tab Transitions & Server Synced Updates ---

    Future<void> goToNextStep() async {
      final next = currentStep.value + 1;
      if (next <= 8) {
        // Transitioning from Deleted PM Tasks tab:
        if (currentStep.value == 7) {
          if (hasRevertedPmItem.value) {
            final success = await saveIntermediateStepData(); // Only hit API if item was reverted
            if (!success) return;
            hasRevertedPmItem.value = false;
          }
          goToStep(next); // Else skip API and go directly to next tab
          return;
        }

        // Standard step saving...
        final success = await saveIntermediateStepData();
        if (!success) return;
        if (next == 3 && !isEditMode) {
          await fetchPmChecklistAndHistory();
        }
        if (next == 4) {
          await fetchMaterialsAgainstJobSheet();
        }
        if (next == 5) {
          await fetchActiveToolsByVehicle();
        }
        if (next == 6) {
          await fetchDocumentTypes();
        }
        if (next == 7) {
          try {
            await uploadDocumentsToServer();
          } catch (_) {
            return;
          }
        }
        goToStep(next);
      }
    }

    String? cleanString(String? input) {
      if (input == null) return null;
      final trimmed = input.trim();
      if (trimmed.isEmpty || trimmed == '-' || trimmed == '—' || trimmed == 'null') {
        return null;
      }
      return trimmed;
    }

    Map<String, dynamic> buildPayload({bool isSubmit = false}) {
      final locObj = locations.firstWhereOrNull((l) => l['id'] == selectedLocationId.value);
      final locationName = selectedLocationName.value.isNotEmpty
          ? selectedLocationName.value
          : (locObj?['locationName']?.toString() ?? '');

      final supObj = supervisors.firstWhereOrNull((s) => s['id']?.toString() == selectedSupervisorId.value);
      final supervisorName = selectedSupervisorName.value.isNotEmpty
          ? selectedSupervisorName.value
          : (supObj?['nameCode']?.toString() ?? supObj?['name']?.toString() ?? '');

      // Safe parsing for licenseValidTill
      DateTime? parsedLicExpiry;
      if (driverLicExpiryCtrl.text.isNotEmpty && driverLicExpiryCtrl.text != '-') {
        try {
          parsedLicExpiry = DateFormat('dd-MMM-yyyy').parse(driverLicExpiryCtrl.text);
        } catch (_) {
          try {
            parsedLicExpiry = DateTime.tryParse(driverLicExpiryCtrl.text);
          } catch (_) {}
        }
      }

      final payload = <String, dynamic>{
        'locationId': cleanString(selectedLocationId.value),
        'locationName': cleanString(locationName),
        'jobSheetNumber': cleanString(jobSheetNumber.value),
        'typeId': cleanString(selectedJobSheetTypeId.value),
        'vehicleId': cleanString(selectedVehicleId.value),
        'vehicleNumber': cleanString(selectedVehicleNumber.value),
        'workshopType': cleanString(selectedWorkshopType.value) ?? 'OWN',
        'workshopVendorId': selectedWorkshopType.value == 'OUTSIDE'
            ? cleanString(selectedWorkshopVendorId.value)
            : null,
        'vehicleInDate': vehicleInDate.value?.toUtc().toIso8601String(),
        'kmReading': (int.tryParse(currentKmCtrl.text) ?? 0) + (int.tryParse(addKmRunCtrl.text) ?? 0),
        'addKmRun': int.tryParse(addKmRunCtrl.text) ?? 0,
        'prevKmReading': int.tryParse(prevKmReadingCtrl.text) ?? 0,
        'kmRun': int.tryParse(kmRunCtrl.text) ?? 0,
        'expectedCompletionDate': expectedCompletionDate.value?.toUtc().toIso8601String(),
        'supervisorId': cleanString(selectedSupervisorId.value),
        'supervisorName': cleanString(supervisorName),
        'tyreSupervisorId': cleanString(selectedTyreSupervisorId.value),
        'driverId': cleanString(selectedDriverId.value),
        'driverName': cleanString(driverNameCtrl.text),
        'remarks': cleanString(remarksCtrl.text),
        'licenseNumber': cleanString(driverLicCtrl.text),
        'licenseValidTill': parsedLicExpiry?.toUtc().toIso8601String(),
        'totalTyres': int.tryParse(totalTyresCtrl.text) ?? 0,
        'modelName': cleanString(vehicleModelCtrl.text),
        'tripSheetNumber': cleanString(tripSheetNumberCtrl.text),
        'tripSheetStatus': cleanString(tripSheetStatusCtrl.text),
        'lastJobSheetNo': cleanString(lastJobSheetNoCtrl.text),
        'storeId': cleanString(selectedMainStoreId.value),
        if (isSubmit) 'submit': true,
      };

      // Relations are ONLY added to payload when jobsheet has already been created (Edit/Update mode)
      if (jobSheetId.value.isNotEmpty) {
        // Only include documents that have a valid database ID
        final savedDocs = uploadedDocs.where((doc) => doc['id'] != null).toList();

        payload['attachments'] = savedDocs.map((doc) {
          final isRemote = doc['filePath'].toString().startsWith('http');
          String cleanUrl = doc['filePath'] ?? '';
          if (isRemote) {
            final uri = Uri.tryParse(doc['filePath'].toString());
            if (uri != null && uri.path.contains('/development/')) {
              cleanUrl = 'development' + uri.path.split('/development').last;
            }
          }
          return {
            'id': doc['id'],
            'moduleName': 'JobSheet',
            'documentType': doc['category'],
            'documentNumber': doc['docNumber'],
            'description': doc['description'] ?? '',
            'attachmentUrl': cleanUrl,
          };
        }).toList();

        // Add complaints data (Tab 2) - Only include actual driver complaints
        int lineNo = 1;
        final List<Map<String, dynamic>> complaintPayloads = [];
        for (var c in complaints) {
          if (c.complaintController.text.isEmpty) {
            continue;
          }
          final workItemIdsStr = c.selectedWorkItemId.value;
          final List<String> workItemIds = workItemIdsStr.contains(',')
              ? workItemIdsStr.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList()
              : (workItemIdsStr.trim().isNotEmpty ? [workItemIdsStr.trim()] : []);

          final workItemLabelsStr = c.selectedWorkItemLabel.value;
          final List<String> workItemLabels = workItemLabelsStr.contains(',')
              ? workItemLabelsStr.split(',').map((s) => s.trim()).toList()
              : (workItemLabelsStr.trim().isNotEmpty ? [workItemLabelsStr.trim()] : []);

          final String? docFileName = c.attachments.isNotEmpty ? cleanString(c.attachments.first['name']?.toString()) : null;

          if (workItemIds.isEmpty) {
            complaintPayloads.add({
              'id': c.id,
              'lineNo': lineNo++,
              'complaintDate': c.dateController.text.isNotEmpty
                  ? DateFormat('dd-MMM-yyyy HH:mm').parse(c.dateController.text).toUtc().toIso8601String()
                  : DateTime.now().toUtc().toIso8601String(),
              'workGroupId': cleanString(c.selectedWorkGroupId.value),
              'workGroupName': cleanString(c.selectedWorkGroupLabel.value),
              'workItemId': null,
              'workItemIds': <String>[],
              'workItemName': null,
              'moveToWorkList': c.moveToWorkList.value,
              'complaint': c.complaintController.text,
              'actionRemarks': c.remarksController.text,
              'uniqueId': c.uniqueId,
              'documentFileName': docFileName,
              'audioUniqueId': null,
              'documentUniqueId': null,
            });
          } else {
            for (int i = 0; i < workItemIds.length; i++) {
              final idVal = workItemIds[i];
              final labelVal = i < workItemLabels.length ? workItemLabels[i] : c.selectedWorkItemLabel.value;
              complaintPayloads.add({
                'id': i == 0 ? c.id : null,
                'lineNo': lineNo++,
                'complaintDate': c.dateController.text.isNotEmpty
                    ? DateFormat('dd-MMM-yyyy HH:mm').parse(c.dateController.text).toUtc().toIso8601String()
                    : DateTime.now().toUtc().toIso8601String(),
                'workGroupId': cleanString(c.selectedWorkGroupId.value),
                'workGroupName': cleanString(c.selectedWorkGroupLabel.value),
                'workItemId': cleanString(idVal),
                'workItemIds': [cleanString(idVal)!],
                'workItemName': cleanString(labelVal),
                'moveToWorkList': c.moveToWorkList.value,
                'complaint': c.complaintController.text,
                'actionRemarks': c.remarksController.text,
                'uniqueId': i == 0 ? c.uniqueId : '${c.uniqueId}_$i',
                'documentFileName': docFileName,
                'audioUniqueId': null,
                'documentUniqueId': null,
              });
            }
          }
        }
        payload['driverComplaints'] = complaintPayloads;

        List<Map<String, dynamic>> getMechanicsForPm(PMChecklistItem pm) {
          final matching = assignedMechanics.where((m) {
            final mWorkItemId = m['workItemId']?.toString();
            final mPmId = m['preventiveMaintenanceId']?.toString() ?? m['pmId']?.toString();
            if (mPmId != null && mPmId.isNotEmpty && pm.id != null && pm.id!.isNotEmpty && mPmId == pm.id) {
              return true;
            }
            if (mWorkItemId != null && mWorkItemId.isNotEmpty && mWorkItemId == pm.workItemId) {
              final mWGroupId = m['workSubGroupId']?.toString() ?? m['workGroupId']?.toString();
              if (mWGroupId != null && mWGroupId.isNotEmpty && pm.workGroupId.isNotEmpty) {
                return mWGroupId == pm.workGroupId;
              }
              return true;
            }
            return false;
          }).toList();

          return matching.map((m) {
            final wGId = cleanString(m['workSubGroupId']?.toString() ?? m['workGroupId']?.toString() ?? pm.workGroupId);
            final wGName = cleanString(m['workSubGroupName']?.toString() ?? m['workGroupLabel']?.toString() ?? pm.workGroupDesc) ?? '';
            final wItemId = cleanString(m['workItemId']?.toString() ?? pm.workItemId);

            return {
              'id': cleanString(m['id']?.toString()),
              'mechanicId': cleanString(m['mechanicId']?.toString()),
              'name': m['name']?.toString() ?? '',
              'email': cleanString(m['email']?.toString()),
              'phone': cleanString(m['phone']?.toString()),
              'mechanicType': m['mechanicType']?.toString() ?? 'Own',
              'skillLevel': cleanString(m['skillLevel']?.toString()),
              'fromDate': cleanString(m['fromDate']?.toString() ?? m['startDate']?.toString()),
              'toDate': cleanString(m['toDate']?.toString() ?? m['endDate']?.toString()),
              'workSubGroupId': wGId,
              'workSubGroupName': wGName,
              'workItemId': wItemId,
            };
          }).toList();
        }

        // Active items & moved driver complaints (Work List)
        int pmLineNo = 1;
        final List<Map<String, dynamic>> pmListPayload = [];
        final Set<String> processedWorkItemIds = {};

        // 1. Driver complaints moved to work list that are NOT in preventive maintenance schedule (placed first)
        for (var c in complaints) {
          if (!c.moveToWorkList.value) continue;
          final workItemIdsStr = c.selectedWorkItemId.value;
          final List<String> workItemIds = workItemIdsStr.contains(',')
              ? workItemIdsStr.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList()
              : (workItemIdsStr.trim().isNotEmpty ? [workItemIdsStr.trim()] : []);
          final workItemLabelsStr = c.selectedWorkItemLabel.value;
          final List<String> workItemLabels = workItemLabelsStr.contains(',')
              ? workItemLabelsStr.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList()
              : (workItemLabelsStr.trim().isNotEmpty ? [workItemLabelsStr.trim()] : []);

          for (int i = 0; i < workItemIds.length; i++) {
            final idVal = workItemIds[i];
            final labelVal = i < workItemLabels.length ? workItemLabels[i] : idVal;

            final cleanIdLower = idVal.toLowerCase().trim();
            if (processedWorkItemIds.contains(cleanIdLower)) continue;
            processedWorkItemIds.add(cleanIdLower);

            final bool inPm = isWorkItemInPreventive(workItemId: idVal, workItemLabel: labelVal);
            final matchedPm = pmChecklist.firstWhereOrNull((pm) =>
                (pm.workItemId.isNotEmpty && pm.workItemId.toLowerCase().trim() == cleanIdLower) ||
                (c.uniqueId.isNotEmpty && pm.uniqueId.isNotEmpty && pm.uniqueId == c.uniqueId));

            final dummyPm = PMChecklistItem(
              scheduleDetailId: '',
              selected: false,
              workGroupDesc: c.selectedWorkGroupLabel.value,
              workItemName: c.selectedWorkItemLabel.value,
              remarksVal: '',
              isMandatory: false,
              workGroupId: c.selectedWorkGroupId.value,
              workItemId: idVal,
            );

            final bool hasScheduleDetail = matchedPm != null &&
                matchedPm.scheduleDetailId.isNotEmpty &&
                matchedPm.scheduleDetailId != 'null';

            if (inPm && hasScheduleDetail) {
              // Item is in preventives coming from the API WITH valid scheduleDetailId -> isPreventive: true, isDriverComplaint: false
              pmListPayload.add({
                'id': cleanString(matchedPm.id),
                'lineNo': pmLineNo++,
                'selected': matchedPm.isSelected.value,
                'additional': matchedPm.additional,
                'isPreventive': true,
                'isRemoved': false,
                'isDriverComplaint': false,
                'reason': cleanString(matchedPm.reason.value),
                'scheduleDetailId': cleanString(matchedPm.scheduleDetailId),
                'workGroupId': cleanString(matchedPm.workGroupId.isNotEmpty ? matchedPm.workGroupId : c.selectedWorkGroupId.value),
                'workItemId': cleanString(idVal),
                'lastJobDate': matchedPm.lastJobDate,
                'lastJobKmRun': matchedPm.lastJobKmRun,
                'dueKm': matchedPm.dueKm != null && matchedPm.dueKm != '—' ? int.tryParse(matchedPm.dueKm!) : null,
                'dueDate': matchedPm.dueDate,
                'overdueKm': matchedPm.overdueKm != null && matchedPm.overdueKm != '—' ? int.tryParse(matchedPm.overdueKm!) : null,
                'overdueDays': matchedPm.overdueDays != null && matchedPm.overdueDays != '—' ? int.tryParse(matchedPm.overdueDays!) : null,
                'remarks': matchedPm.remarks.value.isNotEmpty
                    ? matchedPm.remarks.value
                    : (c.remarksController.text.isNotEmpty ? c.remarksController.text : ""),
                'mandatory': matchedPm.isMandatory,
                'uniqueId': cleanString(matchedPm.uniqueId),
                'mechanics': getMechanicsForPm(matchedPm),
              });
            } else {
              // Item does not have a valid schedule detail -> isPreventive: false, additional: true, scheduleDetailId: null (Matches Web!)
              pmListPayload.add({
                'id': cleanString(matchedPm?.id),
                'lineNo': pmLineNo++,
                'selected': matchedPm?.isSelected.value ?? false,
                'additional': true,
                'isPreventive': false,
                'isRemoved': false,
                'isDriverComplaint': false,
                'reason': null,
                'scheduleDetailId': null,
                'workGroupId': cleanString(c.selectedWorkGroupId.value),
                'workItemId': cleanString(idVal),
                'lastJobDate': null,
                'lastJobKmRun': null,
                'dueKm': null,
                'dueDate': null,
                'overdueKm': null,
                'overdueDays': 0,
                'remarks': (matchedPm != null && matchedPm.remarks.value.isNotEmpty)
                    ? matchedPm.remarks.value
                    : c.remarksController.text,
                'mandatory': false,
                'uniqueId': i == 0 ? c.uniqueId : '${c.uniqueId}_$i',
                'mechanics': getMechanicsForPm(dummyPm),
              });
            }
          }
        }

        // 2. Active preventive items from schedule (Work List) -> isRemoved: false (placed next)
        for (final pm in pmChecklist) {
          final cleanIdLower = pm.workItemId.toLowerCase().trim();
          if (processedWorkItemIds.contains(cleanIdLower)) continue;
          processedWorkItemIds.add(cleanIdLower);

          final bool hasScheduleDetail = pm.scheduleDetailId.isNotEmpty && pm.scheduleDetailId != 'null';
          final bool isFetchedPm = fetchedPmWorkItemIds.isEmpty || fetchedPmWorkItemIds.contains(cleanIdLower);
          final bool isTruePm = pm.isPreventive || ((isFetchedPm || hasScheduleDetail) && hasScheduleDetail);

          if (isTruePm) {
            pmListPayload.add({
              'id': pm.id,
              'lineNo': pmLineNo++,
              'selected': pm.isSelected.value,
              'additional': pm.additional,
              'isPreventive': true,
              'isRemoved': false,
              'isDriverComplaint': false,
              'reason': cleanString(pm.reason.value),
              'scheduleDetailId': cleanString(pm.scheduleDetailId),
              'workGroupId': cleanString(pm.workGroupId),
              'workItemId': cleanString(pm.workItemId),
              'lastJobDate': pm.lastJobDate,
              'lastJobKmRun': pm.lastJobKmRun,
              'dueKm': pm.dueKm != null && pm.dueKm != '—' ? int.tryParse(pm.dueKm!) : null,
              'dueDate': pm.dueDate,
              'overdueKm': pm.overdueKm != null && pm.overdueKm != '—' ? int.tryParse(pm.overdueKm!) : null,
              'overdueDays': pm.overdueDays != null && pm.overdueDays != '—' ? int.tryParse(pm.overdueDays!) : null,
              'remarks': pm.remarks.value,
              'mandatory': pm.isMandatory,
              'uniqueId': cleanString(pm.uniqueId),
              'workStatus': pm.workStatus.value.isNotEmpty ? pm.workStatus.value : 'Pending',
              'mechanics': getMechanicsForPm(pm),
            });
          } else {
            // No valid schedule detail -> isPreventive: false, additional: true
            pmListPayload.add({
              'id': pm.id,
              'lineNo': pmLineNo++,
              'selected': pm.isSelected.value,
              'additional': true,
              'isPreventive': false,
              'isRemoved': false,
              'isDriverComplaint': false,
              'reason': cleanString(pm.reason.value),
              'scheduleDetailId': null,
              'workGroupId': cleanString(pm.workGroupId),
              'workItemId': cleanString(pm.workItemId),
              'lastJobDate': null,
              'lastJobKmRun': null,
              'dueKm': null,
              'dueDate': null,
              'overdueKm': null,
              'overdueDays': 0,
              'remarks': pm.remarks.value.isNotEmpty ? pm.remarks.value : "",
              'mandatory': false,
              'uniqueId': cleanString(pm.uniqueId),
              'mechanics': getMechanicsForPm(pm),
            });
          }
        }

        // 3. Deleted / Missed items (Missed Preventives) -> isRemoved: true
        final List<Map<String, dynamic>> deletedPmListPayload = deletedPmChecklist.map((pm) {
          final cleanIdLower = pm.workItemId.toLowerCase().trim();
          final bool hasScheduleDetail = pm.scheduleDetailId.isNotEmpty && pm.scheduleDetailId != 'null';
          final bool isFetchedPm = fetchedPmWorkItemIds.isEmpty || fetchedPmWorkItemIds.contains(cleanIdLower);
          final bool isTruePm = pm.isPreventive || ((isFetchedPm || hasScheduleDetail) && hasScheduleDetail);

          return {
            'id': pm.id,
            'lineNo': pmLineNo++,
            'selected': pm.isSelected.value,
            'additional': pm.additional,
            'isPreventive': isTruePm ? true : false,
            'isRemoved': true,
            'isDriverComplaint': false,
            'reason': cleanString(pm.reason.value),
            'scheduleDetailId': isTruePm ? cleanString(pm.scheduleDetailId) : null,
            'workGroupId': pm.workGroupId.isEmpty ? null : pm.workGroupId,
            'workItemId': pm.workItemId.isEmpty ? null : pm.workItemId,
            'lastJobDate': isTruePm ? pm.lastJobDate : null,
            'lastJobKmRun': isTruePm ? pm.lastJobKmRun : null,
            'dueKm': isTruePm && pm.dueKm != null && pm.dueKm != '—' ? int.tryParse(pm.dueKm!) : null,
            'dueDate': isTruePm ? pm.dueDate : null,
            'overdueKm': isTruePm && pm.overdueKm != null && pm.overdueKm != '—' ? int.tryParse(pm.overdueKm!) : null,
            'overdueDays': isTruePm && pm.overdueDays != null && pm.overdueDays != '—' ? int.tryParse(pm.overdueDays!) : null,
            'remarks': pm.remarks.value,
            'mandatory': isTruePm ? pm.isMandatory : false,
            'uniqueId': isTruePm ? null : cleanString(pm.uniqueId),
            'workStatus': pm.workStatus.value.isNotEmpty ? pm.workStatus.value : 'Pending',
            'mechanics': <Map<String, dynamic>>[],
          };
        }).toList();

        // Combine both active and deleted lists
        pmListPayload.addAll(deletedPmListPayload);
        payload['preventiveMaintenances'] = pmListPayload;

        // Material Requirements
        int matLineNo = 1;
        payload['materialRequirements'] = addedMaterials.map((m) {
          final storeIdVal = m.storeId.isNotEmpty
              ? m.storeId
              : (selectedStoreId.value.isNotEmpty
                  ? selectedStoreId.value
                  : selectedMainStoreId.value);
          return {
            'id': cleanString(m.id),
            'storeId': cleanString(storeIdVal),
            'lineNo': matLineNo++,
            'itemGroupId': cleanString(m.itemGroupId),
            'itemSubGroupId': cleanString(m.itemSubGroupId),
            'itemId': cleanString(m.itemId),
            'stockStatusId': cleanString(m.stockStatusId != null && m.stockStatusId!.isNotEmpty
                ? m.stockStatusId
                : (selectedStockStatusId.value.isNotEmpty ? selectedStockStatusId.value : 'f8111986-8936-44c0-a22d-0bcbbad21479')),
            'inventoryStatusId': cleanString(m.inventoryStatusId),
            'availableQty': m.availableQty,
            'requiredQty': m.requiredQty,
            'approvedQty': m.id == null ? null : m.approvedQty,
            'issuedQty': m.issuedQty,
            'pendingQty': m.pendingQty,
            'consumedQty': m.consumedQty,
            'remarks': m.remarks,
            'make': m.make,
            'model': m.model,
            if (m.workItemId != null && m.workItemId!.isNotEmpty) 'workItemId': cleanString(m.workItemId),
          };
        }).toList();
      }

      return payload;
    }

    Future<bool> saveIntermediateStepData({bool isSubmit = false}) async {
      // 1. Frontend validation for Tab 1 (Basic Details)
      if (currentStep.value == 0 || isSubmit) {
        if (selectedLocationId.value.trim().isEmpty) {
          showCommonDialog(title: 'Required Field', message: 'Location selection is required.', isError: true);
          return false;
        }
        if (selectedMainStoreId.value.trim().isEmpty) {
          showCommonDialog(title: 'Required Field', message: 'Store selection is required.', isError: true);
          return false;
        }
        if (selectedJobSheetTypeId.value.trim().isEmpty) {
          showCommonDialog(title: 'Required Field', message: 'Job Sheet Type selection is required.', isError: true);
          return false;
        }
        if (selectedWorkshopType.value.trim().isEmpty) {
          showCommonDialog(title: 'Required Field', message: 'Workshop Type selection is required.', isError: true);
          return false;
        }
        if (selectedVehicleId.value.trim().isEmpty) {
          showCommonDialog(title: 'Required Field', message: 'Vehicle selection is required.', isError: true);
          return false;
        }
        if (vehicleInDate.value == null) {
          showCommonDialog(title: 'Required Field', message: 'Vehicle In Date is required.', isError: true);
          return false;
        }
        if (expectedCompletionDate.value == null) {
          showCommonDialog(title: 'Required Field', message: 'Completion Date is required.', isError: true);
          return false;
        }
        if (expectedCompletionDate.value!.isBefore(vehicleInDate.value!)) {
          showCommonDialog(
            title: 'Validation Error',
            message: 'Expected Completion Date cannot be earlier than Vehicle In Date.',
            isError: true,
          );
          return false;
        }
        if (currentKmCtrl.text.trim().isEmpty) {
          showCommonDialog(title: 'Required Field', message: 'Current KM is required.', isError: true);
          return false;
        }

        // Validate Current KM is not less than Previous KM Reading
        final currentKmVal = int.tryParse(currentKmCtrl.text.trim()) ?? 0;
        final prevKmVal = int.tryParse(prevKmReadingCtrl.text.trim()) ?? 0;
        if (currentKmVal < prevKmVal) {
          validateCurrentKm();
          showCommonDialog(
            title: 'Validation Error',
            message: 'Current KM ($currentKmVal) cannot be less than Previous KM Reading ($prevKmVal).',
            isError: true,
          );
          return false;
        }

        if (selectedSupervisorId.value.trim().isEmpty) {
          showCommonDialog(title: 'Required Field', message: 'Supervisor selection is required.', isError: true);
          return false;
        }
      }

      isSubmitting.value = true;
      try {
        if (isRecording.value) {
          await stopRecording();
        }

        final currentPayload = buildPayload(isSubmit: isSubmit);
        final uploadFiles = <MultipartFilePath>[];

        final hasPendingDocs = uploadedDocs.any((d) =>
            (d['id'] == null || d['isUploaded'] != true) &&
            d['filePath'] != null &&
            !d['filePath'].toString().startsWith('http'));
        final hasPendingComplaints = complaints.any((c) => c.attachments.any(
            (a) => a['isUploaded'] != true && a['path'] != null && !a['path'].toString().startsWith('http')));
        final hasPendingPm = pmChecklist.any((pm) => pm.attachments.any(
            (a) => a['isUploaded'] != true && a['path'] != null && !a['path'].toString().startsWith('http')));
        final hasPendingUploads = hasPendingDocs || hasPendingComplaints || hasPendingPm;

        if (!isSubmit && isEditMode && lastSavedPayload != null && !hasRevertedPmItem.value && uploadFiles.isEmpty && !hasPendingUploads) {
          final isSame = jsonEncode(lastSavedPayload) == jsonEncode(currentPayload);
          if (isSame) {
            debugPrint('\n======================================================================');
            debugPrint('=== [JOB SHEET SAVE: NO CHANGES DETECTED] ===');
            debugPrint('Action: SAVE (NO CHANGES)');
            debugPrint('API URL: ${Endpoints.updateJobSheet(jobSheetId.value)}');
            _debugLogFullJson('CURRENT PAYLOAD', currentPayload);
            debugPrint('No changes detected in Job Sheet form compared to last saved state. Skipping API update call.');
            debugPrint('======================================================================\n');
            return true;
          }
        }

        const hasAudio = false;
        Map<String, dynamic>? complaintAudioMeta;

        if (jobSheetId.value.isNotEmpty) {
          // --- Update Mode (PUT) ---
          final Uri uri = Endpoints.updateJobSheet(jobSheetId.value);
          final updatedPayload = buildPayload(isSubmit: isSubmit);

          debugPrint('\n======================================================================');
          debugPrint('>>> [JOB SHEET ${isSubmit ? "SUBMIT" : "SAVE"} API REQUEST (PUT)] >>>');
          debugPrint('Action: ${isSubmit ? "SUBMIT" : "SAVE"}');
          debugPrint('API URL: $uri');
          _debugLogFullJson('COMPLETE REQUEST PAYLOAD', updatedPayload);
          debugPrint('======================================================================');

          dynamic res;
          if (hasAudio) {
            debugPrint('Payload filesMeta: ${jsonEncode(complaintAudioMeta)}');
            res = await _repository.updateJobSheetMultipart(
              jobSheetId.value,
              fields: {
                'data': jsonEncode(updatedPayload),
                'filesMeta': jsonEncode(complaintAudioMeta),
              },
              files: uploadFiles,
            );
          } else {
            res = await _repository.updateJobSheetJson(jobSheetId.value, updatedPayload);
          }

          debugPrint('\n======================================================================');
          debugPrint('<<< [JOB SHEET ${isSubmit ? "SUBMIT" : "SAVE"} API RESPONSE (PUT)] <<<');
          debugPrint('Action: ${isSubmit ? "SUBMIT" : "SAVE"}');
          debugPrint('API URL: $uri');
          _debugLogFullJson('COMPLETE SERVER RESPONSE', res);
          debugPrint('======================================================================\n');

          if (res is! Map || res['status'] != 'success') {
            showCommonDialog(title: 'Sync Failed', message: res?['message'] ?? 'Error updating data.', isError: true);
            return false;
          }
          if (isSubmit) {
            jobSheetStatus.value = 'SUBMITTED';
          }

          // 1. Upload pending complaint and PM attachments
          await uploadPendingComplaintAttachments();
          await uploadPendingPmAttachments();

          // 2. Upload pending documents
          if (hasPendingDocs) {
            await uploadDocumentsToServer();
          }

          lastSavedPayload = buildPayload();
          if (Get.isRegistered<JobSheetController>()) {
            Get.find<JobSheetController>().fetch(reset: true);
          }
          return true;
        } else {
          // --- Create Mode (POST) ---
          final Uri uri = Endpoints.addJobSheet();

          debugPrint('\n======================================================================');
          debugPrint('>>> [JOB SHEET ${isSubmit ? "SUBMIT" : "SAVE"} API REQUEST (POST)] >>>');
          debugPrint('Action: ${isSubmit ? "SUBMIT" : "SAVE"}');
          debugPrint('API URL: $uri');
          _debugLogFullJson('COMPLETE REQUEST PAYLOAD', currentPayload);
          debugPrint('======================================================================');

          dynamic res;
          if (hasAudio) {
            debugPrint('Payload filesMeta: ${jsonEncode(complaintAudioMeta)}');
            res = await _repository.addJobSheetMultipart(
              fields: {
                'data': jsonEncode(currentPayload),
                'filesMeta': jsonEncode(complaintAudioMeta),
              },
              files: uploadFiles,
            );
          } else {
            res = await _repository.addJobSheetJson(currentPayload);
          }

          debugPrint('\n======================================================================');
          debugPrint('<<< [JOB SHEET ${isSubmit ? "SUBMIT" : "SAVE"} API RESPONSE (POST)] <<<');
          debugPrint('Action: ${isSubmit ? "SUBMIT" : "SAVE"}');
          debugPrint('API URL: $uri');
          _debugLogFullJson('COMPLETE SERVER RESPONSE', res);
          debugPrint('======================================================================\n');

          if (res is Map && res['status'] == 'success') {
            final newId = res['data']?['jobSheet']?['id']?.toString() ??
                res['data']?['id']?.toString() ?? '';
            if (newId.isNotEmpty) {
              jobSheetId.value = newId;
            }
            final newNumber = res['data']?['jobSheet']?['jobSheetNumber']?.toString() ??
                res['data']?['jobSheetNumber']?.toString() ?? '';
            if (newNumber.isNotEmpty) {
              jobSheetNumber.value = newNumber;
            }
            if (isSubmit) {
              jobSheetStatus.value = 'SUBMITTED';
            }

            // Upload pending complaint attachments sequentially
            await uploadPendingComplaintAttachments();
            await uploadPendingPmAttachments();

            // Upload pending documents sequentially
            await uploadDocumentsToServer();

            lastSavedPayload = buildPayload();
            if (Get.isRegistered<JobSheetController>()) {
              Get.find<JobSheetController>().fetch(reset: true);
            }
            return true;
          }
          showCommonDialog(title: 'Sync Failed', message: res?['message'] ?? 'Error creating job sheet.', isError: true);
          return false;
        }
      } catch (e, stack) {
        debugPrint('\n======================================================================');
        debugPrint('>>> [JOB SHEET ${isSubmit ? "SUBMIT" : "SAVE"} ERROR] >>>: $e');
        debugPrint('Stack: $stack');
        debugPrint('======================================================================\n');
        showCommonDialog(title: 'Sync Error', message: e.toString(), isError: true);
        return false;
      } finally {
        isSubmitting.value = false;
      }
    }

    bool _isEqual(dynamic a, dynamic b) {
      if (identical(a, b)) return true;
      if (a is List && b is List) {
        if (a.length != b.length) return false;
        for (int i = 0; i < a.length; i++) {
          if (!_isEqual(a[i], b[i])) return false;
        }
        return true;
      }
      if (a is Map && b is Map) {
        if (a.length != b.length) return false;
        for (final key in a.keys) {
          if (!b.containsKey(key)) return false;
          if (!_isEqual(a[key], b[key])) return false;
        }
        return true;
      }
      return a == b;
    }
    // --- Work Item History Mapping ---

    Future<Map<String, dynamic>?> fetchWorkItemHistory(String workItemId) async {
      try {
        final payload = {
          "page": 1,
          "limit": 1,
          "sortBy": "currentDate",
          "sortOrder": "desc",
          "select": {
            "id": true,
            "jobSheetId": true,
            "kmReading": true,
            "currentDate": true,
            "jobSheet": {
              "select": {
                "jobSheetNumber": true
              }
            },
            "workItem": {
              "select": {
                "id": true,
                "nameCode": true
              }
            }
          },
          "filters": {
            "vehicleNumber": selectedVehicleNumber.value,
            "workItemId": workItemId
          }
        };

        debugPrint('=== [DEBUG] SEARCH WORK ITEM HISTORY PAYLOAD ===');
        debugPrint(jsonEncode(payload));

        final res = await _repository.searchWorkItems(payload);
        debugPrint('=== [DEBUG] SEARCH WORK ITEM HISTORY RESPONSE ===');
        debugPrint(jsonEncode(res));

        if (res is Map && res['status'] == 'success') {
          final data = res['data']?['data'];
          if (data is List && data.isNotEmpty) {
            return Map<String, dynamic>.from(data.first);
          }
        }
      } catch (e) {
        debugPrint('Error fetching work item history: $e');
      }
      return null;
    }

    String formatKm(dynamic val) {
      if (val == null) return '—';
      final parsed = int.tryParse(val.toString());
      if (parsed == null) return val.toString();
      return NumberFormat.decimalPattern().format(parsed);
    }

    Future<void> submitFinalForm() async {
      isSubmitting.value = true;
      try {
        final success = await saveIntermediateStepData(isSubmit: true);
        if (success) {
          if (Get.isRegistered<JobSheetController>()) {
            Get.find<JobSheetController>().fetch(reset: true);
          }
          Get.back(result: true);
          Get.snackbar(
            'Success',
            'Job Sheet submitted successfully.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.green.shade100,
            colorText: Colors.black,
          );
        }
      } catch (e) {
        showCommonDialog(title: 'Submit Error', message: e.toString(), isError: true);
      } finally {
        isSubmitting.value = false;
      }
    }

    // --- edit record details population ---

    Future<void> _fetchAndPopulateRecord(String id) async {
      try {
        final payload = {
          "include": {
            "location": {
              "include": {
                "company": true
              }
            },
            "store": true,
            "supervisor": true,
            "tyreSupervisor": true,
            "ormDetails": true,
            "attachments": true,
            "status": {
              "select": {"codeValue": true}
            },
            "type": {
              "select": {"codeValue": true}
            },
            "driverComplaints": {
              "include": {
                "attachments": {
                  "select": {
                    "id": true,
                    "moduleName": true,
                    "documentType": true,
                    "documentNumber": true,
                    "attachmentUrl": true,
                    "signedUrl": true
                  }
                },
                "workGroup": {
                  "select": {
                    "id": true,
                    "itemWorkSubGroup": {
                      "select": {"id": true, "codeValue": true}
                    }
                  }
                },
                "workItem": {
                  "select": {"nameCode": true, "id": true}
                }
              },
              "orderBy": {"lineNo": "asc"}
            },
            "preventiveMaintenances": {
              "include": {
                "attachments": {
                  "select": {
                    "id": true,
                    "moduleName": true,
                    "documentType": true,
                    "documentNumber": true,
                    "attachmentUrl": true,
                    "signedUrl": true
                  }
                },
                "workGroup": {
                  "select": {
                    "id": true,
                    "itemWorkSubGroup": {
                      "select": {"id": true, "codeValue": true}
                    }
                  }
                },
                "workItem": {
                  "select": {"nameCode": true, "id": true}
                },
                "scheduleDetail": true
              },
              "orderBy": {"lineNo": "asc"}
            },
            "materialRequirements": {
              "include": {
                "itemGroup": true,
                "itemSubGroup": true,
                "item": true,
                "stockStatus": true,
                "inventoryStatus": true
              },
              "orderBy": {"lineNo": "asc"}
            },
            "mechanics": {
              "include": {
                "mechanic": true,
                "workSubGroup": true,
                "workItem": true,
                "status": {
                  "select": {"codeValue": true, "name": true}
                }
              }
            },
            "tools": {
              "select": {
                "id": true,
                "item": {
                  "select": {"id": true, "nameCode": true}
                },
                "itemGroup": {
                  "select": {"id": true, "nameCode": true}
                },
                "itemSubGroup": {
                  "select": {"id": true, "nameCode": true}
                },
                "serialNo": true,
                "isVerified": true,
                "verificationStatus": true,
                "verifiedAt": true,
                "vehicleTool": true
              }
            }
          }
        };
        final response = await _repository.fetchJobSheetDetailsCustom(id, payload);
        debugPrint('=== [DEBUG] DETAILS JOB SHEET RESPONSE ===');
        _printLongString(jsonEncode(response));
        if (response is Map && response['status'] == 'success') {
          final detail = response['data']?['data'] ?? response['data'];
          if (detail != null) {
            final record = JobSheetRecord.fromJson(Map<String, dynamic>.from(detail));
            jobSheetNumber.value = record.jobSheetNumber.isNotEmpty
                ? record.jobSheetNumber
                : (detail['jobSheetNumber']?.toString() ?? '');

            final st = record.status?['codeValue']?.toString() ??
                detail['status']?['codeValue']?.toString() ??
                (detail['status'] is String ? detail['status'].toString() : null) ??
                record.status?['name']?.toString();
            if (st != null && st.isNotEmpty) {
              jobSheetStatus.value = st;
            }

            selectedLocationId.value = record.locationId ?? '';
            final locObj = detail['location'] as Map?;
            if (locObj != null) {
              final bName = locObj['branchName']?.toString() ?? '';
              final bCode = locObj['branchCode']?.toString() ?? '';
              if (bName.isNotEmpty && bCode.isNotEmpty) {
                selectedLocationName.value = '$bName ($bCode)';
              } else if (bName.isNotEmpty) {
                selectedLocationName.value = bName;
              } else if (locObj['nameCode'] != null) {
                selectedLocationName.value = locObj['nameCode'].toString();
              } else {
                selectedLocationName.value = (record.locationName != null && record.locationName!.isNotEmpty)
                    ? record.locationName!
                    : (detail['locationName']?.toString() ?? '');
              }
            } else if (record.locationName != null && record.locationName!.isNotEmpty) {
              selectedLocationName.value = record.locationName!;
            } else {
              selectedLocationName.value = (detail['locationName']?.toString() ?? '');
            }

            // Match locationId to locationName if there's a mismatch
            if (selectedLocationName.value.isNotEmpty) {
              final matchLoc = locations.firstWhereOrNull((l) =>
              l['locationName']?.toString().toLowerCase().contains(selectedLocationName.value.toLowerCase()) == true ||
                  selectedLocationName.value.toLowerCase().contains(l['locationName']?.toString().toLowerCase() ?? ''));
              if (matchLoc != null) {
                selectedLocationId.value = matchLoc['id']?.toString() ?? selectedLocationId.value;
              }
            }

            if (selectedLocationId.value.isNotEmpty) {
              await fetchStoresForLocation(selectedLocationId.value);
            }
            selectedMainStoreId.value = record.storeId ?? '';
            selectedStoreId.value = record.storeId ?? '';
            if (selectedMainStoreId.value.isNotEmpty) {
              _fetchSingleStore(selectedMainStoreId.value);
            }
            selectedDriverId.value = record.driverId ?? '';
            selectedJobSheetTypeId.value = record.typeId ?? '';
            if (selectedJobSheetTypeId.value.isNotEmpty) {
              _fetchSingleJobSheetType(selectedJobSheetTypeId.value);
            }
            selectedWorkshopType.value = record.workshopType ?? 'OWN';
            selectedWorkshopVendorId.value = record.workshopVendorId ?? '';
            selectedWorkshopVendorName.value = record.vendorName ?? '';
            if (selectedWorkshopVendorId.value.isNotEmpty && selectedWorkshopVendorName.value.isEmpty) {
              _fetchSingleVendor(selectedWorkshopVendorId.value);
            }
            selectedSupervisorId.value = record.supervisorId ?? '';
            selectedSupervisorName.value = record.supervisorName ?? detail['supervisor']?['nameCode']?.toString() ?? detail['supervisorName']?.toString() ?? '';
            if (selectedSupervisorId.value.isNotEmpty && selectedSupervisorName.value.isEmpty) {
              _fetchSingleSupervisor(selectedSupervisorId.value);
            }

            selectedTyreSupervisorId.value = record.tyreSupervisorId ?? '';
            selectedTyreSupervisorName.value = detail['tyreSupervisor']?['nameCode']?.toString() ?? detail['tyreSupervisorName']?.toString() ?? '';
            if (selectedTyreSupervisorId.value.isNotEmpty && selectedTyreSupervisorName.value.isEmpty) {
              _fetchSingleTyreSupervisor(selectedTyreSupervisorId.value);
            }

            if (record.vehicleInDate != null) {
              vehicleInDate.value = DateTime.tryParse(record.vehicleInDate!);
            }
            if (record.expectedCompletionDate != null) {
              expectedCompletionDate.value = DateTime.tryParse(record.expectedCompletionDate!);
            }

            final kmReadingVal = record.kmReading ?? 0;
            final addKmVal = record.addKmRun ?? 0;
            final baseCurrentKm = (kmReadingVal > addKmVal && addKmVal > 0)
                ? (kmReadingVal - addKmVal)
                : kmReadingVal;
            prevKmReadingCtrl.text = (record.prevKmReading != null && record.prevKmReading != 0)
                ? record.prevKmReading.toString()
                : '';
            currentKmCtrl.text = baseCurrentKm > 0 ? baseCurrentKm.toString() : (kmReadingVal > 0 ? kmReadingVal.toString() : '');
            addKmRunCtrl.text = addKmVal > 0 ? addKmVal.toString() : '';
            kmRunCtrl.text = (record.kmRun != null && record.kmRun != 0)
                ? record.kmRun.toString()
                : '';
            remarksCtrl.text = record.remarks ?? '';
            lastJobSheetNoCtrl.text = detail['lastJobSheetNo']?.toString() ?? '—';

            selectedVehicleId.value = record.vehicleId ?? '';
            if (selectedVehicleId.value.isNotEmpty) {
              await onVehicleSelected(selectedVehicleId.value, isInitialPopulation: true);
            }

            // Merge linked verified ORMs from the current job sheet into the orms history list
            final savedOrms = detail['ormDetails'] as List? ?? [];
            for (final saved in savedOrms) {
              if (saved is Map) {
                final ormId = saved['ormId']?.toString() ?? saved['id']?.toString() ?? '';
                if (ormId.isNotEmpty) {
                  final existingIdx = orms.indexWhere((e) => e['id']?.toString() == ormId || e['ormId']?.toString() == ormId);
                  if (existingIdx == -1) {
                    orms.add({
                      'id': ormId,
                      'ormNumber': saved['ormNumber'] ?? '',
                      'ormType': saved['ormType'] ?? '',
                      'ormNature': saved['ormNature'] ?? '',
                      'ormPlace': saved['ormPlace'] ?? '',
                      'status': {'codeValue': saved['ormStatus'] ?? 'Verified'},
                      'ormStatus': saved['ormStatus'] ?? 'Verified',
                      'ormDate': saved['ormDate'] ?? '',
                      'approvedAmount': saved['approvedAmount'],
                      'approxAmount': saved['approxAmount'],
                      'driverComments': saved['driverComments'] ?? '',
                      'verifiedDate': saved['verificationDate'] ?? saved['verifiedDate'] ?? '',
                      'verifiedBy': saved['verifiedBy'] ?? '',
                    });
                  } else {
                    final savedStatus = saved['ormStatus']?.toString() ?? 'Verified';
                    orms[existingIdx]['status'] = {'codeValue': savedStatus};
                    orms[existingIdx]['ormStatus'] = savedStatus;
                  }
                }
              }
            }

            // CLEAR template items so Edit Mode ONLY uses the server's saved PM items for this job sheet!
            pmChecklist.clear();
            deletedPmChecklist.clear();

            // Populate complaints and restore their checkbox selection state
            final complaintsList = detail['driverComplaints'] as List? ?? [];
            final pmList = detail['preventiveMaintenances'] as List? ?? [];

            // --- ADD THESE DEBUG PRINTS ---
            debugPrint('=== [DEBUG UPDATE] pmList size from Server: ${pmList.length} ===');
            debugPrint('=== [DEBUG UPDATE] pmChecklist size before overlay: ${pmChecklist.length} ===');
            // ------------------------------

            for (final pmMap in pmList) {
              if (pmMap is Map) {
                final wi = pmMap['workItem'] is Map ? (pmMap['workItem'] as Map) : {};
                final rawWItemId = pmMap['workItemId'] ?? wi['id'];
                final wItemId = (rawWItemId != null && rawWItemId.toString().isNotEmpty) ? rawWItemId.toString() : '';
                final isSelectedVal = pmMap['selected'] == true || pmMap['selected']?.toString() == 'true';
                final isRemovedVal = pmMap['isRemoved'] == true || pmMap['isRemoved']?.toString() == 'true';
                final rawSchedDetailId = (pmMap['scheduleDetailId'] != null && pmMap['scheduleDetailId'].toString() != 'null')
                    ? pmMap['scheduleDetailId'].toString()
                    : (pmMap['scheduleDetail'] is Map && pmMap['scheduleDetail']['id'] != null
                        ? pmMap['scheduleDetail']['id'].toString()
                        : '');
                final isPreventiveVal = pmMap['isPreventive'] == true || pmMap['isPreventive']?.toString() == 'true';
                final pmWorkStatus = pmMap['workStatus']?.toString() ?? 'Pending';

                final attachmentsList = pmMap['attachments'] as List? ?? [];
                final List<Map<String, dynamic>> parsedPmAttachments = [];
                for (final att in attachmentsList) {
                  if (att is Map) {
                    final url = att['signedUrl']?.toString() ?? att['attachmentUrl']?.toString() ?? '';
                    if (url.isNotEmpty) {
                      parsedPmAttachments.add({
                        'id': att['id']?.toString(),
                        'name': att['name']?.toString() ?? url.split('/').last,
                        'path': url,
                        'isUploaded': true,
                      });
                    }
                  }
                }

                // Also check top-level detail['attachments'] for PreventiveMaintenance
                final pmId = pmMap['id']?.toString();
                final pmUniqueId = pmMap['uniqueId']?.toString();
                final allJobAttachments = detail['attachments'] as List? ?? [];
                for (final att in allJobAttachments) {
                  if (att is Map && att['documentType']?.toString() == 'PreventiveMaintenance') {
                    final attId = att['id']?.toString();
                    final url = att['signedUrl']?.toString() ?? att['attachmentUrl']?.toString() ?? '';
                    final rawUrl = att['attachmentUrl']?.toString() ?? '';
                    if (url.isEmpty) continue;

                    final alreadyAdded = parsedPmAttachments.any((p) =>
                        (attId != null && p['id'] == attId) || p['path'] == url || (rawUrl.isNotEmpty && p['path'] == rawUrl));
                    if (alreadyAdded) continue;

                    final attPmId = att['preventiveMaintenanceId']?.toString() ?? att['pmId']?.toString();
                    final attUniqueId = att['uniqueId']?.toString();
                    final attName = att['name']?.toString() ?? rawUrl.split('/').last;

                    bool isMatch = false;
                    if (pmId != null && pmId.isNotEmpty && attPmId == pmId) {
                      isMatch = true;
                    } else if (pmUniqueId != null && pmUniqueId.isNotEmpty && attUniqueId == pmUniqueId) {
                      isMatch = true;
                    } else if (pmId != null && pmId.isNotEmpty && attUniqueId == pmId) {
                      isMatch = true;
                    } else {
                      if (pmUniqueId != null && pmUniqueId.isNotEmpty &&
                          (rawUrl.contains('/${pmUniqueId}_') || attName.startsWith('${pmUniqueId}_'))) {
                        isMatch = true;
                      } else if (pmId != null && pmId.isNotEmpty &&
                          (rawUrl.contains('/${pmId}_') || attName.startsWith('${pmId}_'))) {
                        isMatch = true;
                      }
                    }

                    if (isMatch) {
                      String displayName = attName;
                      if (displayName.contains('_')) {
                        final parts = displayName.split('_');
                        if (parts.length > 1 && parts.first.length >= 10) {
                          displayName = parts.sublist(1).join('_');
                        }
                      }
                      parsedPmAttachments.add({
                        'id': attId,
                        'name': displayName,
                        'path': url,
                        'isUploaded': true,
                      });
                    }
                  }
                }

                final isDriverComplaintVal = pmMap['isDriverComplaint'] == true ||
                    pmMap['isDriverComplaint']?.toString() == 'true';

                final currentItemName = pmMap['workItemName']?.toString() ?? wi['nameCode']?.toString() ?? wi['itemName']?.toString() ?? '';
                final cleanCurrentName = currentItemName.trim().toLowerCase();
                final baseCurrentName = cleanCurrentName.contains('(') ? cleanCurrentName.split('(').first.trim() : cleanCurrentName;

                final matchedChecklistItem = pmChecklist.firstWhereOrNull((item) {
                  if (wItemId.isNotEmpty && item.workItemId.isNotEmpty && item.workItemId.toLowerCase() == wItemId.toLowerCase()) {
                    return true;
                  }
                  if (cleanCurrentName.isNotEmpty && item.workItemName.isNotEmpty) {
                    final pName = item.workItemName.trim().toLowerCase();
                    final basePName = pName.contains('(') ? pName.split('(').first.trim() : pName;
                    if (cleanCurrentName == pName || (baseCurrentName.isNotEmpty && baseCurrentName == basePName)) {
                      return true;
                    }
                  }
                  return false;
                });
                if (matchedChecklistItem != null) {
                  matchedChecklistItem.id = pmMap['id']?.toString();
                  if (rawSchedDetailId.isNotEmpty) {
                    matchedChecklistItem.scheduleDetailId = rawSchedDetailId;
                  }
                  matchedChecklistItem.isPreventive = isPreventiveVal;
                  matchedChecklistItem.isSelected.value = isSelectedVal;
                  matchedChecklistItem.isRemoved.value = isRemovedVal;
                  matchedChecklistItem.isDriverComplaint.value = isDriverComplaintVal;
                  matchedChecklistItem.remarks.value = pmMap['remarks']?.toString() ?? '';
                  matchedChecklistItem.reason.value = pmMap['reason']?.toString() ?? '';
                  matchedChecklistItem.attachments.assignAll(parsedPmAttachments);
                  matchedChecklistItem.workStatus.value = pmWorkStatus;

                  // If isRemoved is true, move it to deletedPmChecklist (Missed Preventives)
                  if (isRemovedVal) {
                    pmChecklist.remove(matchedChecklistItem);
                    deletedPmChecklist.add(matchedChecklistItem);
                  }
                } else {
                  final wg = pmMap['workGroup'] ?? {};
                  final wi = pmMap['workItem'] ?? {};
                  final itemWorkSubGroup = wg['itemWorkSubGroup'] ?? {};
                  final sched = pmMap['scheduleDetail'] ?? {};

                  final pmItem = PMChecklistItem(
                    id: pmMap['id']?.toString(),
                    scheduleDetailId: rawSchedDetailId,
                    selected: isSelectedVal,
                    isRemoved: isRemovedVal,
                    isPreventive: isPreventiveVal,
                    isDriverComplaint: isDriverComplaintVal,
                    workGroupDesc: itemWorkSubGroup['codeValue']?.toString() ?? wg['codeValue']?.toString() ?? '',
                    workItemName: pmMap['workItemName']?.toString() ?? wi['nameCode']?.toString() ?? wi['itemName']?.toString() ?? '',
                    everyRunKm: sched['everyRunKm']?.toString() ?? '—',
                    periodDays: sched['periodDays']?.toString() ?? '—',
                    dueKm: pmMap['dueKm']?.toString(),
                    dueDate: pmMap['dueDate']?.toString(),
                    overdueKm: pmMap['overdueKm']?.toString(),
                    overdueDays: pmMap['overdueDays']?.toString(),
                    remarksVal: pmMap['remarks']?.toString() ?? '',
                    reasonVal: pmMap['reason']?.toString() ?? '',
                    isMandatory: sched['mandatory'] == true || sched['mandatory']?.toString() == 'true',
                    workGroupId: pmMap['workGroupId']?.toString() ??
                        wg['id']?.toString() ??
                        itemWorkSubGroup['id']?.toString() ??
                        sched['workGroupId']?.toString() ??
                        '',
                    workItemId: wItemId,
                    additional: pmMap['additional'] == true || pmMap['additional']?.toString() == 'true',
                    uniqueId: pmMap['uniqueId']?.toString(),
                    lastJobDate: pmMap['lastJobDate']?.toString(),
                    lastJobKmRun: pmMap['lastJobKmRun'] != null ? int.tryParse(pmMap['lastJobKmRun'].toString()) : null,
                    initialAttachments: parsedPmAttachments,
                    workStatusVal: pmWorkStatus,
                  );

                  // Route based on isRemoved flag
                  if (isRemovedVal) {
                    deletedPmChecklist.add(pmItem);
                  } else {
                    pmChecklist.add(pmItem);
                  }
                }
              }
            }

            complaints.assignAll(complaintsList.map((c) {
              final wg = c['workGroup'] ?? {};
              final wi = c['workItem'] ?? {};
              final itemWorkSubGroup = wg['itemWorkSubGroup'] ?? {};
              final wGroupId = c['workGroupId']?.toString() ??
                  wg['id']?.toString() ??
                  itemWorkSubGroup['id']?.toString() ??
                  '';
              final wItemId = c['workItemId']?.toString() ?? '';

              // Match checkbox selection state from loaded PM checklist
              final matchedPm = pmList.firstWhereOrNull((pm) =>
              pm['workGroupId']?.toString() == wGroupId &&
                  pm['workItemId']?.toString() == wItemId);
              final isSelectedVal = matchedPm != null
                  ? (matchedPm['selected'] == true || matchedPm['selected']?.toString() == 'true')
                  : true;

              String compWorkStatus = 'Pending';
              if (c['workStatus'] != null && c['workStatus'].toString().trim().isNotEmpty) {
                compWorkStatus = c['workStatus'].toString().trim();
              } else if (matchedPm != null && matchedPm['workStatus'] != null && matchedPm['workStatus'].toString().trim().isNotEmpty) {
                compWorkStatus = matchedPm['workStatus'].toString().trim();
              }

              String displayDate = '';
              if (c['complaintDate'] != null) {
                final parsed = DateTime.tryParse(c['complaintDate'].toString());
                if (parsed != null) {
                  displayDate = DateFormat('dd-MMM-yyyy HH:mm').format(parsed);
                }
              }

              // Extract all attachments from attachments list
              final attachmentsList = c['attachments'] as List? ?? [];
              final List<Map<String, dynamic>> parsedAttachments = [];
              for (final att in attachmentsList) {
                if (att is Map) {
                  final url = att['signedUrl']?.toString() ?? att['attachmentUrl']?.toString() ?? '';
                  if (url.isNotEmpty) {
                    final id = att['id']?.toString();
                    final name = att['name']?.toString() ?? url.split('/').last;
                    parsedAttachments.add({
                      'id': id,
                      'name': name,
                      'path': url,
                      'isUploaded': true,
                    });
                  }
                }
              }

              // Also match attachments from top-level detail['attachments'] for DriverComplaint
              final cId = c['id']?.toString();
              final cUniqueId = c['uniqueId']?.toString();
              final allAttachments = detail['attachments'] as List? ?? [];
              for (final att in allAttachments) {
                if (att is Map && att['documentType']?.toString() == 'DriverComplaint') {
                  final attId = att['id']?.toString();
                  final url = att['signedUrl']?.toString() ?? att['attachmentUrl']?.toString() ?? '';
                  final rawUrl = att['attachmentUrl']?.toString() ?? '';
                  if (url.isEmpty) continue;

                  final alreadyAdded = parsedAttachments.any((p) =>
                      (attId != null && p['id'] == attId) || p['path'] == url || (rawUrl.isNotEmpty && p['path'] == rawUrl));
                  if (alreadyAdded) continue;

                  final attComplaintId = att['driverComplaintId']?.toString() ?? att['complaintId']?.toString();
                  final attUniqueId = att['uniqueId']?.toString();
                  final attName = att['name']?.toString() ?? rawUrl.split('/').last;

                  bool isMatch = false;
                  if (cId != null && cId.isNotEmpty && attComplaintId == cId) {
                    isMatch = true;
                  } else if (cUniqueId != null && cUniqueId.isNotEmpty && attUniqueId == cUniqueId) {
                    isMatch = true;
                  } else if (cId != null && cId.isNotEmpty && attUniqueId == cId) {
                    isMatch = true;
                  } else {
                    if (cUniqueId != null && cUniqueId.isNotEmpty &&
                        (rawUrl.contains('/${cUniqueId}_') || attName.startsWith('${cUniqueId}_'))) {
                      isMatch = true;
                    } else if (cId != null && cId.isNotEmpty &&
                        (rawUrl.contains('/${cId}_') || attName.startsWith('${cId}_'))) {
                      isMatch = true;
                    }
                  }

                  if (isMatch) {
                    String displayName = attName;
                    if (displayName.contains('_')) {
                      final parts = displayName.split('_');
                      if (parts.length > 1 && parts.first.length >= 10) {
                        displayName = parts.sublist(1).join('_');
                      }
                    }
                    parsedAttachments.add({
                      'id': attId,
                      'name': displayName,
                      'path': url,
                      'isUploaded': true,
                    });
                  }
                }
              }

              final compItem = ComplaintItem(
                id: c['id']?.toString(),
                uid: c['uniqueId']?.toString(),
                date: displayDate.isNotEmpty ? displayDate : null,
                workGroupId: wGroupId,
                workGroupLabel: itemWorkSubGroup['codeValue']?.toString() ?? wg['codeValue']?.toString() ?? '',
                workItemId: wItemId,
                workItemLabel: c['workItemName']?.toString() ?? wi['nameCode']?.toString() ?? wi['itemName']?.toString() ?? '',
                move: (c['moveToWorkList'] == true || c['moveToWorkList']?.toString() == 'true') ||
                    (matchedPm != null && (matchedPm['isDriverComplaint'] == true || matchedPm['isDriverComplaint']?.toString() == 'true' || matchedPm['isPreventive'] == false || matchedPm['isPreventive']?.toString() == 'false')),
                complaint: c['complaint']?.toString() ?? '',
                remarks: c['actionRemarks']?.toString() ?? '',
                selected: isSelectedVal,
                initialAttachments: parsedAttachments,
                workStatusVal: compWorkStatus,
              );

              if (wGroupId.isNotEmpty) {
                fetchWorkItemsForComplaint(compItem, wGroupId);
              }

              return compItem;
            }).toList());

            // Ensure any driver complaints present in pmList (from preventiveMaintenances) are present in complaints
            for (final pmMap in pmList) {
              if (pmMap is! Map) continue;
              final isDc = pmMap['isDriverComplaint'] == true || pmMap['isDriverComplaint']?.toString() == 'true';
              final isPrev = pmMap['isPreventive'] == true || pmMap['isPreventive']?.toString() == 'true';
              if (isDc || !isPrev) {
                final wi = pmMap['workItem'] is Map ? (pmMap['workItem'] as Map) : {};
                final rawWItemId = pmMap['workItemId'] ?? wi['id'];
                final wItemId = (rawWItemId != null && rawWItemId.toString().isNotEmpty) ? rawWItemId.toString() : '';
                final uId = pmMap['uniqueId']?.toString();
                final existingC = complaints.firstWhereOrNull((c) =>
                    (wItemId.isNotEmpty && c.selectedWorkItemId.value.trim().toLowerCase() == wItemId.trim().toLowerCase()) ||
                    (uId != null && uId.isNotEmpty && c.uniqueId == uId));
                if (existingC != null) {
                  existingC.moveToWorkList.value = true;
                } else {
                  final wg = pmMap['workGroup'] is Map ? (pmMap['workGroup'] as Map) : {};
                  final subGroup = wg['itemWorkSubGroup'] is Map ? (wg['itemWorkSubGroup'] as Map) : {};
                  final wGroupId = pmMap['workGroupId']?.toString() ??
                      wg['id']?.toString() ??
                      subGroup['id']?.toString() ??
                      '';
                  final wGroupName = subGroup['codeValue']?.toString() ??
                      wg['codeValue']?.toString() ??
                      pmMap['workGroupDesc']?.toString() ??
                      '';
                  final wItemName = pmMap['workItemName']?.toString() ??
                      wi['nameCode']?.toString() ??
                      wi['itemName']?.toString() ??
                      '';
                  complaints.add(ComplaintItem(
                    id: pmMap['id']?.toString(),
                    uid: uId,
                    workGroupId: wGroupId,
                    workGroupLabel: wGroupName,
                    workItemId: wItemId,
                    workItemLabel: wItemName,
                    move: true,
                    complaint: pmMap['remarks']?.toString() ?? 'From Driver Complaint',
                    remarks: pmMap['remarks']?.toString() ?? '',
                    selected: pmMap['selected'] == true || pmMap['selected']?.toString() == 'true',
                  ));
                }
              }
            }

            // Populate Material Requirements
            final matList = detail['materialRequirements'] as List? ?? [];
            addedMaterials.assignAll(matList.map((m) {
              final store = m['store'] ?? {};
              final group = m['itemGroup'] ?? {};
              final sub = m['itemSubGroup'] ?? {};
              final item = m['item'] ?? {};
              final makeObj = item['make'] ?? {};
              final modelObj = item['model'] ?? {};
              return MaterialRequirementItem(
                id: m['id']?.toString(),
                lineNo: int.tryParse(m['lineNo']?.toString() ?? ''),
                storeId: (m['storeId'] != null && m['storeId'].toString().isNotEmpty && m['storeId'].toString() != 'null')
                    ? m['storeId'].toString()
                    : (record.storeId ?? selectedMainStoreId.value),
                storeName: store['storeName']?.toString() ?? '-',
                itemGroupId: m['itemGroupId']?.toString() ?? '',
                itemGroupName: group['nameCode']?.toString() ?? group['itemGroupName']?.toString() ?? '-',
                itemSubGroupId: m['itemSubGroupId']?.toString() ?? '',
                itemSubGroupName: sub['nameCode']?.toString() ?? sub['itemSubGroupName']?.toString() ?? '-',
                itemId: m['itemId']?.toString() ?? '',
                itemNameCode: item['nameCode']?.toString() ?? '-',
                availableQty: (double.tryParse(m['availableQty']?.toString() ?? '0') ?? 0).toInt(),
                requiredQty: (double.tryParse(m['requiredQty']?.toString() ?? '1') ?? 1).toInt(),
                approvedQty: (double.tryParse(m['approvedQty']?.toString() ?? '0') ?? 0).toInt(),
                issuedQty: (double.tryParse(m['issuedQty']?.toString() ?? '0') ?? 0).toInt(),
                pendingQty: (double.tryParse(m['balanceQty']?.toString() ?? m['pendingQty']?.toString() ?? '0') ?? 0).toInt(),
                uom: item['uom']?.toString() ?? 'QTY',
                remarks: m['remarks']?.toString() ?? '',
                make: m['make']?.toString() ?? makeObj['nameCode']?.toString() ?? makeObj['name']?.toString(),
                model: m['model']?.toString() ?? modelObj['modelName']?.toString(),
                stockStatusId: m['stockStatusId']?.toString(),
                stockStatusName: m['stockStatus']?['nameCode']?.toString(),
                inventoryStatusId: m['inventoryStatusId']?.toString(),
                inventoryStatusName: m['inventoryStatus']?['nameCode']?.toString(),
                returnedQty: num.tryParse(m['returnedQty']?.toString() ?? '') ?? 0,
                consumedQty: num.tryParse(m['consumedQty']?.toString() ?? '') ?? 0,
                toBeReturned: num.tryParse(m['toBeReturned']?.toString() ?? '') ?? 0,
                totalAmount: num.tryParse(m['totalAmount']?.toString() ?? m['amount']?.toString() ?? '') ?? 0,
              );
            }).toList());

            // Populate Mechanics from both PM-level mechanics and top-level mechanics
            final List<Map<String, dynamic>> combinedMechs = [];
            final Set<String> seenMechKeys = {};

            Map<String, dynamic> parseMechEntry(
              dynamic m, {
              String? fallbackWorkGroupId,
              String? fallbackWorkGroupLabel,
              String? fallbackWorkItemId,
              String? fallbackPmId,
            }) {
              if (m is! Map) return {};
              final mechanic = m['mechanic'] is Map ? m['mechanic'] : {};
              final mechType = m['mechanicType']?.toString() ??
                  (mechanic['mechanicType'] is Map
                      ? mechanic['mechanicType']['codeValue']?.toString()
                      : mechanic['mechanicType']?.toString()) ??
                  'Own';
              final wGId = m['workSubGroupId']?.toString() ??
                  m['workGroupId']?.toString() ??
                  m['workGroup']?['id']?.toString() ??
                  fallbackWorkGroupId ??
                  '';
              final wGLabel = m['workSubGroupName']?.toString() ??
                  m['workGroupLabel']?.toString() ??
                  m['workGroup']?['itemWorkSubGroup']?['codeValue']?.toString() ??
                  fallbackWorkGroupLabel ??
                  '';
              final wItemId = m['workItemId']?.toString() ?? fallbackWorkItemId ?? '';
              final skill = (m['skillLevel'] != null && m['skillLevel'].toString().isNotEmpty)
                  ? m['skillLevel'].toString()
                  : (mechanic.isNotEmpty
                      ? extractMechanicSkill(
                          mechanic,
                          targetWorkSubGroupId: wGId,
                          targetWorkGroupLabel: wGLabel,
                        )
                      : null);

              final fromD = m['fromDate']?.toString() ?? m['startDate']?.toString();
              final toD = m['toDate']?.toString() ?? m['endDate']?.toString();

              return {
                'id': m['id']?.toString(),
                'mechanicId': m['mechanicId']?.toString() ?? mechanic['id']?.toString() ?? '',
                'name': m['name']?.toString() ?? mechanic['name']?.toString() ?? '',
                'email': m['email']?.toString() ?? mechanic['email']?.toString() ?? '',
                'phone': m['phone']?.toString() ?? mechanic['phone']?.toString() ?? '',
                'mechanicType': mechType,
                'skillLevel': skill,
                'fromDate': fromD,
                'toDate': toD,
                'startDate': fromD,
                'endDate': toD,
                'workGroupId': wGId,
                'workGroupLabel': wGLabel,
                'workSubGroupId': wGId,
                'workSubGroupName': wGLabel,
                'workItemId': wItemId,
                'preventiveMaintenanceId': m['preventiveMaintenanceId']?.toString() ?? m['pmId']?.toString() ?? fallbackPmId,
                'status': m['status'],
                'statusCode': m['status'] is Map ? m['status']['codeValue']?.toString() : m['status']?.toString(),
              };
            }

            // 1. From preventiveMaintenances
            for (final pmMap in pmList) {
              if (pmMap is Map && pmMap['mechanics'] is List) {
                final pmId = pmMap['id']?.toString();
                final pmWg = pmMap['workGroup'] ?? {};
                final pmItemWorkSubGroup = pmWg['itemWorkSubGroup'] ?? {};
                final pmWgId = pmMap['workGroupId']?.toString() ?? pmWg['id']?.toString() ?? pmItemWorkSubGroup['id']?.toString() ?? '';
                final pmWgLabel = pmItemWorkSubGroup['codeValue']?.toString() ?? pmWg['codeValue']?.toString() ?? '';
                final pmWItemId = pmMap['workItemId']?.toString() ?? '';

                for (final m in (pmMap['mechanics'] as List)) {
                  final parsed = parseMechEntry(
                    m,
                    fallbackWorkGroupId: pmWgId,
                    fallbackWorkGroupLabel: pmWgLabel,
                    fallbackWorkItemId: pmWItemId,
                    fallbackPmId: pmId,
                  );
                  final key = '${parsed['mechanicId']}_${parsed['workItemId']}_${parsed['workGroupId']}';
                  if (parsed['mechanicId'] != null && parsed['mechanicId'].toString().isNotEmpty && !seenMechKeys.contains(key)) {
                    seenMechKeys.add(key);
                    combinedMechs.add(parsed);
                  }
                }
              }
            }

            // 2. From top-level mechanics
            final mechList = detail['mechanics'] as List? ?? [];
            for (final m in mechList) {
              final parsed = parseMechEntry(m);
              final key = '${parsed['mechanicId']}_${parsed['workItemId']}_${parsed['workGroupId']}';
              if (parsed['mechanicId'] != null && parsed['mechanicId'].toString().isNotEmpty && !seenMechKeys.contains(key)) {
                seenMechKeys.add(key);
                combinedMechs.add(parsed);
              }
            }

            assignedMechanics.assignAll(combinedMechs);

            // Populate Uploaded Documents from API attachments
            uploadedDocs.clear();

            final attachmentsList = detail['attachments'] as List? ?? [];
            final docsList = <Map<String, dynamic>>[];
            for (final att in attachmentsList) {
              if (att is Map) {
                final docType = att['documentType']?.toString() ?? '';

                final rawUrl = att['attachmentUrl']?.toString() ?? '';
                String displayName = rawUrl.contains('/') ? rawUrl.split('/').last : rawUrl;
                if (displayName.contains('_')) {
                  final parts = displayName.split('_');
                  if (parts.length > 1 && parts.first.length >= 10) {
                    displayName = parts.sublist(1).join('_');
                  }
                }
                if (displayName.isEmpty) displayName = 'Document';

                // Only exclude complaints audio recordings and PM attachments
                if (docType != 'DriverComplaint' && docType != 'PreventiveMaintenance') {
                  docsList.add({
                    'id': att['id']?.toString(),
                    'uniqueId': att['id']?.toString(),
                    'category': docType,
                    'docNumber': att['documentNumber']?.toString() ?? '',
                    'description': att['description']?.toString() ?? '',
                    'fileName': displayName,
                    'filePath': att['signedUrl']?.toString() ?? rawUrl,
                    'fileSize': 0,
                    'isUploaded': true,
                  });
                }
              }
            }
            uploadedDocs.assignAll(docsList);

            // Populate tools verification from details-jobSheet response
            final toolsData = detail['tools'] as List? ?? [];
            final List<VehicleToolItem> loadedTools = toolsData.map((e) {
              return VehicleToolItem.fromJson(Map<String, dynamic>.from(e as Map), currentJobSheetId: id);
            }).toList();
            vehicleTools.assignAll(loadedTools);

            // In draft mode, fetch active tools by vehicle so user sees all tools issued to the vehicle
            if (!isSubmitted && selectedVehicleId.value.trim().isNotEmpty) {
              fetchActiveToolsByVehicle();
            }

            // INITIALIZE STATE
            lastSavedPayload = buildPayload();


          }
        }
      } catch (e, stack) {
        debugPrint('Error inside _fetchAndPopulateRecord: $e');
        debugPrint(stack.toString());
      }
    }

    void _printLongString(String text) {
      final pattern = RegExp('.{1,800}'); // 800 char chunks
      pattern.allMatches(text).forEach((match) => debugPrint(match.group(0)));
    }

    void _debugLogFullJson(String title, dynamic data) {
      debugPrint('--- $title ---');
      try {
        final prettyString = const JsonEncoder.withIndent('  ').convert(data);
        for (final line in prettyString.split('\n')) {
          const chunkSize = 800;
          if (line.length <= chunkSize) {
            debugPrint(line);
          } else {
            for (int i = 0; i < line.length; i += chunkSize) {
              final end = (i + chunkSize < line.length) ? i + chunkSize : line.length;
              debugPrint(line.substring(i, end));
            }
          }
        }
      } catch (e) {
        final str = data.toString();
        const chunkSize = 800;
        for (int i = 0; i < str.length; i += chunkSize) {
          final end = (i + chunkSize < str.length) ? i + chunkSize : str.length;
          debugPrint(str.substring(i, end));
        }
      }
    }
  }