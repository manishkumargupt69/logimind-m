import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http_parser/http_parser.dart';
import 'package:transportation/core/models/user_data.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/camera/camera_service.dart';
import 'package:transportation/core/widgets/media/custom_gallery.dart';
import 'package:transportation/core/utils/local_storage/storage_helper.dart';
import 'package:transportation/core/utils/permissions/permission_handler.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import '../repositories/ticket_repository.dart';

class SupportController extends GetxController {
  final ApiService _apiService = ApiService();

  final formKey = GlobalKey<FormState>();
  final summaryController = TextEditingController();
  final detailsController = TextEditingController();
  final remarksController = TextEditingController();
  final appUrlController = TextEditingController();

  final referenceNumberController = TextEditingController();
  final RxList<File> attachments = <File>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isListLoading = false.obs;
  final RxBool isDetailLoading = false.obs;
  final RxString searchQuery = ''.obs;
  final RxString sortBy = 'createdAt'.obs;
  final RxString sortOrder = 'desc'.obs;
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;
  final RxList<Map<String, dynamic>> tickets = <Map<String, dynamic>>[].obs;
  final RxString appUrl = ''.obs;
  final RxString assignedSearchQuery = ''.obs;
  final RxString assignedSortBy = 'createdAt'.obs;
  final RxString assignedSortOrder = 'desc'.obs;
  final RxMap<String, dynamic> assignedActiveFilters = <String, dynamic>{}.obs;

  // Local fallback search filters
  List<Map<String, dynamic>> get filteredTickets {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return tickets;
    return tickets.where((ticket) {
      final ticketNo = ticket['ticketNumber']?.toString().toLowerCase() ?? '';
      final appName = ticket['application']?['applicationName']?.toString().toLowerCase() ?? '';
      final summary = ticket['typeSummary']?.toString().toLowerCase() ?? '';
      final dept = ticket['department']?['nameCode']?.toString().toLowerCase() ?? '';
      return ticketNo.contains(query) ||
          appName.contains(query) ||
          summary.contains(query) ||
          dept.contains(query);
    }).toList();
  }

  List<Map<String, dynamic>> get filteredAssignedTickets {
    final query = assignedSearchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return assignedTickets;
    return assignedTickets.where((ticket) {
      final ticketNo = ticket['ticketNumber']?.toString().toLowerCase() ?? '';
      final appName = ticket['application']?['applicationName']?.toString().toLowerCase() ?? '';
      final summary = ticket['typeSummary']?.toString().toLowerCase() ?? '';
      final dept = ticket['department']?['nameCode']?.toString().toLowerCase() ?? '';
      return ticketNo.contains(query) ||
          appName.contains(query) ||
          summary.contains(query) ||
          dept.contains(query);
    }).toList();
  }

  final RxList<Map<String, dynamic>> statusCounts =
      <Map<String, dynamic>>[].obs;
  final RxString selectedStatusFilter = ''.obs;
  static const String statusDraftId = "1d38fc1a-05b7-4e7f-b396-4f50cc70177e";
  static const String statusAssignedId = "a6bd13bd-069d-42d5-b020-bea7cac9cba7";
  static const String statusInProgressId = "fa219dcf-e14f-454c-84b4-3f297d16eb4e";

  final RxMap<String, int> statusCountMap = <String, int>{
    'all': 0,
    statusDraftId: 0,
    statusAssignedId: 0,
    statusInProgressId: 0,
  }.obs;
  Map<String, dynamic>? currentTicketDetails;

  // Dropdown Selections
  final RxString selectedSupportType = ''.obs;
  final RxString selectedDepartment = ''.obs;
  final RxString selectedProcess = ''.obs;
  final RxString selectedSubProcess = ''.obs;
  final RxString selectedProblemType = ''.obs;
  final RxString selectedApplication = ''.obs;
  final RxString selectedAppEnvironment = ''.obs;
  final RxString selectedPriority = ''.obs;
  final RxString selectedSeverity = ''.obs;
  // Ticket Owner Selection
  final RxString selectedTicketOwner = ''.obs;
  final RxString ticketOwnerDisplayName = ''.obs;
  final RxList<Map<String, String>> ticketOwners = <Map<String, String>>[].obs;
  final RxBool isTicketOwnerLocked = false.obs;
  final RxBool isLockedByL1 = false.obs;
  final List<Map<String, String>> supportTypes = [
    {"id": "BUG", "name": "BUG"},
    {"id": "ENHANCEMENT", "name": "ENHANCEMENT"},
    {"id": "DATA_REQUEST", "name": "DATA REQUEST"},
    {"id": "SUPPORT", "name": "SUPPORT"},
    {"id": "OTHER", "name": "OTHER"},
  ];

  final RxList<Map<String, String>> departments = <Map<String, String>>[].obs;

  final RxList<Map<String, String>> processes = <Map<String, String>>[].obs;

  final RxList<Map<String, String>> subProcesses = <Map<String, String>>[].obs;

  final RxList<Map<String, String>> problemTypes = <Map<String, String>>[].obs;

  final RxList<Map<String, String>> appEnvironments =
      <Map<String, String>>[].obs;

  final RxList<Map<String, String>> applications = <Map<String, String>>[].obs;

  final RxList<Map<String, String>> priorities = <Map<String, String>>[].obs;

  final RxList<Map<String, String>> severities = <Map<String, String>>[].obs;
  final RxList<Map<String, String>> statuses = <Map<String, String>>[].obs;

  // Next Status Handler
  final RxList<Map<String, String>> nextStatuses = <Map<String, String>>[].obs;
  final RxString selectedNextStatus = ''.obs;

  // Assign Ticket
  final RxList<Map<String, dynamic>> assignableUsers =
      <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> assignedTickets =
      <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> assignedStatusCounts =
      <Map<String, dynamic>>[].obs;
  final RxString assignedSelectedStatusFilter = ''.obs;
  final RxString selectedAssignUser = ''.obs;
  final assignRemarksController = TextEditingController();
  final statusRemarksController = TextEditingController();
  final rcaController = TextEditingController();
  final solutionProvideController = TextEditingController();
  final RxString assignRemarks = ''.obs;

  final RxBool repeat = false.obs;

  final RxBool isLoadingApplicationMaster = false.obs;
  Timer? _applicationMasterDebounce;

  // Temporary storage for editing flow to handle dependent dropdowns
  String? _pendingProcessId;
  String? _pendingSubProcessId;
  String? _pendingProblemTypeId;

  final Rxn<Map<String, dynamic>> bookingRequestData =
      Rxn<Map<String, dynamic>>();

