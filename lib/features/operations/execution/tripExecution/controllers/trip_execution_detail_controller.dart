import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/utils/local_storage/storage_helper.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import '../models/trip_execution_detail_model.dart';
import '../repositories/trip_execution_detail_repository.dart';

class TripExecutionDetailController extends GetxController {
  late final TripExecutionDetailRepository _repository;

  final String tripId;
  final RxString tripNumber = ''.obs;
  final RxBool isLoading = false.obs;
  final RxBool isSavingEvent = false.obs;
  final Rxn<TripExecutionDetail> tripDetail = Rxn<TripExecutionDetail>();
  final RxList<TripRouteSegmentItem> routeSegments = <TripRouteSegmentItem>[].obs;
  final RxInt selectedSegmentIndex = 0.obs;
  final RxBool isGhuWise = false.obs;
  final RxString ghuFilterTab = 'ALL'.obs; // 'ALL', 'PENDING', 'SCANNED'

  // Selection & Scan State for GHU Wise mode
  final RxSet<String> selectedPendingGhuKeys = <String>{}.obs;
  final RxSet<String> selectedScannedGhuKeys = <String>{}.obs;
  final RxSet<String> scannedGhuNumbers = <String>{}.obs;
  final RxSet<String> unscannedGhuNumbers = <String>{}.obs;

  void clearScanSession() {
    scannedGhuNumbers.clear();
    unscannedGhuNumbers.clear();
    selectedPendingGhuKeys.clear();
    selectedScannedGhuKeys.clear();
  }

  bool isGhuScanned(TripGhuExecutionItem item) {
    if (unscannedGhuNumbers.contains(item.uniqueKey)) return false;
    if (scannedGhuNumbers.contains(item.uniqueKey)) return true;
    return item.isCompleted;
  }

  void togglePendingSelection(String key) {
    if (selectedPendingGhuKeys.contains(key)) {
      selectedPendingGhuKeys.remove(key);
    } else {
      selectedPendingGhuKeys.add(key);
    }
  }

  void toggleAllPendingSelection(List<TripGhuExecutionItem> pendingList) {
    final allKeys = pendingList.map((e) => e.uniqueKey).toSet();
    if (selectedPendingGhuKeys.containsAll(allKeys) && allKeys.isNotEmpty) {
      selectedPendingGhuKeys.removeAll(allKeys);
    } else {
      selectedPendingGhuKeys.addAll(allKeys);
    }
  }

  void toggleScannedSelection(String key) {
    if (selectedScannedGhuKeys.contains(key)) {
      selectedScannedGhuKeys.remove(key);
    } else {
      selectedScannedGhuKeys.add(key);
    }
  }

  void toggleAllScannedSelection(List<TripGhuExecutionItem> scannedList) {
    final allKeys = scannedList.map((e) => e.uniqueKey).toSet();
    if (selectedScannedGhuKeys.containsAll(allKeys) && allKeys.isNotEmpty) {
      selectedScannedGhuKeys.removeAll(allKeys);
    } else {
      selectedScannedGhuKeys.addAll(allKeys);
    }
  }

  void scanSelectedGhus() {
    if (selectedPendingGhuKeys.isEmpty) {
      SnackbarHelper.showWarning(
        'Please select at least one GHU item to scan.',
        title: 'No Items Selected',
      );
      return;
    }
    final count = selectedPendingGhuKeys.length;
    for (final key in selectedPendingGhuKeys) {
      scannedGhuNumbers.add(key);
      unscannedGhuNumbers.remove(key);
    }
    selectedPendingGhuKeys.clear();
    SnackbarHelper.showSuccess(
      '$count GHU(s) successfully scanned.',
      title: 'Scan Completed',
    );
  }

  void undoSelectedGhus([List<TripGhuExecutionItem>? currentScannedList]) {
    final uncompletedKeys = currentScannedList
        ?.where((g) => !g.isCompleted)
        .map((g) => g.uniqueKey)
        .toSet();

    final keysToUndo = selectedScannedGhuKeys.where((k) {
      if (uncompletedKeys != null) return uncompletedKeys.contains(k);
      return true;
    }).toList();

    if (keysToUndo.isEmpty) {
      SnackbarHelper.showWarning(
        'Please select at least one unloaded scanned GHU to undo.',
        title: 'No Items Selected',
      );
      return;
    }

    final count = keysToUndo.length;
    for (final key in keysToUndo) {
      unscannedGhuNumbers.add(key);
      scannedGhuNumbers.remove(key);
      selectedScannedGhuKeys.remove(key);
    }
    SnackbarHelper.showWarning(
      'Scan undone for $count item(s). Moved back to Pending.',
      title: 'Scan Undone',
    );
  }

