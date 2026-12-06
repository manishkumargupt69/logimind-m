import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/features/orderManagement/cnManagement/models/additional_service_entry.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import '../cn_form_utils.dart';

mixin CnExecutionPlanMixin on GetxController {
  // Abstract requirements satisfied by CnBasicInfoMixin & CnFormController when mixed together.
  RxList<AdditionalServiceEntry> get additionalServices;
  RxList<String> get selectedSubServices;
  RxnString get service;
  RxnString get selectedServiceId;
  RxnString get selectedBookingId;
  RxnString get booking;
  Rxn<Map<String, dynamic>> get serviceNetworkResponse;
  RxnString get consignor;
  RxnString get consignee;
  List<Map<String, dynamic>> get originalBookingJobs;
  RxBool get dropByConsignor;
  RxBool get consigneePickup;
  List<Map<String, dynamic>> buildBookingJobsFromServiceNetwork(
    Map<String, dynamic> networkData,
    String consignorName,
    String consigneeName,
  );

  final userAddedExecutionJobs = <Map<String, dynamic>>[].obs;
  final executionPlanRows = <Map<String, dynamic>>[].obs;
  final selectedExecutionRowIndex = RxnInt();
  final jobNameController = TextEditingController();
  final jobInstructionController = TextEditingController();
  final jobDescriptionController = TextEditingController();
  final jobSequenceController = TextEditingController(text: '1');

  // Called from main controller's onInit.
  void initExecutionPlanListeners() {
    ever<List<AdditionalServiceEntry>>(
      additionalServices,
      (_) => rebuildExecutionPlanRows(),
    );
    ever<Map<String, dynamic>?>(
      serviceNetworkResponse,
      (_) => rebuildExecutionPlanRows(),
    );
    ever<List<String>>(
      selectedSubServices,
      (_) => rebuildExecutionPlanRows(),
    );
    ever<bool>(
      dropByConsignor,
      (_) => rebuildExecutionPlanRows(),
    );
    ever<bool>(
      consigneePickup,
      (_) => rebuildExecutionPlanRows(),
    );
  }

  bool get hasBasicInfoForExecutionPlan {
    final serviceSelected =
        (selectedServiceId.value ?? '').trim().isNotEmpty ||
        (service.value ?? '').trim().isNotEmpty;
    final bookingSelected =
        (selectedBookingId.value ?? '').trim().isNotEmpty ||
        (booking.value ?? '').trim().isNotEmpty;
    final hasAnySubService =
        selectedSubServices.isNotEmpty || additionalServices.isNotEmpty;
    final hasAnyRows =
        executionPlanRows.isNotEmpty ||
        userAddedExecutionJobs.isNotEmpty ||
        originalBookingJobs.isNotEmpty;
    return bookingSelected || serviceSelected || hasAnySubService || hasAnyRows;
  }

  int get totalExecutionServices {
    final names = executionPlanRows
        .map((r) => r['serviceName']?.toString().trim() ?? '')
        .where((s) => s.isNotEmpty)
        .toSet();
    if (names.isNotEmpty) return names.length;
    if (service.value != null && service.value!.trim().isNotEmpty) return 1;
    return additionalServices.length;
  }

  int get totalExecutionJobs => executionPlanRows.length;

  int get totalExecutionTasks {
    int count = 0;
    for (final r in executionPlanRows) {
      final tasks = r['bookingTask'];
      if (tasks is List) {
        count += tasks.length;
      }
    }
    return count;
  }

  bool get isFtlSelected {
    if (selectedSubServices.any((s) => s.toUpperCase().contains('FTL'))) {
      return true;
    }
    if (additionalServices.any((e) => e.subServiceName.toUpperCase().contains('FTL'))) {
      return true;
    }
    final netSub = serviceNetworkResponse.value?['subServiceType']?['name']?.toString() ?? '';
    if (netSub.toUpperCase().contains('FTL')) {
      return true;
    }
    if (originalBookingJobs.any((j) => (j['subServiceName']?.toString() ?? '').toUpperCase().contains('FTL'))) {
      return true;
    }
    return false;
  }

  bool isPickupJob(Map<String, dynamic> job) {
    final leg = job['legBehavior']?.toString().toLowerCase().trim() ?? '';
    if (leg.contains('pickup') && leg.contains('delivery')) return false;
    if (leg == 'pickup') return true;

    final jName = (job['jobName'] is Map
            ? (job['jobName'] as Map)['nameCode']?.toString()
            : job['jobName']?.toString()) ??
        '';
    final lowerName = jName.toLowerCase().trim();
    if (lowerName.contains('pickup') && lowerName.contains('delivery')) return false;
    if (lowerName.startsWith('pickup') || lowerName.contains('(job007)')) return true;

    final jNameMap = job['jobNameMap'] ?? (job['jobName'] is Map ? job['jobName'] : null);
    if (jNameMap is Map) {
      if (jNameMap['pickup'] == true && jNameMap['delivery'] == true) return false;
      if (jNameMap['pickup'] == true) return true;
    }

    return false;
  }

  bool isDeliveryJob(Map<String, dynamic> job) {
    final leg = job['legBehavior']?.toString().toLowerCase().trim() ?? '';
    if (leg.contains('pickup') && leg.contains('delivery')) return false;
    if (leg == 'delivery') return true;

    final jName = (job['jobName'] is Map
            ? (job['jobName'] as Map)['nameCode']?.toString()
            : job['jobName']?.toString()) ??
        '';
    final lowerName = jName.toLowerCase().trim();
    if (lowerName.contains('pickup') && lowerName.contains('delivery')) return false;
    if (lowerName.startsWith('delivery') || lowerName.contains('(job006)')) return true;

    final jNameMap = job['jobNameMap'] ?? (job['jobName'] is Map ? job['jobName'] : null);
    if (jNameMap is Map) {
      if (jNameMap['pickup'] == true && jNameMap['delivery'] == true) return false;
      if (jNameMap['delivery'] == true) return true;
    }

    return false;
  }

  void rebuildExecutionPlanRows() {
    final rows = <Map<String, dynamic>>[];
    final isFtl = isFtlSelected;
    final shouldSkipPickup = !isFtl && dropByConsignor.value;
    final shouldSkipDelivery = !isFtl && consigneePickup.value;

    if (serviceNetworkResponse.value != null) {
      final networkJobs = buildBookingJobsFromServiceNetwork(
        serviceNetworkResponse.value!,
        consignor.value ?? '',
        consignee.value ?? '',
      );
      for (final job in networkJobs) {
        if (shouldSkipPickup && isPickupJob(job)) continue;
        if (shouldSkipDelivery && isDeliveryJob(job)) continue;
        rows.add(Map<String, dynamic>.from(job));
      }
    } else if (originalBookingJobs.isNotEmpty) {
      for (final job in originalBookingJobs) {
        if (shouldSkipPickup && isPickupJob(job)) continue;
        if (shouldSkipDelivery && isDeliveryJob(job)) continue;
        rows.add(Map<String, dynamic>.from(job));
      }

      if (!isFtl && !shouldSkipPickup && !rows.any(isPickupJob)) {
        Map<String, dynamic>? pickupTemplate;
        String pServiceName = service.value ?? '';
        String pSubServiceName = selectedSubServices.isNotEmpty ? selectedSubServices.first : '';
        for (final entry in additionalServices) {
          for (final j in entry.jobs) {
            if (isPickupJob(j)) {
              pickupTemplate = j;
              pServiceName = entry.serviceName;
              pSubServiceName = entry.subServiceName;
              break;
            }
          }
          if (pickupTemplate != null) break;
        }

        final pickupJob = {
          'serviceName': pServiceName.isNotEmpty ? pServiceName : 'Transportation',
          'subServiceName': pSubServiceName.isNotEmpty ? pSubServiceName : 'PTL Transportation',
          'jobName': pickupTemplate?['jobName']?.toString() ?? 'Pickup (JOB007)',
          'legBehavior': 'Pickup',
          'jobType': 'TRANSPORT',
          'jobLocation': 'Delivery',
          'from': consignor.value ?? '',
          'to': '',
          'mode': 'Road',
          'distance': 0,
          'transitTime': 0,
          'mandatory': true,
          'status': 'Due',
          'bookingTask': pickupTemplate?['bookingTask'] ?? pickupTemplate?['TaskMaster'] ?? [],
        };

        final firstLinehaulIdx = rows.indexWhere((r) {
          final leg = r['legBehavior']?.toString().toLowerCase().trim() ?? '';
          final jn = r['jobName']?.toString().toLowerCase().trim() ?? '';
          return leg == 'linehaul' || jn.startsWith('linehaul');
        });
        if (firstLinehaulIdx >= 0) {
          rows.insert(firstLinehaulIdx, pickupJob);
        } else {
          final takeoverIdx = rows.indexWhere((r) => (r['jobName']?.toString().toLowerCase().contains('takeover') == true));
          if (takeoverIdx >= 0) {
            rows.insert(takeoverIdx + 1, pickupJob);
          } else {
            rows.insert(0, pickupJob);
          }
        }
      }

      if (!isFtl && !shouldSkipDelivery && !rows.any(isDeliveryJob)) {
        Map<String, dynamic>? deliveryTemplate;
        String dServiceName = service.value ?? '';
        String dSubServiceName = selectedSubServices.isNotEmpty ? selectedSubServices.first : '';
        for (final entry in additionalServices) {
          for (final j in entry.jobs) {
            if (isDeliveryJob(j)) {
              deliveryTemplate = j;
              dServiceName = entry.serviceName;
              dSubServiceName = entry.subServiceName;
              break;
            }
          }
          if (deliveryTemplate != null) break;
        }

        final deliveryJob = {
          'serviceName': dServiceName.isNotEmpty ? dServiceName : 'Transportation',
          'subServiceName': dSubServiceName.isNotEmpty ? dSubServiceName : 'PTL Transportation',
          'jobName': deliveryTemplate?['jobName']?.toString() ?? 'Delivery (JOB006)',
          'legBehavior': 'Delivery',
          'jobType': 'TRANSPORT',
          'jobLocation': 'Pickup',
          'from': '',
          'to': consignee.value ?? '',
          'mode': 'Road',
          'distance': 0,
          'transitTime': 0,
          'mandatory': false,
          'status': 'Not_Due',
          'bookingTask': deliveryTemplate?['bookingTask'] ?? deliveryTemplate?['TaskMaster'] ?? [],
        };

        final lastLinehaulIdx = rows.lastIndexWhere((r) {
          final leg = r['legBehavior']?.toString().toLowerCase().trim() ?? '';
          final jn = r['jobName']?.toString().toLowerCase().trim() ?? '';
          return leg == 'linehaul' || jn.startsWith('linehaul');
        });
        if (lastLinehaulIdx >= 0) {
          rows.insert(lastLinehaulIdx + 1, deliveryJob);
        } else {
          final podIdx = rows.indexWhere((r) => (r['jobName']?.toString().toLowerCase().contains('pod') == true));
          if (podIdx >= 0) {
            rows.insert(podIdx, deliveryJob);
          } else {
            rows.add(deliveryJob);
          }
        }
      }
    } else {
      for (final entry in additionalServices) {
        if (entry.jobs.isEmpty) {
          rows.add({
            'serviceName': entry.serviceName,
            'subServiceName': entry.subServiceName,
            'jobName': '',
            'jobType': '',
            'legBehavior': '',
            'jobLocation': '',
            'descriptions': '',
            'from': '',
            'to': '',
            'mode': '',
            'distance': 0,
            'transitTime': 0,
            'sequence': rows.length + 1,
            'mandatory': false,
            'status': rows.isEmpty ? 'Due' : 'Not_Due',
            'isUserAdded': false,
            'isBaseOnly': true,
            'bookingTask': [],
          });
        } else {
          for (final job in entry.jobs) {
            if (shouldSkipPickup && isPickupJob(job)) continue;
            if (shouldSkipDelivery && isDeliveryJob(job)) continue;
            rows.add({
              'serviceName': entry.serviceName,
              'subServiceName': entry.subServiceName,
              'jobName': job['jobName']?.toString() ?? '',
              'jobType': normaliseJobType(job['jobType']?.toString()),
              'legBehavior': job['legBehavior']?.toString() ?? '',
              'jobLocation': job['jobLocation']?.toString() ?? '',
              'descriptions': job['descriptions']?.toString() ?? '',
              'from': (job['from']?.toString().isNotEmpty == true)
                  ? job['from'].toString()
                  : (consignor.value ?? ''),
              'to': (job['to']?.toString().isNotEmpty == true)
                  ? job['to'].toString()
                  : (consignee.value ?? ''),
              'mode': (job['mode']?.toString().isNotEmpty == true)
                  ? job['mode'].toString()
                  : 'Road',
              'distance': job['distance'] ?? 0,
              'transitTime': job['transitTime'] ?? 0,
              'sequence': job['sequence'] ?? (rows.length + 1),
              'mandatory': job['mandatory'] ?? false,
              'status': (job['sequence'] ?? (rows.length + 1)) == 1 ? 'Due' : 'Not_Due',
              'isUserAdded': false,
              'bookingTask': job['bookingTask'] is List
                  ? job['bookingTask']
                  : (job['TaskMaster'] is List ? job['TaskMaster'] : []),
            });
          }
        }
      }
    }

    // Add user-added jobs if any
    for (final uJob in userAddedExecutionJobs) {
      rows.add(Map<String, dynamic>.from(uJob));
    }

    // Normalize sequences and default statuses
    for (int i = 0; i < rows.length; i++) {
      rows[i]['sequence'] = i + 1;
      final st = rows[i]['status']?.toString();
      if (st == null || st.isEmpty || st == 'Pending') {
        rows[i]['status'] = (i == 0) ? 'Due' : 'Not_Due';
      }
    }

    executionPlanRows.assignAll(rows);
    if (selectedExecutionRowIndex.value != null &&
        (selectedExecutionRowIndex.value! < 0 ||
            selectedExecutionRowIndex.value! >= executionPlanRows.length)) {
      selectedExecutionRowIndex.value = null;
    }
    update();
  }

  void selectExecutionRow(int? index) {
    if (index == null) {
      selectedExecutionRowIndex.value = null;
    } else if (index >= 0 && index < executionPlanRows.length) {
      selectedExecutionRowIndex.value = index;
    }
    update();
  }

  int _nextExecutionSequence() {
    int maxSeq = 0;
    for (final r in executionPlanRows) {
      final v = r['sequence'];
      final n = v is num ? v.toInt() : int.tryParse(v?.toString() ?? '') ?? 0;
      if (n > maxSeq) maxSeq = n;
    }
    return maxSeq + 1;
  }

  void prepareAddJobFormFromSelection() {
    jobNameController.clear();
    jobInstructionController.clear();
    jobDescriptionController.clear();
    jobSequenceController.text = _nextExecutionSequence().toString();
    update();
  }

  void addExecutionJobFromForm() {
    final idx = selectedExecutionRowIndex.value;
    if (idx == null || idx < 0 || idx >= executionPlanRows.length) {
      SnackbarHelper.showWarning('Select a row first', title: 'Error');
      return;
    }
    final base = executionPlanRows[idx];
    final name = jobNameController.text.trim();
    if (name.isEmpty) {
      SnackbarHelper.showWarning('Job Name is required', title: 'Error');
      return;
    }
    final seq =
        int.tryParse(jobSequenceController.text.trim()) ??
        _nextExecutionSequence();
    userAddedExecutionJobs.add({
      'serviceName': (base['serviceName'] ?? '').toString(),
      'subServiceName': (base['subServiceName'] ?? '').toString(),
      'jobName': name,
      'jobType': normaliseJobType(base['jobType']?.toString()),
      'legBehavior': (base['legBehavior'] ?? '').toString(),
      'jobLocation': (base['jobLocation'] ?? '').toString(),
      'from': (base['from'] ?? '').toString(),
      'to': (base['to'] ?? '').toString(),
      'mode': (base['mode'] ?? 'Road').toString(),
      'distance': 0,
      'transitTime': 0,
      'instruction': jobInstructionController.text.trim(),
      'descriptions': jobDescriptionController.text.trim(),
      'sequence': seq,
      'mandatory': false,
      'status': 'Not_Due',
      'isUserAdded': true,
      'bookingTask': [],
    });
    rebuildExecutionPlanRows();
    update();
  }

  void reorderExecutionPlanRows(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= executionPlanRows.length) return;
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    if (newIndex < 0 || newIndex >= executionPlanRows.length) return;

    final item = executionPlanRows.removeAt(oldIndex);
    executionPlanRows.insert(newIndex, item);

    // Update sequence numbers and default statuses
    for (int i = 0; i < executionPlanRows.length; i++) {
      executionPlanRows[i]['sequence'] = i + 1;
      final st = executionPlanRows[i]['status']?.toString();
      if (st == null || st.isEmpty || st == 'Pending' || st == 'Due' || st == 'Not_Due') {
        executionPlanRows[i]['status'] = (i == 0) ? 'Due' : 'Not_Due';
      }
    }

    // Keep backing list in sync so payload saves in this exact order
    originalBookingJobs.clear();
    for (final r in executionPlanRows) {
      originalBookingJobs.add(Map<String, dynamic>.from(r));
    }

    // Update selected index if selected row moved
    if (selectedExecutionRowIndex.value != null) {
      if (selectedExecutionRowIndex.value == oldIndex) {
        selectedExecutionRowIndex.value = newIndex;
      } else if (oldIndex < selectedExecutionRowIndex.value! && newIndex >= selectedExecutionRowIndex.value!) {
        selectedExecutionRowIndex.value = selectedExecutionRowIndex.value! - 1;
      } else if (oldIndex > selectedExecutionRowIndex.value! && newIndex <= selectedExecutionRowIndex.value!) {
        selectedExecutionRowIndex.value = selectedExecutionRowIndex.value! + 1;
      }
    }

    executionPlanRows.refresh();
    update();
  }

  void removeExecutionJob(int index) {
    if (index < 0 || index >= executionPlanRows.length) return;
    final row = executionPlanRows[index];
    userAddedExecutionJobs.remove(row);
    executionPlanRows.removeAt(index);

    // Update sequence numbers and default statuses
    for (int i = 0; i < executionPlanRows.length; i++) {
      executionPlanRows[i]['sequence'] = i + 1;
      final st = executionPlanRows[i]['status']?.toString();
      if (st == null || st.isEmpty || st == 'Pending' || st == 'Due' || st == 'Not_Due') {
        executionPlanRows[i]['status'] = (i == 0) ? 'Due' : 'Not_Due';
      }
    }

    // Keep backing list in sync so payload saves in this exact order
    originalBookingJobs.clear();
    for (final r in executionPlanRows) {
      originalBookingJobs.add(Map<String, dynamic>.from(r));
    }

    // Update selected index if selected row was deleted
    if (selectedExecutionRowIndex.value != null) {
      if (selectedExecutionRowIndex.value == index) {
        selectedExecutionRowIndex.value = null;
      } else if (selectedExecutionRowIndex.value! > index) {
        selectedExecutionRowIndex.value = selectedExecutionRowIndex.value! - 1;
      }
    }

    executionPlanRows.refresh();
    update();
  }

  void _legacyRemoveExecutionJob(int index) {
    if (index < 0 || index >= executionPlanRows.length) return;
    final row = executionPlanRows[index];
    if (row['isUserAdded'] != true) return;
    userAddedExecutionJobs.remove(row);
    rebuildExecutionPlanRows();
    update();
  }

  void removeAdditionalServiceJob(int index, String jobId) {
    if (index < 0 || index >= additionalServices.length) return;
    final entry = additionalServices[index];
    entry.jobs.removeWhere((m) => (m['id'] ?? '') == jobId);
    additionalServices.refresh();
    update();
  }

  ApiService get _executionApiService {
    try {
      return Get.find<ApiService>();
    } catch (_) {
      return ApiService();
    }
  }

  Future<List<Map<String, dynamic>>> fetchAvailableJobsForAdd() async {
    try {
      final uri = Endpoints.searchJob();
      final body = {
        "page": 1,
        "limit": 500,
        "sortBy": "jobName.nameCode",
        "sortOrder": "asc",
        "include": {
          "jobName": true,
          "service": true,
          "subService": true,
          "TaskMaster": true,
        },
        "filters": {
          "jobName": {
            "delivery": false,
            "pickupAndDelivery": false,
            "pickup": false,
          },
        },
      };
      final res = await _executionApiService.postJson(uri, body);
      if (res is Map && res['data'] is Map && res['data']['data'] is List) {
        return List<Map<String, dynamic>>.from(
          (res['data']['data'] as List).whereType<Map<String, dynamic>>(),
        );
      }
    } catch (e) {
      debugPrint('fetchAvailableJobsForAdd error: $e');
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> fetchLocationsForGeoType(String geoType) async {
    try {
      Uri uri;
      Map<String, dynamic> body;
      switch (geoType) {
        case 'City':
          uri = Endpoints.searchCity();
          body = {"sortBy": "name", "sortOrder": "asc", "filters": {}};
          break;
        case 'State':
          uri = Endpoints.searchState();
          body = {"sortBy": "nameCode", "sortOrder": "asc", "filters": {}};
          break;
        case 'Country':
          uri = Endpoints.searchCountry();
          body = {"sortBy": "nameCode", "sortOrder": "asc", "filters": {}};
          break;
        case 'ShipPoint':
          uri = Endpoints.searchShipPoint();
          body = {"filters": {}};
          break;
        default:
          return [];
      }
      final res = await _executionApiService.postJson(uri, body);
      if (res is Map && res['data'] is Map && res['data']['data'] is List) {
        final list = res['data']['data'] as List;
        final result = <Map<String, dynamic>>[];
        for (final item in list) {
          if (item is Map) {
            final id = item['id']?.toString() ?? '';
            String name = '';
            if (geoType == 'City') {
              final cName = (item['name'] ?? '').toString();
              final cCode = (item['cityCode'] ?? '').toString();
              name = cCode.isNotEmpty ? '$cName ($cCode)' : cName;
            } else if (geoType == 'ShipPoint') {
              name = (item['nameCode'] ?? item['name'] ?? item['locationName'] ?? '').toString();
            } else {
              name = (item['nameCode'] ?? item['name'] ?? '').toString();
            }
            if (name.trim().isNotEmpty) {
              result.add({
                'id': id,
                'name': name.trim(),
                'cleanName': (item['name'] ?? name).toString().trim(),
                'raw': item,
              });
            }
          }
        }
        return result;
      }
    } catch (e) {
      debugPrint('fetchLocationsForGeoType error: $e');
    }
    return [];
  }

  void insertExecutionJobAfter({
    required int afterLineIndex,
    required Map<String, dynamic> selectedJob,
    required bool isLinehaul,
    required bool mandatory,
    String? geoType,
    String? locationName,
    double? km,
    double? transitTime,
    double? nextLegKm,
    double? nextLegTransitTime,
  }) {
    final jobNameObj = selectedJob['jobName'] is Map ? selectedJob['jobName'] as Map : null;
    final serviceObj = selectedJob['service'] is Map ? selectedJob['service'] as Map : null;
    final subServiceObj = selectedJob['subService'] is Map ? selectedJob['subService'] as Map : null;
    final tasks = selectedJob['TaskMaster'] is List
        ? selectedJob['TaskMaster'] as List
        : (selectedJob['bookingTask'] is List ? selectedJob['bookingTask'] as List : []);

    final jobName = (jobNameObj?['nameCode'] ?? jobNameObj?['jobCode'] ?? selectedJob['descriptions'] ?? 'Job').toString().trim();
    
    String serviceName = (serviceObj?['nameCode'] ?? serviceObj?['name'] ?? '').toString().trim();
    String subServiceName = (subServiceObj?['name'] ?? '').toString().trim();

    if (afterLineIndex >= 0 && afterLineIndex < executionPlanRows.length) {
      if (serviceName.isEmpty) {
        serviceName = (executionPlanRows[afterLineIndex]['serviceName'] ?? '').toString();
      }
      if (subServiceName.isEmpty) {
        subServiceName = (executionPlanRows[afterLineIndex]['subServiceName'] ?? '').toString();
      }
    }

    String from = '';
    String to = '';
    double distance = 0;
    double transit = 0;

    if (isLinehaul) {
      if (afterLineIndex >= 0 && afterLineIndex < executionPlanRows.length) {
        final prevTo = (executionPlanRows[afterLineIndex]['to'] ?? '').toString();
        final prevFrom = (executionPlanRows[afterLineIndex]['from'] ?? '').toString();
        from = prevTo.isNotEmpty ? prevTo : prevFrom;
      }
      to = (locationName ?? '').trim();
      distance = km ?? 0;
      transit = transitTime ?? 0;
    }

    final newRow = <String, dynamic>{
      'serviceName': serviceName,
      'subServiceName': subServiceName,
      'jobName': jobName,
      'jobType': isLinehaul ? 'TRANSPORT' : normaliseJobType(selectedJob['jobType']?.toString()),
      'legBehavior': isLinehaul ? 'Linehaul' : (selectedJob['legBehavior']?.toString() ?? ''),
      'jobLocation': selectedJob['jobLocation']?.toString() ?? (isLinehaul ? 'Linehaul' : ''),
      'descriptions': selectedJob['descriptions']?.toString() ?? '',
      'from': from,
      'to': to,
      'mode': isLinehaul ? 'Road' : (selectedJob['mode']?.toString() ?? ''),
      'distance': distance,
      'transitTime': transit,
      'mandatory': mandatory,
      'status': 'Not_Due',
      'isUserAdded': true,
      'bookingTask': tasks,
      'serviceId': selectedJob['serviceId'] ?? serviceObj?['id'],
      'subServiceId': selectedJob['subServiceId'] ?? subServiceObj?['id'],
      'jobId': selectedJob['id'],
      'jobNameId': selectedJob['jobNameId'] ?? jobNameObj?['id'],
    };

    int insertIndex = afterLineIndex + 1;
    if (insertIndex < 0) insertIndex = 0;
    if (insertIndex > executionPlanRows.length) insertIndex = executionPlanRows.length;

    executionPlanRows.insert(insertIndex, newRow);

    // If linehaul and subsequent row exists, update its from and distance/transit
    if (isLinehaul && insertIndex + 1 < executionPlanRows.length) {
      final nextRow = executionPlanRows[insertIndex + 1];
      if (to.isNotEmpty) {
        nextRow['from'] = to;
      }
      if (nextLegKm != null && nextLegKm > 0) {
        nextRow['distance'] = nextLegKm;
      }
      if (nextLegTransitTime != null && nextLegTransitTime > 0) {
        nextRow['transitTime'] = nextLegTransitTime;
      }
    }

    // Recalculate sequence numbers & statuses
    for (int i = 0; i < executionPlanRows.length; i++) {
      executionPlanRows[i]['sequence'] = i + 1;
      final st = executionPlanRows[i]['status']?.toString();
      if (st == null || st.isEmpty || st == 'Pending' || st == 'Due' || st == 'Not_Due') {
        executionPlanRows[i]['status'] = (i == 0) ? 'Due' : 'Not_Due';
      }
    }

    // Keep backing list in sync
    originalBookingJobs.clear();
    for (final r in executionPlanRows) {
      originalBookingJobs.add(Map<String, dynamic>.from(r));
    }

    executionPlanRows.refresh();
    update();
  }

  Future<void> pickAdditionalServiceDate(
    int index,
    Rxn<DateTime> target,
    BuildContext context,
  ) async {
    if (index < 0 || index >= additionalServices.length) return;
    final initial = target.value ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      target.value = picked;
      additionalServices.refresh();
      update();
    }
  }
}