  UserData? _userData;
  // Employee Selection
  final RxString reportedBy = ''.obs;
  final RxList<Map<String, String>> reportedByEmp = <Map<String, String>>[].obs;
  @override
  void onInit() {
    super.onInit();
    _loadUserData();

    // Listen to department changes to fetch processes and ticket owners
    ever(selectedDepartment, (String deptId) {
      if (deptId.isNotEmpty) {
        resolveTicketOwner(); // Pehla check yahan bhi
      } else {
        processes.clear();
        selectedProcess.value = '';
        ticketOwners.clear();
        selectedTicketOwner.value = '';
        isTicketOwnerLocked.value = false;
        isLockedByL1.value = false;
      }
    });

    // // Listen to process changes to fetch sub-processes (Changed dependency)
    // ever(selectedProcess, (String processId) {
    //   if (processId.isNotEmpty) {
    //     fetchSubProcesses(processId: processId);
    //   } else {
    //     subProcesses.clear();
    //     selectedSubProcess.value = '';
    //   }
    // });

    // Listen to sub-process changes to fetch problem types (Changed dependency)
    // ever(selectedSubProcess, (String subProcessId) {
    //   if (subProcessId.isNotEmpty) {
    //     fetchProblemTypes(subProcessId: subProcessId);
    //     resolveTicketOwner();
    //   } else {
    //     problemTypes.clear();
    //     selectedProblemType.value = '';
    //     resolveTicketOwner();
    //   }
    // });

    ever(selectedApplication, (_) {
      _scheduleApplicationMasterFetch();
      resolveTicketOwner();
    });
    ever(selectedAppEnvironment, (_) => _scheduleApplicationMasterFetch());

    // fetchDepartments();
    // fetchAppEnvironments();
    // fetchPriorities();
    // fetchSeverities();
    // fetchApplications();
    // fetchStatusCounts();
    fetchTickets();
    // Debounce search query to avoid spamming APIs
    debounce(
      searchQuery,
          (_) => fetchTickets(),
      time: const Duration(milliseconds: 500),
    );

    // Debounce assigned search query to avoid spamming APIs
    debounce(
      assignedSearchQuery,
          (_) => fetchAssignedTickets(),
      time: const Duration(milliseconds: 500),
    );
  }

  @override
  void onClose() {
    _applicationMasterDebounce?.cancel();
    summaryController.dispose();
    detailsController.dispose();
    referenceNumberController.dispose();
    super.onClose();
  }

  void _scheduleApplicationMasterFetch() {
    _applicationMasterDebounce?.cancel();
    _applicationMasterDebounce = Timer(
      const Duration(milliseconds: 220),
      () => fetchApplicationMasterAndSetUrl(),
    );
  }

  String? _selectedAppEnvName() {
    final id = selectedAppEnvironment.value.trim();
    if (id.isEmpty) return null;
    final match = appEnvironments.firstWhereOrNull((e) => e['id'] == id);
    return match?['name'];
  }
  Future<void> fetchreportedByEmp() async {
    try {
      final uri = Endpoints.searchEmployee();
      final body = {
        "sortBy": "nameCode",
        "sortOrder": "asc",
        "select": {"nameCode": true, "id": true},
        "page": 1,
        "limit": 10
      };

      final response = await _apiService.postJson(uri, body);

      if (response != null && response['data'] != null) {
        final dataObj = response['data'];
        final List<dynamic> list = dataObj['data'] ?? [];

        reportedByEmp.assignAll(
          list.map((e) => {
            "id": e['id'].toString(),
            "name": e['nameCode'].toString(),
          }).toList(),
        );
      }
    } catch (e) {
      log("Error fetching employees: $e");
    }
  }

  // 1. L1 Support Person fetch karne ke liye (Exact match with your manual test)
  Future<Map<String, String>?> _fetchL1Support() async {
    if (selectedDepartment.value.isEmpty ||
        selectedProcess.value.isEmpty ||
        selectedSubProcess.value.isEmpty) {
      return null;
    }

    try {
      final uri = Endpoints.searchSubProcess();
      final body = {
        "page": 1,
        "limit": 1,
        "select": {
          "L1SupportPerson": {"select": {"name": true, "fullName": true, "id": true}}
        },
        "filters": {
          "departmentId": {"equals": selectedDepartment.value},
          "processId": {"equals": selectedProcess.value},
          "subProcessId": {"equals": selectedSubProcess.value}
        }
      };

      final response = await _apiService.postJson(uri, body);
      if (response != null && response['status'] == 'success') {
        final dataObj = response['data'];
        final list = (dataObj is Map) ? (dataObj['data'] as List?) : null;

        if (list != null && list.isNotEmpty && list[0]['L1SupportPerson'] != null) {
          final person = list[0]['L1SupportPerson'];
          final String? name = person['name']?.toString();
          final String? fullName = person['fullName']?.toString();

          // Priority: Name -> FullName
          final displayName = (name != null && name.isNotEmpty) ? name : fullName;

          if (displayName != null && displayName.isNotEmpty) {
            return {
              "id": person['id'].toString(),
              "name": displayName
            };
          }
        }
      }
    } catch (e) {
      log("L1 Fetch Error: $e");
    }
    return null;
  }

  // 2. Resolve Ticket Owner (Strict Priority Logic)
  Future<void> resolveTicketOwner() async {
    log("Starting resolution... Dept: ${selectedDepartment.value}, SubProcess: ${selectedSubProcess.value}");

    // Priority 1: Check L1 Support (HIGHEST PRIORITY)
    final l1 = await _fetchL1Support();
    if (l1 != null && l1['id'] != null) {
      log("Priority 1 Met: L1 Support Found -> ${l1['name']}");
      ticketOwnerDisplayName.value = l1['name']!;
      selectedTicketOwner.value = l1['id']!;
      ticketOwners.assignAll([l1]); // Dropdown binding ke liye 1 item rakha hai
      isTicketOwnerLocked.value = true;
      isLockedByL1.value = true;
      return;
    }

    // Agar L1 nahi mila, toh L1 lock hata do
    isLockedByL1.value = false;

    // Priority 2: Check Support Head (Sirf tab jab L1 na mila ho)
    final head = await _fetchSupportHead();
    if (head != null && head['id'] != null) {
      log("Priority 2 Met: Support Head Found -> ${head['name']}");
      ticketOwnerDisplayName.value = head['name']!;
      selectedTicketOwner.value = head['id']!;
      ticketOwners.assignAll([head]);
      isTicketOwnerLocked.value = true;
      return;
    }

    // Priority 3: Fallback (Jab dono missing ho, tabhi manual list load hogi)
    log("No default owner found. Loading Department list for manual selection...");
    ticketOwnerDisplayName.value = '';
    isTicketOwnerLocked.value = false;

    // Agar koi auto-owner set tha jo ab invalid ho gaya, toh reset karein
    if (ticketOwners.length == 1) {
      selectedTicketOwner.value = '';
    }

    if (selectedDepartment.value.isNotEmpty) {
      fetchTicketOwners(departmentId: selectedDepartment.value);
    } else {
      ticketOwners.clear();
      selectedTicketOwner.value = '';
    }
  }


// 2. Support Head fetch karne ke liye
  Future<Map<String, String>?> _fetchSupportHead() async {
    if (selectedApplication.value.isEmpty) return null;

    try {
      final uri = Endpoints.searchApplication();
      final body = {
        "page": 1,
        "limit": 1,
        "select": {
          "supportHead": {"select": {"name": true, "fullName": true, "id": true}}
        },
        "filters": {
          "id": {"equals": selectedApplication.value}
        }
      };

      final response = await _apiService.postJson(uri, body);
      if (response != null && response['status'] == 'success') {
        final list = response['data']['data'] as List;
        if (list.isNotEmpty && list[0]['supportHead'] != null) {
          final head = list[0]['supportHead'];
          final String? name = head['name']?.toString();
          final String? fullName = head['fullName']?.toString();

          // Priority: Name -> FullName
          final displayName = (name != null && name.isNotEmpty) ? name : fullName;

          if (displayName != null && displayName.isNotEmpty) {
            return {
              "id": head['id'].toString(),
              "name": displayName
            };
          }
        }
      }
    } catch (e) {
      log("Support Head Fetch Error: $e");
    }
    return null;
  }