  void undoSingleGhu(TripGhuExecutionItem item) {
    if (item.isCompleted) return;
    unscannedGhuNumbers.add(item.uniqueKey);
    scannedGhuNumbers.remove(item.uniqueKey);
    selectedScannedGhuKeys.remove(item.uniqueKey);
    SnackbarHelper.showWarning(
      'Scan undone for ${item.displayGhuNumber}. Moved back to Pending.',
      title: 'Scan Undone',
    );
  }

  bool scanByBarcode(String barcode) {
    final cleaned = barcode.trim().toLowerCase();
    if (cleaned.isEmpty) return false;

    final seg = currentSegment;
    if (seg == null) return false;

    // Find in pending GHUs
    final pendingItems = seg.ghuItems.where((g) => !isGhuScanned(g)).toList();
    TripGhuExecutionItem? match;
    for (final item in pendingItems) {
      bool isMatch = item.ghuNumber.trim().toLowerCase() == cleaned ||
          item.displayGhuNumber.trim().toLowerCase() == cleaned ||
          item.cnNumber.trim().toLowerCase() == cleaned ||
          item.ghu.id.trim().toLowerCase() == cleaned;

      if (!isMatch && item.ghu.rawData is Map) {
        final raw = item.ghu.rawData as Map;
        final rawSerials = raw['labelSerials'] is List ? raw['labelSerials'] as List : null;
        if (rawSerials != null) {
          isMatch = rawSerials.any((s) => s.toString().trim().toLowerCase() == cleaned);
        }
      }

      if (!isMatch && item.consignment.rawData is Map) {
        final raw = item.consignment.rawData as Map;
        final ghuDetails = raw['ghuDetails'];
        if (ghuDetails is List) {
          for (final g in ghuDetails) {
            if (g is Map) {
              final rawSerials = g['labelSerials'] is List ? g['labelSerials'] as List : null;
              if (rawSerials != null &&
                  rawSerials.any((s) => s.toString().trim().toLowerCase() == cleaned)) {
                isMatch = true;
                break;
              }
            }
          }
        }
      }

      if (isMatch) {
        match = item;
        break;
      }
    }

    if (match != null) {
      scannedGhuNumbers.add(match.uniqueKey);
      unscannedGhuNumbers.remove(match.uniqueKey);
      selectedPendingGhuKeys.remove(match.uniqueKey);
      SnackbarHelper.showSuccess(
        '${match.displayGhuNumber} scanned and verified!',
        title: 'GHU Scanned',
      );
      return true;
    } else {
      SnackbarHelper.showError(
        'No matching pending GHU found for "$barcode".',
        title: 'Barcode Not Found',
      );
      return false;
    }
  }

  void toggleViewMode([TripRouteSegmentItem? segment]) {
    final seg = segment ?? currentSegment;
    if (!isGhuWise.value) {
      if (seg == null || !seg.hasArrived) {
        SnackbarHelper.showWarning(
          'Please complete ARRIVE first before using GHU mode.',
          title: 'Warning',
        );
        return;
      }
      isGhuWise.value = true;
    } else {
      isGhuWise.value = false;
    }
  }

  void setGhuFilterTab(String tab) {
    ghuFilterTab.value = tab;
  }

  TripExecutionDetailController({
    required this.tripId,
    String? initialTripNumber,
    TripExecutionDetailRepository? repository,
  }) {
    _repository = repository ??
        (Get.isRegistered<TripExecutionDetailRepository>()
            ? Get.find<TripExecutionDetailRepository>()
            : TripExecutionDetailRepository());

    if (initialTripNumber != null && initialTripNumber.isNotEmpty) {
      tripNumber.value = initialTripNumber;
    }
  }

  TripRouteSegmentItem? get currentSegment {
    if (routeSegments.isEmpty) return null;
    if (selectedSegmentIndex.value < 0 || selectedSegmentIndex.value >= routeSegments.length) {
      return routeSegments.first;
    }
    return routeSegments[selectedSegmentIndex.value];
  }

  final RxSet<String> knownBranchNames = <String>{}.obs;
  final RxSet<String> knownBranchIds = <String>{}.obs;

  @override
  void onInit() {
    super.onInit();
    _loadKnownBranches();
    fetchTripDetails();
  }

