import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/widgets/dialogs/common_confirmation_dialog.dart';
import '../models/mechanic_work_transfer_model.dart';
import '../repositories/mechanic_work_transfer_repository.dart';

class MechanicWorkTransferController extends GetxController {
  final MechanicWorkTransferRepository _repository;

  MechanicWorkTransferController({MechanicWorkTransferRepository? repository})
      : _repository = repository ?? MechanicWorkTransferRepository();

  // Selected mechanics
  final Rx<MechanicMasterItem?> selectedSourceMechanic = Rx<MechanicMasterItem?>(null);
  final Rx<MechanicMasterItem?> selectedDestinationMechanic = Rx<MechanicMasterItem?>(null);

  // Remarks
  final TextEditingController remarksController = TextEditingController();

  // Search
  final TextEditingController searchController = TextEditingController();
  final RxString searchQuery = ''.obs;

  // Tab index: 0 = Assigned Tasks, 1 = Transfer List
  final RxInt currentTab = 0.obs;

  // Task lists
  final RxList<MechanicTaskItem> allAssignedTasks = <MechanicTaskItem>[].obs;
  final RxSet<String> selectedTaskIds = <String>{}.obs;
  final RxList<MechanicTaskItem> transferList = <MechanicTaskItem>[].obs;

  // Loading & Submission states
  final RxBool isLoadingTasks = false.obs;
  final RxBool isSubmitting = false.obs;

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(() {
      searchQuery.value = searchController.text.trim().toLowerCase();
    });
  }

  @override
  void onClose() {
    remarksController.dispose();
    searchController.dispose();
    super.onClose();
  }

  /// Available tasks not yet moved to transfer list, filtered by search query
  List<MechanicTaskItem> get filteredAssignedTasks {
    final transferIds = transferList.map((e) => e.assignmentId).toSet();
    final available = allAssignedTasks.where((t) => !transferIds.contains(t.assignmentId)).toList();

    final query = searchQuery.value;
    if (query.isEmpty) return available;

    return available.where((task) {
      final jsNo = task.jobSheetNumber.toLowerCase();
      final vehNo = task.vehicleNumber.toLowerCase();
      final item = (task.workItemName ?? '').toLowerCase();
      final code = (task.workItemCode ?? '').toLowerCase();
      final branch = (task.branchName ?? '').toLowerCase();
      final group = (task.workSubGroupName ?? '').toLowerCase();
      final status = task.assignmentStatus.toLowerCase();

      return jsNo.contains(query) ||
          vehNo.contains(query) ||
          item.contains(query) ||
          code.contains(query) ||
          branch.contains(query) ||
          group.contains(query) ||
          status.contains(query);
    }).toList();
  }

  /// Tasks in transfer list, optionally filtered by search query
  List<MechanicTaskItem> get filteredTransferList {
    final query = searchQuery.value;
    if (query.isEmpty) return transferList;

    return transferList.where((task) {
      final jsNo = task.jobSheetNumber.toLowerCase();
      final vehNo = task.vehicleNumber.toLowerCase();
      final item = (task.workItemName ?? '').toLowerCase();
      final code = (task.workItemCode ?? '').toLowerCase();
      final branch = (task.branchName ?? '').toLowerCase();

      return jsNo.contains(query) ||
          vehNo.contains(query) ||
          item.contains(query) ||
          code.contains(query) ||
          branch.contains(query);
    }).toList();
  }

  bool get isAllSelected {
    final available = filteredAssignedTasks;
    if (available.isEmpty) return false;
    return available.every((task) => selectedTaskIds.contains(task.assignmentId));
  }

  void onSourceMechanicSelected(MechanicMasterItem? mechanic) {
    if (selectedSourceMechanic.value?.id == mechanic?.id && mechanic != null) return;

    selectedSourceMechanic.value = mechanic;
    selectedTaskIds.clear();
    transferList.clear();
    searchController.clear();
    searchQuery.value = '';

    if (selectedDestinationMechanic.value?.id == mechanic?.id) {
      selectedDestinationMechanic.value = null;
    }

    if (mechanic != null) {
      fetchTasks();
    } else {
      allAssignedTasks.clear();
    }
  }

  void onDestinationMechanicSelected(MechanicMasterItem? mechanic) {
    if (mechanic != null && mechanic.id == selectedSourceMechanic.value?.id) {
      SnackbarHelper.showWarning('Source and Destination mechanic cannot be the same');
      return;
    }
    selectedDestinationMechanic.value = mechanic;
  }

  Future<void> fetchTasks() async {
    final sourceId = selectedSourceMechanic.value?.id;
    if (sourceId == null || sourceId.isEmpty) {
      allAssignedTasks.clear();
      return;
    }

    try {
      isLoadingTasks.value = true;
      final result = await _repository.fetchMechanicTasks(
        mechanicId: sourceId,
        limit: 200,
      );
      allAssignedTasks.assignAll(result.tasks);
    } catch (e) {
      SnackbarHelper.showError('Failed to load tasks: $e');
    } finally {
      isLoadingTasks.value = false;
    }
  }

  void toggleTaskSelection(String assignmentId) {
    if (selectedTaskIds.contains(assignmentId)) {
      selectedTaskIds.remove(assignmentId);
    } else {
      selectedTaskIds.add(assignmentId);
    }
  }

  void toggleSelectAll(bool selectAll) {
    if (selectAll) {
      for (final task in filteredAssignedTasks) {
        selectedTaskIds.add(task.assignmentId);
      }
    } else {
      selectedTaskIds.clear();
    }
  }

  void markForTransfer() {
    if (selectedTaskIds.isEmpty) {
      SnackbarHelper.showWarning('Please select at least one task to mark for transfer');
      return;
    }

    final toTransfer = allAssignedTasks
        .where((t) => selectedTaskIds.contains(t.assignmentId))
        .toList();

    for (final task in toTransfer) {
      if (!transferList.any((t) => t.assignmentId == task.assignmentId)) {
        transferList.add(task);
      }
    }

    final count = selectedTaskIds.length;
    selectedTaskIds.clear();
    SnackbarHelper.showSuccess('$count task(s) added to Transfer List');
  }

  void transferAll() {
    final available = filteredAssignedTasks;
    if (available.isEmpty) {
      SnackbarHelper.showWarning('No tasks available to transfer');
      return;
    }

    for (final task in available) {
      if (!transferList.any((t) => t.assignmentId == task.assignmentId)) {
        transferList.add(task);
      }
    }

    selectedTaskIds.clear();
    currentTab.value = 1; // switch to Transfer List tab
    SnackbarHelper.showSuccess('All ${available.length} task(s) added to Transfer List');
  }

  void removeFromTransferList(String assignmentId) {
    transferList.removeWhere((t) => t.assignmentId == assignmentId);
  }

  void clearTransferList() {
    transferList.clear();
  }

  Future<void> confirmAndTransferWork(BuildContext context) async {
    if (transferList.isEmpty) {
      SnackbarHelper.showWarning('Transfer list is empty. Add tasks to transfer first');
      return;
    }

    final destMechanic = selectedDestinationMechanic.value;
    if (destMechanic == null) {
      SnackbarHelper.showWarning('Please select a Destination Mechanic (Transfer To)');
      return;
    }

    final confirmed = await showCommonConfirmationDialog(
      context: context,
      title: 'Confirm Work Transfer',
      message: 'Are you sure you want to transfer ${transferList.length} task(s) to ${destMechanic.name}?',
      confirmText: 'Transfer Work',
      cancelText: 'Cancel',
      confirmColor: const Color(0xFFD97706),
      icon: Icons.warning_amber_rounded,
      iconColor: const Color(0xFFD97706),
      iconBackgroundColor: const Color(0xFFFEF3C7),
    );

    if (confirmed == true) {
      await _executeBulkReassign();
    }
  }

  Future<void> _executeBulkReassign() async {
    final destMechanic = selectedDestinationMechanic.value;
    if (destMechanic == null || transferList.isEmpty) return;

    try {
      isSubmitting.value = true;
      final assignmentIds = transferList.map((t) => t.assignmentId).toList();
      final remarks = remarksController.text.trim();

      final result = await _repository.bulkReassignMechanic(
        assignmentIds: assignmentIds,
        newMechanicId: destMechanic.id,
        remarks: remarks,
      );

      if (result.isSuccess) {
        SnackbarHelper.showSuccess(result.message);
        transferList.clear();
        remarksController.clear();
        currentTab.value = 0;
        await fetchTasks();
      } else {
        SnackbarHelper.showError(result.message);
      }
    } catch (e) {
      SnackbarHelper.showError('An error occurred: $e');
    } finally {
      isSubmitting.value = false;
    }
  }
}