  Future<void> fetchApplicationMasterAndSetUrl() async {
    final appId = selectedApplication.value.trim();
    final envId = selectedAppEnvironment.value.trim();
    if (appId.isEmpty || envId.isEmpty) return;
    if (isLoadingApplicationMaster.value) return;

    isLoadingApplicationMaster.value = true;
    try {
      final uri = Endpoints.searchApplication();
      final body = {
        "filters":{
          "id":{
            "equals": appId
          }
        },
        "page":1,
        "limit":1,
        "select":{
          "id":true,
          "applicationName":true,
          "applicationDevURL":true,
          "applicationStagingURL":true,
          "applicationProdURL":true
        }
      };

      final response = await _apiService.postJson(uri, body);
      if (response == null || response['status'] != 'success') {
        return;
      }

      final dataObj = response['data'];
      final list = (dataObj is Map) ? (dataObj['data'] as List?) : null;
      if (list == null || list.isEmpty) return;

      final item = list.first;
      if (item is! Map) return;

      final envName = (_selectedAppEnvName() ?? '').toLowerCase();
      String? url;
      if (envName.contains('stag')) {
        url = item['applicationStagingURL']?.toString();
      } else if (envName.contains('prod')) {
        url = item['applicationProdURL']?.toString();
      } else {
        url = item['applicationDevURL']?.toString();
      }

      if (url != null && url.trim().isNotEmpty) {
        appUrlController.text = url.trim();
        appUrl.value = url.trim();
      } else {
        appUrlController.clear();
        appUrl.value = '';
      }
    } catch (e) {
      log("Error fetching application master: $e");
    } finally {
      isLoadingApplicationMaster.value = false;
    }
  }

  void clearAssignFields() {
    selectedAssignUser.value = '';
    assignRemarksController.clear();
    statusRemarksController.clear();
    rcaController.clear();
    solutionProvideController.clear();
    repeat.value = false;
  }

  Future<void> _loadUserData() async {
    _userData = await StorageHelper.getUserData();
  }

  Future<void> fetchTicketDetails(String id) async {
    isDetailLoading.value = true;
    currentTicketDetails = null;
    try {
      final uri = Endpoints.ticketDetails(id);
      final body = {
        "page": 1,
        "limit": 10,
        "include": {
          "attachments": true,
          "priority": {
            "select": {"codeValue": true, "id": true},
          },
          "severity": {
            "select": {"codeValue": true, "id": true},
          },
          "status": {
            "select": {"codeValue": true, "id": true},
          },
          "reportedBy": {
            "select": {"id": true},
          },
          "assignedTo": {
            "select": {"nameCode": true, "id": true},
          },
          "process": {
            "select": {"nameCode": true, "id": true},
          },
          "subProcess": {
            "select": {"nameCode": true, "id": true},
          },
          "department": {
            "select": {"nameCode": true, "id": true},
          },
          "problemType": {
            "select": {"name": true, "id": true},
          },
          "application": {
            "select": {"applicationName": true, "id": true},
          },
          "appEnvironment": {
            "select": {"codeValue": true, "id": true},
          },
          "ticketOwner": { "select": {"id": true, "nameCode": true} },
          "history": {
            "include": {
              "changedByUser": {
                "select": {"nameCode": true},
              },
            },
          },
        },
      };

      final response = await _apiService.postJson(uri, body);

      if (response != null && response['status'] == 'success') {
        currentTicketDetails = response['data'];

        if (currentTicketDetails != null) {
          _populateFormWithDetails(currentTicketDetails!);
        }
      }
    } catch (e) {
      log("Error fetching ticket details: $e");
      showCommonDialog(
        title: "error".tr,
        message: "failed_load_ticket_details".tr,
        isError: true,
      );
    } finally {
      isDetailLoading.value = false;
    }
  }

  final RxBool isHistoryLoading = false.obs;
  final RxList<Map<String, dynamic>> ticketHistoryList = <Map<String, dynamic>>[].obs;

  Future<List<Map<String, dynamic>>> fetchTicketHistory(String ticketId) async {
    isHistoryLoading.value = true;
    try {
      final uri = Endpoints.ticketDetails(ticketId);
      final body = {
        "include": {
          "history": {
            "orderBy": {"changedAt": "desc"},
            "include": {
              "changedByUser": {
                "select": {"nameCode": true}
              }
            }
          }
        }
      };

      final response = await _apiService.postJson(uri, body);
      if (response != null && response['status'] == 'success' && response['data'] != null) {
        final historyRaw = response['data']['history'];
        if (historyRaw is List) {
          final list = historyRaw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
          ticketHistoryList.assignAll(list);
          return list;
        }
      }
      ticketHistoryList.clear();
      return [];
    } catch (e) {
      log("Error fetching ticket history: $e");
      ticketHistoryList.clear();
      return [];
    } finally {
      isHistoryLoading.value = false;
    }
  }

  final RxBool isChatLoading = false.obs;
  final RxList<Map<String, dynamic>> ticketChatList = <Map<String, dynamic>>[].obs;

  Future<List<Map<String, dynamic>>> fetchTicketChat(String ticketId) async {
    isChatLoading.value = true;
    try {
      final uri = Endpoints.ticketChat(ticketId);
      final response = await _apiService.getJson(uri);
      if (response != null && response['status'] == 'success' && response['data'] != null) {
        final chatRaw = response['data'];
        if (chatRaw is List) {
          final list = chatRaw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
          ticketChatList.assignAll(list);
          return list;
        }
      }
      ticketChatList.clear();
      return [];
    } catch (e) {
      log("Error fetching ticket chat: $e");
      ticketChatList.clear();
      return [];
    } finally {
      isChatLoading.value = false;
    }
  }

  void _populateFormWithDetails(Map<String, dynamic> data) {
    // Populate text controllers
    if (data['remarks'] != null) remarksController.text = data['remarks'];
    if (data['appUrl'] != null) {
      appUrlController.text = data['appUrl'];
      appUrl.value = data['appUrl'];
    }
    if (data['typeSummary'] != null) {
      summaryController.text = data['typeSummary'];
    }
    if (data['typeDetails'] != null) {
      detailsController.text = data['typeDetails'];
    }
    if (data['referenceNumber'] != null) {
      referenceNumberController.text = data['referenceNumber'].toString();
    }
    // Defensive helper to resolve UUID from either root key or nested relation map
    String? getRelationId(String key) {
      if (data[key] != null) return data[key].toString();
      final relationKey = key.endsWith('Id') ? key.substring(0, key.length - 2) : key;
      if (data[relationKey] is Map && data[relationKey]['id'] != null) {
        return data[relationKey]['id'].toString();
      }
      return null;
    }

    // Populate dropdowns with resolved UUIDs
    if (data['type'] != null) selectedSupportType.value = data['type'].toString();

    final appId = getRelationId('applicationId');
    if (appId != null) selectedApplication.value = appId;

    final envId = getRelationId('appEnvironmentId');
    if (envId != null) selectedAppEnvironment.value = envId;

    final prioId = getRelationId('priorityId');
    if (prioId != null) selectedPriority.value = prioId;

    final severId = getRelationId('severityId');
    if (severId != null) selectedSeverity.value = severId;

    final deptId = getRelationId('departmentId');
    if (deptId != null) {
      _pendingProcessId = getRelationId('processId');
      _pendingSubProcessId = getRelationId('subProcessId');
      _pendingProblemTypeId = getRelationId('problemTypeId');

      selectedDepartment.value = deptId;
    }
  }