  Future<void> _loadKnownBranches() async {
    try {
      final selectedBranch = await StorageHelper.getSelectedBranch();
      if (selectedBranch != null && selectedBranch.trim().isNotEmpty) {
        knownBranchNames.add(selectedBranch.trim().toLowerCase());
      }
      final selectedBranchId = await StorageHelper.getSelectedBranchId();
      if (selectedBranchId != null && selectedBranchId.trim().isNotEmpty) {
        knownBranchIds.add(selectedBranchId.trim());
      }

      final userData = await StorageHelper.getUserData();
      if (userData != null && userData.userCompany != null) {
        for (final uc in userData.userCompany!) {
          if (uc.userBranch != null) {
            for (final ub in uc.userBranch!) {
              if (ub.branch != null) {
                final bName = ub.branch!.branchName?.trim().toLowerCase();
                if (bName != null && bName.isNotEmpty) {
                  knownBranchNames.add(bName);
                }
                final bCode = ub.branch!.branchCode?.trim().toLowerCase();
                if (bCode != null && bCode.isNotEmpty) {
                  knownBranchNames.add(bCode);
                }
                final bId = ub.branch!.id?.trim();
                if (bId != null && bId.isNotEmpty) {
                  knownBranchIds.add(bId);
                }
              }
              if (ub.branchId != null && ub.branchId!.trim().isNotEmpty) {
                knownBranchIds.add(ub.branchId!.trim());
              }
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error loading known branches: $e');
    }
  }

  Future<void> fetchTripDetails() async {
    try {
      isLoading.value = true;
      final detail = await _repository.fetchTripDetails(tripId);

      if (detail != null) {
        tripDetail.value = detail;
        if (detail.tripNumber.isNotEmpty) {
          tripNumber.value = detail.tripNumber;
        }
        routeSegments.assignAll(detail.routeSegments);

        // Auto-focus on active segment:
        // If current selection is completed (e.g. Stop departed), automatically advance to the next active step.
        final activeIndex = getFirstActiveSegmentIndex(detail.routeSegments);
        final currentIdx = selectedSegmentIndex.value;
        if (currentIdx < 0 ||
            currentIdx >= detail.routeSegments.length ||
            isSegmentCompleted(currentIdx, detail.routeSegments)) {
          selectedSegmentIndex.value = activeIndex;
        }

        // Enforce: GHU mode cannot be active if the current stop has not arrived
        if (currentSegment != null && !currentSegment!.hasArrived) {
          isGhuWise.value = false;
        }
      }
    } catch (e) {
      debugPrint('Error fetching trip details: $e');
      SnackbarHelper.showError('Error loading trip details: ${e.toString()}', title: "Error");
    } finally {
      isLoading.value = false;
    }
  }

  bool isSegmentSelectable(int index) {
    if (index == 0) return true;
    if (index < 0 || index >= routeSegments.length) return false;
    if (isSegmentCompleted(index)) return true;
    // Next point is selectable only after departing or skipping previous points
    return isPreviousDeparted(index);
  }

  void selectSegment(int index) {
    if (index >= 0 && index < routeSegments.length) {
      if (!isSegmentSelectable(index)) {
        SnackbarHelper.showWarning(
          'Please depart from Stop $index first to unlock this location.',
          title: 'Stop Locked',
        );
        return;
      }
      if (selectedSegmentIndex.value != index) {
        clearScanSession();
      }
      selectedSegmentIndex.value = index;
      // Enforce: Reset to CN wise if new segment has not arrived
      if (!routeSegments[index].hasArrived) {
        isGhuWise.value = false;
      }
    }
  }

  bool isPreviousArrived(int index) {
    if (index <= 0) return true;
    if (index - 1 < routeSegments.length) {
      return routeSegments[index - 1].hasArrived;
    }
    return false;
  }

  bool isSegmentSkipped(TripRouteSegmentItem seg) {
    if (seg.hasArrived) return false;
    final lastEvent = seg.lastEventType?.toUpperCase();
    if (lastEvent == 'SKIP' || lastEvent == 'SKIPPED') return true;
    return seg.operationEvents.any((ev) {
      final t = ev.eventType.toUpperCase();
      return t == 'SKIP' || t == 'SKIPPED';
    });
  }

  bool isSegmentLoadingSkipped(TripRouteSegmentItem seg) {
    if (!seg.hasArrived) return false;
    final lastEvent = seg.lastEventType?.toUpperCase();
    if (lastEvent == 'SKIP' || lastEvent == 'SKIPPED') return true;
    return seg.operationEvents.any((ev) {
      final t = ev.eventType.toUpperCase();
      return t == 'SKIP' || t == 'SKIPPED';
    });
  }

  bool canSkipLoading(TripRouteSegmentItem segment) {
    if (!segment.hasArrived || segment.hasDeparted) return false;
    if (isSegmentLoadingSkipped(segment)) return false;
    final hasLoad = segment.loadCns.isNotEmpty ||
        segment.consignments.any((c) => c.isLoad) ||
        segment.pickupWeight > 0;
    if (!hasLoad) return false;
    if (areAllSegmentOperationsCompleted(segment)) return false;
    return true;
  }

  bool isPreviousDeparted(int index) {
    if (index <= 0) return true;
    for (int i = index - 1; i >= 0; i--) {
      if (i < routeSegments.length) {
        final seg = routeSegments[i];
        if (isSegmentSkipped(seg)) continue;
        return seg.hasDeparted;
      }
    }
    return true;
  }

  bool canSegmentArrive(int index) {
    if (index < 0 || index >= routeSegments.length) return false;
    final seg = routeSegments[index];
    if (isSegmentSkipped(seg)) return false;
    return !seg.hasArrived && isPreviousDeparted(index);
  }

  bool isFirstSegment(int index) {
    return routeSegments.isNotEmpty && index == 0;
  }

  bool canSegmentSkip(int index) {
    // First point (origin) and last point (destination) cannot be skipped
    if (index < 0 || index >= routeSegments.length) return false;
    final seg = routeSegments[index];
    if (isSegmentSkipped(seg)) return false;
    if (seg.hasArrived) return false;
    if (isFirstSegment(index) || isLastSegment(index)) return false;
    if (seg.sequence <= 1) return false;

    // Must not be a delivery or unload stop
    final hasUnload = seg.unloadCns.isNotEmpty ||
        seg.consignments.any((c) => c.isUnload) ||
        seg.deliveryWeight > 0;
    if (hasUnload) return false;

    // Must be a loading stop (has items to load)
    final hasLoad = seg.loadCns.isNotEmpty ||
        seg.consignments.any((c) => c.isLoad) ||
        seg.pickupWeight > 0;
    if (!hasLoad) return false;

    return true;
  }

  bool isLastSegment(int index) {
    return routeSegments.isNotEmpty && index == routeSegments.length - 1;
  }

  bool canSegmentDepart(int index) {
    if (index < 0 || index >= routeSegments.length) return false;
    // End point / final destination stop does not have a departure event
    if (index == routeSegments.length - 1) return false;
    final seg = routeSegments[index];
    if (isSegmentSkipped(seg)) return false;
    return seg.hasArrived && !seg.hasDeparted;
  }

  bool isConsignmentDone(TripRouteSegmentItem segment, TripConsignmentItem cn) {
    _recordSegmentCnMatch(segment, cn);
    final targetType = (cn.isLoad ? 'LOAD' : 'UNLOAD');
    final cnNum = cn.cnNumber.trim().toLowerCase();
    final matchingEvents = segment.operationEvents.where((ev) {
      final evType = ev.eventType.trim().toUpperCase();
      final evCn = ev.cnNumber?.trim().toLowerCase() ?? '';
      return evCn == cnNum && evType == targetType;
    }).toList();
    if (matchingEvents.isEmpty) return false;
    final totalCompletedQty = matchingEvents.fold<int>(
      0,
      (sum, ev) => sum + ((ev.qty as num?)?.toInt() ?? 1),
    );
    final totalPkgs = cn.ghus.isNotEmpty
        ? cn.ghus.length
        : ((cn.totalPackages is num)
            ? (cn.totalPackages as num).toInt()
            : int.tryParse(cn.totalPackages?.toString() ?? '') ?? 1);
    return totalCompletedQty >= totalPkgs && totalPkgs > 0;
  }

  int getConsignmentCompletedQty(TripRouteSegmentItem segment, TripConsignmentItem cn) {
    final t = cn.isLoad ? 'LOAD' : 'UNLOAD';
    final n = cn.cnNumber.trim().toUpperCase();
    return segment.operationEvents
        .where((e) => e.cnNumber?.trim().toUpperCase() == n && e.eventType.toUpperCase() == t)
        .fold<int>(0, (sum, e) => sum + ((e.qty as num?)?.toInt() ?? 1));
  }

  void _recordSegmentCnMatch(TripRouteSegmentItem segment, TripConsignmentItem cn) {
    final targetType = (cn.isLoad ? 'LOAD' : 'UNLOAD');
    final cnNum = cn.cnNumber.trim().toLowerCase();
    final matchingEvents = segment.operationEvents.where((ev) {
      final evType = ev.eventType.trim().toUpperCase();
      final evCn = ev.cnNumber?.trim().toLowerCase() ?? '';
      return evCn == cnNum && evType == targetType;
    });
  }

  bool areAllSegmentOperationsCompleted(TripRouteSegmentItem segment) {
    if (segment.consignments.isEmpty) {
      return true;
    }
    return segment.consignments.every((cn) => isConsignmentDone(segment, cn));
  }

  bool isSegmentCompleted(int index, [List<TripRouteSegmentItem>? segmentsList]) {
    final list = segmentsList ?? routeSegments;
    if (index < 0 || index >= list.length) return false;
    final seg = list[index];
    if (isSegmentSkipped(seg)) return true;
    final isLast = index == list.length - 1;
    // For origin / intermediate stops: completed when departed.
    if (!isLast) {
      return seg.hasDeparted;
    }
    // For the final destination stop: completed only when arrived AND all operations (unloading etc.) are completed.
    return seg.hasArrived && areAllSegmentOperationsCompleted(seg);
  }

  bool isSegmentFinished(TripRouteSegmentItem segment) {
    if (isSegmentSkipped(segment)) return true;
    if (isSegmentLoadingSkipped(segment)) return true;
    final idx = routeSegments.indexWhere(
      (s) => s.id == segment.id || s.sequence == segment.sequence,
    );
    if (idx != -1) {
      return isSegmentCompleted(idx);
    }
    final isLast = routeSegments.isNotEmpty &&
        (routeSegments.last.id == segment.id || routeSegments.last.sequence == segment.sequence);
    if (!isLast) {
      return segment.hasDeparted;
    }
    return segment.hasArrived && areAllSegmentOperationsCompleted(segment);
  }

  int getFirstActiveSegmentIndex([List<TripRouteSegmentItem>? segmentsList]) {
    final list = segmentsList ?? routeSegments;
    if (list.isEmpty) return 0;
    for (int i = 0; i < list.length; i++) {
      if (!isSegmentCompleted(i, list)) {
        return i;
      }
    }
    return list.length - 1;
  }

  bool isHubOrBranchLocation(TripRouteSegmentItem segment) {
    final raw = segment.rawJson;

    // 1. Explicit branchId or hubId on segment
    final branchId = raw['branchId']?.toString().trim();
    if (branchId != null && branchId.isNotEmpty && branchId != 'null') {
      return true;
    }
    final hubId = raw['hubId']?.toString().trim();
    if (hubId != null && hubId.isNotEmpty && hubId != 'null') {
      return true;
    }

    // 2. Explicit branch / hub object or flag on segment
    if (raw['branch'] != null || raw['hub'] != null) {
      return true;
    }
    if (raw['isBranch'] == true || raw['isHub'] == true) {
      return true;
    }

    // 3. Location type / category / facility type
    final locType = (raw['locationType'] ?? raw['type'] ?? raw['category'] ?? raw['facilityType'])
        ?.toString()
        .toUpperCase();
    if (locType == 'BRANCH' || locType == 'HUB') {
      return true;
    }

    // 4. toLocation metadata
    final toLoc = segment.toLocation;
    if (toLoc is Map) {
      final toBranchId = toLoc['branchId']?.toString().trim();
      if (toBranchId != null && toBranchId.isNotEmpty && toBranchId != 'null') return true;
      final toHubId = toLoc['hubId']?.toString().trim();
      if (toHubId != null && toHubId.isNotEmpty && toHubId != 'null') return true;
      if (toLoc['branch'] != null || toLoc['hub'] != null) return true;
      if (toLoc['branchName'] != null || toLoc['branchCode'] != null) return true;
      final toLocType = (toLoc['locationType'] ?? toLoc['type'])?.toString().toUpperCase();
      if (toLocType == 'BRANCH' || toLocType == 'HUB') return true;
      final toName = (toLoc['name'] ?? toLoc['nameCode'] ?? toLoc['location'] ?? '').toString().toLowerCase();
      if (toName.contains('branch') || toName.contains('hub')) return true;
    }

    // 5. fromLocation metadata
    final fromLoc = segment.fromLocation;
    if (fromLoc is Map) {
      final fromBranchId = fromLoc['branchId']?.toString().trim();
      if (fromBranchId != null && fromBranchId.isNotEmpty && fromBranchId != 'null') return true;
      final fromHubId = fromLoc['hubId']?.toString().trim();
      if (fromHubId != null && fromHubId.isNotEmpty && fromHubId != 'null') return true;
      if (fromLoc['branch'] != null || fromLoc['hub'] != null) return true;
      if (fromLoc['branchName'] != null || fromLoc['branchCode'] != null) return true;
      final fromLocType = (fromLoc['locationType'] ?? fromLoc['type'])?.toString().toUpperCase();
      if (fromLocType == 'BRANCH' || fromLocType == 'HUB') return true;
      final fromName = (fromLoc['name'] ?? fromLoc['nameCode'] ?? fromLoc['location'] ?? '').toString().toLowerCase();
      if (fromName.contains('branch') || fromName.contains('hub')) return true;
    }

    // 6. Name string check
    final locName = segment.location.trim().toLowerCase();
    if (locName.contains('branch') || locName.contains('hub')) {
      return true;
    }

    // 7. Match known user branch IDs or names
    if (branchId != null && knownBranchIds.contains(branchId)) {
      return true;
    }
    for (final b in knownBranchNames) {
      if (b.isNotEmpty &&
          (locName == b ||
              locName.startsWith('$b ') ||
              locName.endsWith(' $b') ||
              locName.contains(' $b ') ||
              locName.contains('($b)'))) {
        return true;
      }
    }

    return false;
  }

  Future<bool> submitEvent({
    required String routeSegmentId,
    required String eventType, // 'ARRIVE' or 'DEPARTURE'
    required DateTime eventDateTime,
    required String remarks,
  }) async {
    try {
      isSavingEvent.value = true;
      final result = await _repository.submitRouteSegmentEvent(
        tripId: tripId,
        routeSegmentId: routeSegmentId,
        eventType: eventType,
        eventDateTime: eventDateTime,
        remarks: remarks,

      );

      if (result.isSuccess) {
        clearScanSession();
        await fetchTripDetails();
        if (eventType.toUpperCase() == 'DEPARTURE') {
          selectedSegmentIndex.value = getFirstActiveSegmentIndex();
        }
        Future.delayed(const Duration(milliseconds: 150), () {
          SnackbarHelper.showSuccess(result.message, title: "Success");
        });
        return true;
      } else {
        SnackbarHelper.showError(result.message, title: "Error");
        return false;
      }
    } catch (e) {
      debugPrint('Error submitting route segment event: $e');
      SnackbarHelper.showError('Failed to record $eventType: ${e.toString()}', title: "Error");
      return false;
    } finally {
      isSavingEvent.value = false;
    }
  }

  Future<bool> submitBatchCnEvents({
    required String routeSegmentId,
    required String eventType, // 'LOAD' or 'UNLOAD'
    required DateTime eventDateTime,
    required String remarks,
    required List<Map<String, dynamic>> items,
    String? bayId,
  }) async {
    try {
      isSavingEvent.value = true;
      final result = await _repository.submitBatchCnEvents(
        tripId: tripId,
        routeSegmentId: routeSegmentId,
        eventType: eventType,
        eventDateTime: eventDateTime,
        remarks: remarks,

        items: items,
        bayId: bayId,
  
      );

      if (result.isSuccess) {
        selectedScannedGhuKeys.clear();
        selectedPendingGhuKeys.clear();
        clearScanSession();
        await fetchTripDetails();
        Future.delayed(const Duration(milliseconds: 150), () {
          SnackbarHelper.showSuccess(result.message, title: "Success");
        });
        return true;
      } else {
        SnackbarHelper.showError(result.message, title: "Error");
        return false;
      }
    } catch (e) {
      debugPrint('Error submitting CN event: $e');
      SnackbarHelper.showError('Failed to record $eventType: ${e.toString()}', title: "Error");
      return false;
    } finally {
      isSavingEvent.value = false;
    }
  }

  Future<bool> submitCnEvent({
    required String routeSegmentId,
    required String eventType, // 'LOAD' or 'UNLOAD'
    required String cnNumber,
    required DateTime eventDateTime,
    required num qty,
    String? bayId,
    required String remarks,
  }) async {
    return submitBatchCnEvents(
      routeSegmentId: routeSegmentId,
      eventType: eventType,
      eventDateTime: eventDateTime,
      remarks: remarks,

      bayId: bayId,
      items: [
        {"cnNumber": cnNumber, "qty": qty},
      ],
    );
  }

  Future<List<GhuOptionItem>> fetchGhuOptions() {
    return _repository.fetchGhuOptions();
  }

  final RxBool isSubmittingDamage = false.obs;

  Future<Map<String, dynamic>?> fetchDepsHistory(String cnId, {String? ghuSerialNo}) {
    return _repository.fetchDepsHistory(cnId, ghuSerialNo: ghuSerialNo);
  }

  Future<bool> submitDamageIncident({
    required String cnId,
    required String docNumber,
    required String packageNumber,
    required String damagePurpose,
    required String depsType,
    required String damageType,
    required String damageSeverity,
    required String damageRemark,
    required DateTime incidentDateTime,
    List<File> files = const [],
  }) async {
    isSubmittingDamage.value = true;
    try {
      final result = await _repository.submitDamageIncident(
        cnId: cnId,
        docNumber: docNumber,
        packageNumber: packageNumber,
        damagePurpose: damagePurpose,
        depsType: depsType,
        damageType: damageType,
        damageSeverity: damageSeverity,
        damageRemark: damageRemark,
        incidentDateTime: incidentDateTime,
        files: files,
      );

      if (result.isSuccess) {
        SnackbarHelper.showSuccess(result.message, title: 'DEPS Success');
        return true;
      } else {
        SnackbarHelper.showError(result.message, title: 'Error');
        return false;
      }
    } catch (e) {
      SnackbarHelper.showError('Error submitting damage incident: $e', title: 'Error');
      return false;
    } finally {
      isSubmittingDamage.value = false;
    }
  }

  final RxBool isSubmittingTranshipment = false.obs;

  Future<bool> submitTranshipment({
    required String fromCity,
    required String toCity,
    required num km,
    required String vehicleId,
    required String driverId,
    required String reason,
    required DateTime transhipmentDateTime,
    String? remarks,
    num remainingKm = 0,
    required List<Map<String, dynamic>> shiftedGhus,
  }) async {
    try {
      isSubmittingTranshipment.value = true;
      final result = await _repository.submitTranshipment(
        tripId: tripId,
        fromCity: fromCity,
        toCity: toCity,
        km: km,
        vehicleId: vehicleId,
        driverId: driverId,
        reason: reason,
        transhipmentDateTime: transhipmentDateTime,
        remarks: remarks,

        remainingKm: remainingKm,
        shiftedGhus: shiftedGhus,
      );

      if (result.isSuccess) {
        clearScanSession();
        await fetchTripDetails();
        SnackbarHelper.showSuccess(result.message, title: 'Transhipment Success');
        return true;
      } else {
        SnackbarHelper.showError(result.message, title: 'Error');
        return false;
      }
    } catch (e) {
      SnackbarHelper.showError('Error submitting transhipment: $e', title: 'Error');
      return false;
    } finally {
      isSubmittingTranshipment.value = false;
    }
  }

  // ── POD (Proof of Delivery) Upload ─────────────────────────────────────
  final RxBool isSubmittingPod = false.obs;

  Future<List<Map<String, dynamic>>> fetchDocumentTypes() {
    return _repository.fetchDocumentTypes();
  }

  Future<bool> submitPodStatus({
    required String cnId,
    required String cnNumber,
    required bool podOk,
    required String remarks,
    required String documentTypeId,
    required String documentTypeCode,
    required String documentNumber,
    required String description,
    required List<File> files,
  }) async {
    if (cnId.trim().isEmpty) {
      SnackbarHelper.showError('Invalid Consignment ID.', title: 'Error');
      return false;
    }
    if (files.isEmpty) {
      SnackbarHelper.showWarning(
        'Document upload is mandatory in both OK and NOT OK conditions.',
        title: 'Document Required',
      );
      return false;
    }

    try {
      isSubmittingPod.value = true;
      final result = await _repository.submitPodStatus(
        cnId: cnId,
        cnNumber: cnNumber,
        podOk: podOk,
        remarks: remarks,

        documentTypeId: documentTypeId,
        documentTypeCode: documentTypeCode,
        documentNumber: documentNumber,
        description: description,
        files: files,
      );

      if (result.isSuccess) {
        clearScanSession();
        await fetchTripDetails();
        SnackbarHelper.showSuccess(result.message, title: 'Success');
        return true;
      } else {
        SnackbarHelper.showError(result.message, title: 'Error');
        return false;
      }
    } catch (e) {
      SnackbarHelper.showError('Error uploading POD: $e', title: 'Error');
      return false;
    } finally {
      isSubmittingPod.value = false;
    }
  }

  // ── Skip / Reschedule Location ──────────────────────────────────────────
  final RxBool isSubmittingSkip = false.obs;

  Future<bool> submitSkipLocation({
    required String routeSegmentId,
    required String actionType,
    required String reason,
  }) async {
    if (reason.trim().isEmpty) {
      SnackbarHelper.showWarning('Please enter a reason.', title: 'Reason Required');
      return false;
    }

    try {
      isSubmittingSkip.value = true;
      final result = await _repository.submitSkipLocation(
        tripId: tripId,
        routeSegmentId: routeSegmentId,
        reason: reason,
      );

      if (result.isSuccess) {
        clearScanSession();
        await fetchTripDetails();
        SnackbarHelper.showSuccess(result.message, title: 'Success');
        return true;
      } else {
        SnackbarHelper.showError(result.message, title: 'Error');
        return false;
      }
    } catch (e) {
      SnackbarHelper.showError('Error skipping location: $e', title: 'Error');
      return false;
    } finally {
      isSubmittingSkip.value = false;
    }
  }

  Future<bool> submitRescheduleLocation({
    required String routeSegmentId,
    required String reason,
    required List<String> sequence,
  }) async {
    if (reason.trim().isEmpty) {
      SnackbarHelper.showWarning('Please enter a reason.', title: 'Reason Required');
      return false;
    }

    try {
      isSubmittingSkip.value = true;
      final result = await _repository.submitRescheduleLocation(
        tripId: tripId,
        routeSegmentId: routeSegmentId,
        reason: reason,
        sequence: sequence,
      );

      if (result.isSuccess) {
        clearScanSession();
        await fetchTripDetails();
        SnackbarHelper.showSuccess(result.message, title: 'Success');
        return true;
      } else {
        SnackbarHelper.showError(result.message, title: 'Error');
        return false;
      }
    } catch (e) {
      SnackbarHelper.showError('Error rescheduling location: $e', title: 'Error');
      return false;
    } finally {
      isSubmittingSkip.value = false;
    }
  }

  final RxBool isSubmittingEvent = false.obs;

  String get lastEventName {
    final detail = tripDetail.value;
    if (detail == null) return 'None';
    final raw = detail.rawJson;
    final lastEventSub = raw['lastEventSubEvent']?.toString();
    if (lastEventSub != null && lastEventSub.trim().isNotEmpty) {
      return lastEventSub.trim();
    }
    final lastDetails = raw['lastEventDetails'];
    if (lastDetails is Map && lastDetails['name'] != null) {
      final name = lastDetails['name'].toString().trim();
      if (name.isNotEmpty) return name;
    }
    if (detail.tripEvents.isNotEmpty) {
      final last = detail.tripEvents.last;
      if (last is Map) {
        final evName = last['eventName'] ?? last['event']?['nameCode'] ?? last['eventCode'];
        if (evName != null && evName.toString().trim().isNotEmpty) {
          return evName.toString().trim();
        }
      }
    }
    return 'None';
  }

  /// Adds a trip event and sub-event, then refreshes trip details.
  Future<bool> addTripEvent({
    required String eventId,
    String? subEventId,
    required DateTime eventDate,
    String remark = '',
  }) async {
    try {
      isSubmittingEvent.value = true;
      final result = await _repository.addTripEvent(
        tripId: tripId,
        eventId: eventId,
        subEventId: subEventId,
        eventDate: eventDate,
        remark: remark,
      );

      if (result.isSuccess) {
        await fetchTripDetails();
        SnackbarHelper.showSuccess(result.message, title: 'Success');
        return true;
      } else {
        SnackbarHelper.showError(result.message, title: 'Error');
        return false;
      }
    } catch (e) {
      SnackbarHelper.showError('Error adding trip event: $e', title: 'Error');
      return false;
    } finally {
      isSubmittingEvent.value = false;
    }
  }

  final RxBool isSubmittingSkipLoading = false.obs;

  Future<bool> submitSkipLoading({
    required TripRouteSegmentItem segment,
    required DateTime eventDateTime,
    required String remarks,
  }) async {
    final trimmedRemarks = remarks.trim();
    if (trimmedRemarks.isEmpty) {
      SnackbarHelper.showWarning('Please enter remarks.', title: 'Validation Error');
      return false;
    }

    try {
      isSubmittingSkipLoading.value = true;
      final effectiveTripId = tripId.isNotEmpty ? tripId : segment.tripId;
      final result = await _repository.submitRouteSegmentEvent(
        tripId: effectiveTripId,
        routeSegmentId: segment.id,
        eventType: 'SKIP',
        eventDateTime: eventDateTime,
        remarks: trimmedRemarks,
      );

      if (result.isSuccess) {
        clearScanSession();
        await fetchTripDetails();
        SnackbarHelper.showSuccess(result.message, title: 'Success');
        return true;
      } else {
        SnackbarHelper.showError(result.message, title: 'Error');
        return false;
      }
    } catch (e) {
      SnackbarHelper.showError('Error skipping loading: $e', title: 'Error');
      return false;
    } finally {
      isSubmittingSkipLoading.value = false;
    }
  }
}