  void clearForm() {
    summaryController.clear();
    detailsController.clear();
    remarksController.clear();
    attachments.clear();
    referenceNumberController.clear();
    appUrlController.clear();
    appUrl.value = '';
    // Set to empty
    selectedSupportType.value = '';
    selectedApplication.value = '';
    selectedPriority.value = '';
    selectedSeverity.value = '';
    selectedAppEnvironment.value = '';

    // Clear selections
    selectedDepartment.value = '';
    selectedProcess.value = '';
    selectedSubProcess.value = '';
    selectedProblemType.value = '';
    reportedBy.value = '';
    selectedTicketOwner.value = '';
    ticketOwnerDisplayName.value = '';
    ticketOwners.clear();
    isTicketOwnerLocked.value = false;
    isLockedByL1.value = false;

    // Clear lists to prevent stale data
    processes.clear();
    subProcesses.clear();
    problemTypes.clear();

    currentTicketDetails = null;
    bookingRequestData.value = null;
    _pendingProcessId = null;
    _pendingSubProcessId = null;
    _pendingProblemTypeId = null;
  }

  final TicketRepository _ticketRepository = TicketRepository();

  Future<void> fetchTickets() async {
    isListLoading.value = true;
    try {
      // Ensure user data is loaded to get the ID
      if (_userData == null) {
        await _loadUserData();
      }

      final result = await _ticketRepository.fetchTickets(
        page: 1,
        limit: 50,
        sortBy: sortBy.value,
        sortOrder: sortOrder.value,
        searchQuery: searchQuery.value,

        statusId: selectedStatusFilter.value,
        activeFilters: activeFilters,
      );

      tickets.assignAll(result.items.map((e) => e.toJson()).toList());

      if (selectedStatusFilter.value.isEmpty) {
        int draftCount = 0;
        int assignedCount = 0;
        int inProgressCount = 0;
        for (final item in result.items) {
          final sId = item.statusId ?? (item.rawJson['status'] is Map ? item.rawJson['status']['id']?.toString() : null);
          final sCode = item.rawJson['status'] is Map ? item.rawJson['status']['codeValue']?.toString().toLowerCase() : null;
          if (sId == statusDraftId || sCode == 'draft') {
            draftCount++;
          } else if (sId == statusAssignedId || sCode == 'assigned') {
            assignedCount++;
          } else if (sId == statusInProgressId || sCode == 'inprogress') {
            inProgressCount++;
          }
        }
        statusCountMap['all'] = result.totalRecords > 0 ? result.totalRecords : result.items.length;
        statusCountMap[statusDraftId] = draftCount;
        statusCountMap[statusAssignedId] = assignedCount;
        statusCountMap[statusInProgressId] = inProgressCount;
      }
    } catch (e) {
      log("Error fetching tickets: $e");
    } finally {
      isListLoading.value = false;
    }
  }

  void selectStatusFilter(String statusId) {
    if (selectedStatusFilter.value == statusId) return;
    selectedStatusFilter.value = statusId;
    fetchTickets();
  }

  void applySorting(String field, String order) {
    sortBy.value = field;
    sortOrder.value = order;
    fetchTickets();
  }

  void applyDynamicFilters(Map<String, dynamic> filters) {
    activeFilters.assignAll(filters);
    fetchTickets();
  }

  void clearFilters() {
    activeFilters.clear();
    fetchTickets();
  }

  void applyAssignedSorting(String field, String order) {
    assignedSortBy.value = field;
    assignedSortOrder.value = order;
    fetchAssignedTickets();
  }

  void applyAssignedDynamicFilters(Map<String, dynamic> filters) {
    assignedActiveFilters.assignAll(filters);
    fetchAssignedTickets();
  }

  void clearAssignedFilters() {
    assignedActiveFilters.clear();
    fetchAssignedTickets();
  }

  // Future<void> fetchStatusCounts() async {
  //   try {
  //     final uri = Endpoints.ticketStatusCount();
  //     final Map<String, dynamic> body = {}; // Empty body as per curl

  //     final response = await _apiService.postJson(uri, body);

  //     if (response != null && response['status'] == 'success') {
  //       final data = response['data'];
  //       if (data != null && data['byStatus'] != null) {
  //         final List<dynamic> list = data['byStatus'];
  //         statusCounts.assignAll(list.map((e) => Map<String, dynamic>.from(e)).toList());

  //         // Add "All" option logic if needed, or handle it in UI
  //         // We can store the total count too if we want, maybe in another variable or just use the sum
  //       }
  //     }
  //   } catch (e) {
  //     log("Error fetching status counts: $e");
  //   }
  // }

  Future<void> fetchApplications() async {
    try {
      final uri = Endpoints.searchApplication();
      final body = {
        "sortBy":"applicationName",
        "sortOrder":"asc",
        "select":{
          "applicationName":true,
          "id":true
        },
        "page":1,
        "limit":10
      };

      final response = await _apiService.postJson(uri, body);

      if (response != null && response['data'] != null) {
        final dataObj = response['data'];
        final List<dynamic> list = dataObj['data'] ?? [];

        applications.assignAll(
          list
              .map(
                (e) => {
                  "id": e['id'].toString(),
                  "name": e['applicationName'].toString(),
                },
              )
              .toList(),
        );
      }
    } catch (e) {
      log("Error fetching applications: $e");
    }
  }

  Future<void> fetchSeverities() async {
    try {
      final uri = Endpoints.searchGeneralCode();
      final body = {
        "filters":{
          "codeType":"SupportTicketSeverity"
        },
        "sortBy":"codeValue",
        "sortOrder":"asc",
        "select":{
          "codeValue":true,
          "id":true
        },
        "page":1,
        "limit":10
      };

      final response = await _apiService.postJson(uri, body);

      if (response != null && response['data'] != null) {
        final dataObj = response['data'];
        final List<dynamic> list = dataObj['data'] ?? [];

        severities.assignAll(
          list
              .map(
                (e) => {
                  "id": e['id'].toString(),
                  "name": e['codeValue'].toString(),
                },
              )
              .toList(),
        );
      }
    } catch (e) {
      log("Error fetching severities: $e");
    }
  }

  Future<void> fetchPriorities() async {
    try {
      final uri = Endpoints.searchGeneralCode();
      final body = {
        "filters":{
          "codeType":"Priority"
        },
        "sortBy":"codeValue",
        "sortOrder":"asc",
        "select":{
          "codeValue":true,
          "id":true
        },
        "page":1,
        "limit":10
      };

      final response = await _apiService.postJson(uri, body);

      if (response != null && response['data'] != null) {
        final dataObj = response['data'];
        final List<dynamic> list = dataObj['data'] ?? [];

        priorities.assignAll(
          list
              .map(
                (e) => {
                  "id": e['id'].toString(),
                  "name": e['codeValue'].toString(),
                },
              )
              .toList(),
        );
      }
    } catch (e) {
      log("Error fetching priorities: $e");
    }
  }

  Future<void> fetchAppEnvironments() async {
    try {
      final uri = Endpoints.searchGeneralCode();
      final body = {
        "filters":{
          "codeType":"AppEnv"
        },
        "sortBy":"codeValue",
        "sortOrder":"asc",
        "select":{
          "codeValue":true
        },
        "page":1,
        "limit":10
      };

      final response = await _apiService.postJson(uri, body);

      if (response != null && response['data'] != null) {
        final dataObj = response['data'];
        final List<dynamic> list = dataObj['data'] ?? [];

        appEnvironments.assignAll(
          list
              .map(
                (e) => {
                  "id": e['id'].toString(),
                  "name": e['codeValue'].toString(),
                },
              )
              .toList(),
        );
      }
    } catch (e) {
      log("Error fetching app environments: $e");
    }
  }
  Future<void> fetchTicketOwners({String? departmentId}) async {
    try {
      final uri = Endpoints.searchEmployee();
      final body = {
        "sortBy": "nameCode",
        "sortOrder": "asc",
        "select": {"nameCode": true, "id": true},
        "filters": {
          if (departmentId != null) "departmentId": {"equals": departmentId}
        },
        "page": 1,
        "limit": 10
      };

      final response = await _apiService.postJson(uri, body);

      if (response != null && response['status'] == 'success') {
        final dataObj = response['data'];
        final List<dynamic> list = (dataObj is Map) ? (dataObj['data'] ?? []) : [];

        ticketOwners.assignAll(
          list.map((e) => {
            "id": e['id'].toString(),
            "name": e['nameCode'].toString(),
          }).toList(),
        );
      }
    } catch (e) {
      log("Error fetching ticket owners: $e");
    }
  }

  String _basename(String path) {
    final normalized = path.replaceAll('\\', Platform.pathSeparator);
    final parts = normalized.split(Platform.pathSeparator);
    return parts.isEmpty ? path : parts.last;
  }

  String _guessMimeType(String filename) {
    final n = filename.toLowerCase();
    if (n.endsWith('.jpg') || n.endsWith('.jpeg')) return 'image/jpeg';
    if (n.endsWith('.png')) return 'image/png';
    if (n.endsWith('.pdf')) return 'application/pdf';
    return 'application/octet-stream';
  }

  MediaType _toMediaType(String mime) {
    final parts = mime.split('/');
    if (parts.length == 2) return MediaType(parts[0], parts[1]);
    return MediaType('application', 'octet-stream');
  }

  Future<void> fetchNextStatuses(String currentStatusId) async {
    nextStatuses.clear();
    selectedNextStatus.value = '';

    try {
      final uri = Endpoints.searchStatusHandler();
      // Added filter for currentStatusId to ensure we get the correct handler
      final body = {
        "include": {
          "nextStatusIds": {
            "include": {
              "nextStatus": {
                "select": {"codeValue": true, "id": true},
              },
            },
          },
          "currentStatus": {
            "select": {"codeValue": true, "id": true},
          },
        },
        "filters": {"currentStatusId": currentStatusId},
      };

      final response = await _apiService.postJson(uri, body);

      if (response != null && response['data'] != null) {
        final dataObj = response['data'];
        final List<dynamic> list = dataObj['data'] ?? [];

        // Find the handler for the current status (should be the first one if filtered)
        final currentHandler = list.firstWhere(
          (element) => element['currentStatusId'] == currentStatusId,
          orElse: () => null,
        );

        if (currentHandler != null) {
          final List<Map<String, String>> statuses = [];

          // Add current status first
          if (currentHandler['currentStatus'] != null) {
            final currentStatus = currentHandler['currentStatus'];
            statuses.add({
              "id": currentStatus['id'].toString(),
              "codeValue": currentStatus['codeValue'].toString(),
            });
          }

          // Add next statuses
          if (currentHandler['nextStatusIds'] != null) {
            final List<dynamic> nextStatusList =
                currentHandler['nextStatusIds'];
            statuses.addAll(
              nextStatusList.map((e) {
                final nextStatus = e['nextStatus'];
                return {
                  "id": nextStatus['id'].toString(),
                  "codeValue": nextStatus['codeValue'].toString(),
                };
              }).toList(),
            );
          }

          nextStatuses.assignAll(statuses);

          // Select the first one (which is current status if available)
          if (nextStatuses.isNotEmpty) {
            selectedNextStatus.value = nextStatuses[0]['id']!;
          }
        } else {
          log("No handler found for current status ID: $currentStatusId");
        }
      }
    } catch (e) {
      log("Error fetching next statuses: $e");
    }
  }

  Future<void> fetchAssignableUsers({String? departmentId}) async {
    try {
      final uri = Endpoints.searchUserList();
      final Map<String, dynamic> body = {
        "page": 1,
        "limit": 50,
        "sortBy": "createdAt",
        "sortOrder": "desc",
        "filters": {},
      };

      if (departmentId != null && departmentId.isNotEmpty) {
        body['filters']['departmentId'] = departmentId;
      }

      final response = await _apiService.postJson(uri, body);

      if (response != null && response['data'] != null) {
        final dataObj = response['data'];
        List<dynamic> list = [];

        // Handle various nested response structures
        if (dataObj is List) {
          list = dataObj;
        } else if (dataObj is Map) {
          if (dataObj['data'] is List) {
            list = dataObj['data'];
          } else if (dataObj['data'] is Map &&
              dataObj['data']['data'] is List) {
            list = dataObj['data']['data'];
          }
        }

        assignableUsers.assignAll(
          list.map((e) => Map<String, dynamic>.from(e)).toList(),
        );
      }
    } catch (e) {
      log("Error fetching users: $e");
    }
  }

  Future<void> assignTicket(String ticketId) async {
    if (selectedAssignUser.value.isEmpty) {
      showCommonDialog(
        title: "error".tr,
        message: "select_user_error".tr,
        isError: true,
      );
      return;
    }

    try {
      final uri = Endpoints.updateTicket(ticketId);
      final Map<String, dynamic> dataMap = {
        "assignedToId": selectedAssignUser.value,
        "remarks": assignRemarksController.text.isNotEmpty
            ? assignRemarksController.text
            : statusRemarksController.text,
        "RCA": rcaController.text,
        "solutionProvide": solutionProvideController.text,
        "repeat": repeat.value,
      };

      // The update-ticket endpoint uses PUT and requires multipart/form-data.
      // The JSON data must be sent as a string in the "data" field.
      final fields = {"data": jsonEncode(dataMap)};

      final response = await _apiService.putMultipart(
        uri,
        fields: fields,
        headers:
            {}, // No extra headers needed, content-type is set by MultipartRequest
      );

      if (response != null &&
          response is Map &&
          response['status'] == 'success') {
        Get.back(); // Close bottom sheet
        showCommonDialog(
          title: "success".tr,
          message: "ticket_assigned_success".tr,
          isError: false,
        );
        fetchTickets();
        selectedAssignUser.value = '';
        assignRemarksController.clear();
        rcaController.clear();
        solutionProvideController.clear();
        repeat.value = false;
      } else {
        final msg = (response is Map)
            ? (response['message']?.toString() ?? "ticket_assign_failed".tr)
            : "ticket_assign_failed".tr;
        showCommonDialog(title: "error".tr, message: msg, isError: true);
      }
    } catch (e) {
      log("Error assigning ticket: $e");
      showCommonDialog(
        title: "error".tr,
        message: "${'ticket_assign_failed'.tr}: $e",
        isError: true,
      );
    }
  }

  Future<void> fetchDepartments() async {
    try {
      final uri = Endpoints.searchDepartment();
      final body = {
        "sortBy":"nameCode",
        "sortOrder":"asc",
        "select":{
          "nameCode":true,
          "id":true
        },
        "page":1,
        "limit":10
      };

      final response = await _apiService.postJson(uri, body);

      if (response != null && response['data'] != null) {
        // Updated based on actual response structure: {"data": {"data": [...]}}
        final dataObj = response['data'];
        final List<dynamic> list = dataObj['data'] ?? [];

        departments.assignAll(
          list
              .map(
                (e) => {
                  "id": e['id'].toString(),
                  "name": e['nameCode'].toString(),
                },
              )
              .toList(),
        );

        if (departments.isNotEmpty) {
          // Do not auto-select to force user to choose
          // selectedDepartment.value = departments[0]['id']!;
        }
      }
    } catch (e) {
      log("Error fetching departments: $e");
    }
  }

  Future<void> fetchProcesses({String? departmentId}) async {
    try {
      final uri = Endpoints.searchProcess();
      final body = {
        "sortBy":"nameCode",
        "sortOrder":"asc",
        "select":{
          "nameCode":true,
          "id":true
        },
        "filters":{
          if (departmentId != null) "departmentId": {"equals": departmentId},
        },
        "page":1,
        "limit":10
      };

      final response = await _apiService.postJson(uri, body);

      if (response != null && response['data'] != null) {
        final dataObj = response['data'];
        final List<dynamic> list = dataObj['data'] ?? [];

        processes.assignAll(
          list
              .map(
                (e) => {
                  "id": e['id'].toString(),
                  "name": e['nameCode'].toString(),
                },
              )
              .toList(),
        );

        // Reset process selection when fetching new list
        if (_pendingProcessId != null) {
          // Verify if pending ID exists in the new list
          final exists = processes.any((e) => e['id'] == _pendingProcessId);
          if (exists) {
            selectedProcess.value = _pendingProcessId!;
          } else {
            selectedProcess.value = '';
          }
          _pendingProcessId = null; // Clear after use
        } else {
          selectedProcess.value = '';
        }
      }
    } catch (e) {
      log("Error fetching processes: $e");
    }
  }

  Future<void> fetchSubProcesses({required String processId}) async {
    try {
      final uri = Endpoints.searchSubProcess();
      final body = {
        "sortBy":"nameCode",
        "sortOrder":"asc",
        "select":{
          "nameCode":true,
          "id":true
        },
        "filters":{
          "processId":{
            "equals": processId
          }
        },
        "page":1,
        "limit":10
      };

      final response = await _apiService.postJson(uri, body);

      if (response != null && response['data'] != null) {
        final dataObj = response['data'];
        final List<dynamic> list = dataObj['data'] ?? [];

        subProcesses.assignAll(
          list
              .map(
                (e) => {
                  "id": e['id'].toString(),
                  "name": e['nameCode']?.toString() ?? e['name'].toString(),
                },
              )
              .toList(),
        );

        // Reset sub-process selection when fetching new list
        if (_pendingSubProcessId != null) {
          final exists = subProcesses.any(
            (e) => e['id'] == _pendingSubProcessId,
          );
          if (exists) {
            selectedSubProcess.value = _pendingSubProcessId!;
          } else {
            selectedSubProcess.value = '';
          }
          _pendingSubProcessId = null;
        } else {
          selectedSubProcess.value = '';
        }
      }
    } catch (e) {
      log("Error fetching sub-processes: $e");
    }
  }

  Future<void> fetchProblemTypes({required String subProcessId}) async {
    try {
      final uri = Endpoints.searchProblemType();
      final body = {
        "sortBy":"name",
        "sortOrder":"asc",
        "select":{
          "name":true,
          "id":true
        },
        "filters": {
          "subProcessId": {"equals": subProcessId},
        },
        "page":1,
        "limit":10
      };

      final response = await _apiService.postJson(uri, body);

      if (response != null && response['data'] != null) {
        final dataObj = response['data'];
        final List<dynamic> list = dataObj['data'] ?? [];

        problemTypes.assignAll(
          list
              .map(
                (e) => {"id": e['id'].toString(), "name": e['name'].toString()},
              )
              .toList(),
        );

        if (_pendingProblemTypeId != null) {
          final exists = problemTypes.any(
            (e) => e['id'] == _pendingProblemTypeId,
          );
          if (exists) {
            selectedProblemType.value = _pendingProblemTypeId!;
          } else {
            selectedProblemType.value = '';
          }
          _pendingProblemTypeId = null;
        } else {
          selectedProblemType.value = '';
        }
      }
    } catch (e) {
      log("Error fetching problem types: $e");
    }
  }

  Future<void> fetchStatuses() async {
    try {
      final uri = Endpoints.searchGeneralCode();
      final body = {
        "page": 1,
        "limit": 1000,
        "filters": {
          "codeType": {"equals": "SupportTicketStatus"},
        },
      };

      final response = await _apiService.postJson(uri, body);

      if (response != null && response['data'] != null) {
        final dataObj = response['data'];
        final List<dynamic> list = dataObj['data'] ?? [];

        statuses.assignAll(
          list
              .map(
                (e) => {
                  "id": e['id'].toString(),
                  "name": e['codeValue'].toString(),
                },
              )
              .toList(),
        );
      }
    } catch (e) {
      log("Error fetching statuses: $e");
    }
  }

  Future<void> fetchAssignedTickets() async {
    isListLoading.value = true;
    try {
      if (_userData == null) {
        await _loadUserData();
      }

      final result = await _ticketRepository.fetchAssignedTickets(
        page: 1,
        limit: 50,
        sortBy: assignedSortBy.value,
        sortOrder: assignedSortOrder.value,
        searchQuery: assignedSearchQuery.value,
        statusId: assignedSelectedStatusFilter.value,
        activeFilters: assignedActiveFilters,
      );

      assignedTickets.assignAll(result.items.map((e) => e.toJson()).toList());
    } catch (e) {
      log("Error fetching assigned tickets: $e");
    } finally {
      isListLoading.value = false;
    }
  }

  Future<void> updateTicketStatus(
    String ticketId, {
    String? statusId,
    String? assignedToId,
    String? remarks,
  }) async {
    try {
      final uri = Endpoints.updateTicket(ticketId);

      // Use provided statusId or fallback to selectedNextStatus
      final actualStatusId =
          statusId ??
          (selectedNextStatus.value.isNotEmpty
              ? selectedNextStatus.value
              : null);

      final Map<String, dynamic> dataMap = {};

      if (actualStatusId != null) dataMap['statusId'] = actualStatusId;
      if (assignedToId != null) dataMap['assignedToId'] = assignedToId;

      // Handle remarks
      if (remarks != null) {
        dataMap['remarks'] = remarks;
      } else if (statusRemarksController.text.isNotEmpty) {
        dataMap['remarks'] = statusRemarksController.text.trim();
      } else {
        dataMap['remarks'] = "";
      }

      // Handle RCA (uppercase key as per curl)
      dataMap['RCA'] = rcaController.text.trim();

      // Handle solutionProvide
      dataMap['solutionProvide'] = solutionProvideController.text.trim();

      // Handle repeat (boolean, key 'repeat')
      dataMap['repeat'] = repeat.value;

      // Wrap in 'data' field as JSON string
      final Map<String, String> fields = {'data': jsonEncode(dataMap)};

      final response = await _apiService.putMultipart(
        uri,
        fields: fields,
        headers: {},
      );

      if (response != null &&
          response is Map &&
          response['status'] == 'success') {
        Get.back();
        showCommonDialog(
          title: "success".tr,
          message: "status_updated_success".tr,
          isError: false,
        );
        fetchAssignedTickets();
        clearAssignFields(); // Clear fields after success
      } else {
        final msg = (response is Map)
            ? (response['message']?.toString() ?? "status_update_failed".tr)
            : "status_update_failed".tr;
        showCommonDialog(title: "error".tr, message: msg, isError: true);
      }
    } catch (e) {
      log("Error updating status: $e");
      showCommonDialog(
        title: "error".tr,
        message: "${'status_update_failed'.tr}: $e",
        isError: true,
      );
    }
  }

  Future<void> pickImage(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'attach_screenshot'.tr,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildImageSourceOption(
                  context,
                  Icons.camera_alt,
                  'camera'.tr,
                  () async {
                    Navigator.pop(context);
                    if (await AppPermissionHandler()
                        .requestCameraPermission()) {
                      if (context.mounted) {
                        final file = await CameraService.openCustomCamera(
                          context,
                        );
                        if (file != null) {
                          attachments.add(file);
                        }
                      }
                    }
                  },
                ),
                _buildImageSourceOption(
                  context,
                  Icons.photo_library,
                  'gallery'.tr,
                  () async {
                    Navigator.pop(context);
                    if (await AppPermissionHandler()
                        .requestGalleryPermission()) {
                      if (context.mounted) {
                        final file = await Navigator.push<File>(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CustomGalleryPage(),
                          ),
                        );
                        if (file != null) {
                          attachments.add(file);
                        }
                      }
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

  Widget _buildImageSourceOption(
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

  Future<void> submitTicket() async {
    if (selectedSupportType.value.isEmpty) {
      showCommonDialog(
        title: "error".tr,
        message: "select_support_type".tr,
        isError: true,
      );
      return;
    }
    if (selectedDepartment.value.isEmpty) {
      showCommonDialog(
        title: "error".tr,
        message: "select_department".tr,
        isError: true,
      );
      return;
    }
    if (selectedProcess.value.isEmpty) {
      showCommonDialog(
        title: "error".tr,
        message: "select_process".tr,
        isError: true,
      );
      return;
    }
    if (selectedSubProcess.value.isEmpty) {
      showCommonDialog(
        title: "error".tr,
        message: "select_sub_process".tr,
        isError: true,
      );
      return;
    }
    if (selectedProblemType.value.isEmpty) {
      showCommonDialog(
        title: "error".tr,
        message: "select_problem_type".tr,
        isError: true,
      );
      return;
    }
    if (selectedPriority.value.isEmpty) {
      showCommonDialog(
        title: "error".tr,
        message: "select_priority".tr,
        isError: true,
      );
      return;
    }
    if (selectedSeverity.value.isEmpty) {
      showCommonDialog(
        title: "error".tr,
        message: "select_severity".tr,
        isError: true,
      );
      return;
    }
    if (summaryController.text.trim().isEmpty) {
      showCommonDialog(
        title: "error".tr,
        message: "enter_summary_error".tr,
        isError: true,
      );
      return;
    }
    if (detailsController.text.trim().isEmpty) {
      showCommonDialog(
        title: "error".tr,
        message: "enter_details_error".tr,
        isError: true,
      );
      return;
    }
    if (reportedBy.value.isEmpty) {
      showCommonDialog(
        title: "error".tr,
        message: "Please select employee in Reported By field.",
        isError: true,
      );
      return;
    }
    if (selectedTicketOwner.value.isEmpty) {
      showCommonDialog(
        title: "error".tr,
        message: "Please select Ticket Owner.",
        isError: true,
      );
      return;
    }

    isLoading.value = true;
    try {
      final isEditing = currentTicketDetails != null;
      final uri = isEditing
          ? Endpoints.updateTicket(currentTicketDetails!['id'].toString())
          : Endpoints.addTicket();

      final headers = {'accept': 'application/json'};

      if (_userData == null) {
        await _loadUserData();
      }
      if (_userData?.id == null || _userData!.id!.toString().trim().isEmpty) {
        showCommonDialog(
          title: "error".tr,
          message: "User session not found. Please login again.",
          isError: true,
        );
        return;
      }



      final data = <String, dynamic>{
        "referenceNumber": referenceNumberController.text.trim(),
        "reportedById": reportedBy.value,
        "ticketOwnerId": selectedTicketOwner.value,
        "appEnvironmentId": selectedAppEnvironment.value,
        "appUrl": appUrlController.text,
        "applicationId": selectedApplication.value,
        "type": selectedSupportType.value,
        "typeSummary": summaryController.text,
        "typeDetails": detailsController.text,
        "processId": selectedProcess.value,
        "subProcessId": selectedSubProcess.value,
        "departmentId": selectedDepartment.value,
        "priorityId": selectedPriority.value,
        "severityId": selectedSeverity.value,
        "problemTypeId": selectedProblemType.value,
        "remarks": remarksController.text.trim(),

        if (bookingRequestData.value != null) ...bookingRequestData.value!,
      };

      final filesMetaList = <Map<String, dynamic>>[];
      final files = <MultipartFilePath>[];

      final docNoFromTicket =
          currentTicketDetails?['ticketNo']?.toString().trim() ??
          currentTicketDetails?['ticketNumber']?.toString().trim() ??
          currentTicketDetails?['ticketCode']?.toString().trim();
      final fallbackDocNo =
          'TKT_${DateTime.now().millisecondsSinceEpoch.toString()}';
      final documentNumber =
          (docNoFromTicket != null && docNoFromTicket.isNotEmpty)
          ? docNoFromTicket
          : fallbackDocNo;

      for (int i = 0; i < attachments.length; i++) {
        final f = attachments[i];
        if (!await f.exists()) {
          log("Attachment file does not exist, skipping: ${f.path}");
          continue;
        }
        final filename = _basename(f.path);
        final size = await f.length();
        final lastModified = (await f.lastModified()).millisecondsSinceEpoch;
        final mime = _guessMimeType(filename);
        final uniqueId = '${DateTime.now().millisecondsSinceEpoch}_$i';

        files.add(
          MultipartFilePath(
            field: 'files',
            path: f.path,
            filename: filename,
            contentType: _toMediaType(mime),
          ),
        );

        filesMetaList.add({
          "id": uniqueId,
          "name": filename,
          "size": size,
          "type": mime,
          "lastModified": lastModified,
          "documentType": "SUPPORT_TICKET",
          "documentNumber": documentNumber,
          "description": "Support ticket attachment",
          "uniqueId": uniqueId,
        });
      }

      final fields = <String, String>{
        'data': jsonEncode(data),
        if (filesMetaList.isNotEmpty) 'filesMeta': jsonEncode(filesMetaList),
      };

      // Outgoing Request Logs (Captured by Logcat under I/flutter tag)
      debugPrint("====================================");
      debugPrint("====== FLUTTER TICKET REQUEST ======");
      debugPrint("  URI: $uri");
      debugPrint("  Payload JSON: ${jsonEncode(data)}");
      debugPrint("  FilesMeta: ${jsonEncode(filesMetaList)}");
      debugPrint("  Files count: ${attachments.length}");
      for (var f in attachments) {
        debugPrint("    - ${f.path} (${_basename(f.path)})");
      }
      debugPrint("====================================");


      final response = isEditing
          ? await _apiService.putMultipartFromPaths(
              uri,
              fields: fields,
              headers: headers,
              files: filesMetaList.isEmpty ? null : files,
            )
          : await _apiService.postMultipartFromPaths(
              uri,
              fields: fields,
              headers: headers,
              files: filesMetaList.isEmpty ? null : files,
            );

      // Incoming Response Logs (Captured by Logcat under I/flutter tag)
      debugPrint("====================================");
      debugPrint("====== FLUTTER TICKET RESPONSE =====");
      debugPrint("  Response payload: ${jsonEncode(response)}");
      debugPrint("====================================");

      final status = response is Map ? response['status']?.toString() : null;
      final msg = response is Map ? response['message']?.toString() : null;
      if (status?.toLowerCase() != 'success') {
        showCommonDialog(
          title: "error".tr,
          message: msg ?? "Failed to create ticket",
          isError: true,
        );
        return;
      }

      fetchTickets(); // Refresh the list
      clearForm(); // Clear the form fields
      Get.back();
      showCommonDialog(
        title: "success".tr,
        message:
            msg ??
            (isEditing
                ? "ticket_updated_success".tr
                : "ticket_created_success".tr),
        isError: false,
      );
    } catch (e) {
      showCommonDialog(title: "error".tr, message: e.toString(), isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  /// Call this from any button/dev screen to manually fire the add-ticket
  /// multipart request with one image, then print the raw response so you
  /// can compare what the backend actually receives vs. what you expect.
  Future<void> debugUploadTicket(File imageFile) async {
    if (_userData == null) await _loadUserData();

    final uri =
        Endpoints.testUpload(); // hits local backend only — real APIs still use Dev baseUrl
    final filename = _basename(imageFile.path);
    final mime = _guessMimeType(filename);
    final size = await imageFile.length();
    final lastModified =
        (await imageFile.lastModified()).millisecondsSinceEpoch;
    final uniqueId = 'DBG_${DateTime.now().millisecondsSinceEpoch}';
    final documentNumber = 'DBG_TKT_${DateTime.now().millisecondsSinceEpoch}';

    final data = <String, dynamic>{
      "reportedById": _userData?.id ?? 'DEBUG_USER',
      "appEnvironmentId": selectedAppEnvironment.value.isNotEmpty
          ? selectedAppEnvironment.value
          : 'DEBUG_ENV',
      "appUrl": appUrlController.text.isNotEmpty
          ? appUrlController.text
          : 'https://debug.example.com',
      "applicationId": selectedApplication.value.isNotEmpty
          ? selectedApplication.value
          : 'DEBUG_APP',
      "type": "BUG",
      "typeSummary": "DEBUG UPLOAD TEST",
      "typeDetails": "Testing multipart image upload",
      "processId": selectedProcess.value.isNotEmpty
          ? selectedProcess.value
          : 'DEBUG_PROCESS',
      "subProcessId": selectedSubProcess.value.isNotEmpty
          ? selectedSubProcess.value
          : 'DEBUG_SUBPROCESS',
      "departmentId": selectedDepartment.value.isNotEmpty
          ? selectedDepartment.value
          : 'DEBUG_DEPT',
      "priorityId": selectedPriority.value.isNotEmpty
          ? selectedPriority.value
          : 'DEBUG_PRIORITY',
      "severityId": selectedSeverity.value.isNotEmpty
          ? selectedSeverity.value
          : 'DEBUG_SEVERITY',
      "problemTypeId": "",
      "remarks": "debug upload test",
      if (bookingRequestData.value != null) ...bookingRequestData.value!,
    };

    final filesMeta = [
      {
        "id": uniqueId,
        "name": filename,
        "size": size,
        "type": mime,
        "lastModified": lastModified,
        "documentType": "SUPPORT_TICKET",
        "documentNumber": documentNumber,
        "description": "Support ticket attachment",
        "uniqueId": uniqueId,
      },
    ];

    final fields = <String, String>{
      'data': jsonEncode(data),
      'filesMeta': jsonEncode(filesMeta),
    };

    final files = [
      MultipartFilePath(
        field: 'files',
        path: imageFile.path,
        filename: filename,
        contentType: _toMediaType(mime),
      ),
    ];

    log('=== DEBUG UPLOAD START ===');
    log('URI: $uri');
    log('data field: ${fields["data"]}');
    log('filesMeta field: ${fields["filesMeta"]}');
    log('file path: ${imageFile.path}');
    log('file name: $filename');
    log('file mime: $mime');
    log('file size: $size bytes');

    try {
      final response = await _apiService.postMultipartFromPaths(
        uri,
        fields: fields,
        files: files,
      );
      log('=== DEBUG UPLOAD RESPONSE ===');
      log(jsonEncode(response));
    } catch (e) {
      log('=== DEBUG UPLOAD ERROR ===');
      log(e.toString());
    }
  }

  Future<void> deleteTicket(String id) async {
    try {
      final uri = Endpoints.deleteTicket();
      final body = {
        "ids": [id],
      };

      final response = await _apiService.deleteJson(uri, body);

      if (response != null && response['status'] == 'success') {
        showCommonDialog(
          title: "success".tr,
          message: response['message'] ?? "ticket_deleted_success".tr,
          isError: false,
        );
        fetchTickets(); // Refresh list
      } else {
        showCommonDialog(
          title: "error".tr,
          message: response['message'] ?? "ticket_delete_failed".tr,
          isError: true,
        );
      }
    } catch (e) {
      log("Error deleting ticket: $e");
      showCommonDialog(
        title: "error".tr,
        message: "ticket_delete_failed".tr,
        isError: true,
      );
    }
  }
}
