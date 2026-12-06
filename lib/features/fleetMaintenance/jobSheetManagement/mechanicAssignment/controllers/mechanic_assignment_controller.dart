import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import '../models/mechanic_assignment_model.dart';
import '../repositories/mechanic_assignment_repository.dart';

class MechanicAssignmentController extends GetxController
    with PaginationMixin<JobSheetWorkItem> {
  final MechanicAssignmentRepository _repository;

  MechanicAssignmentController({MechanicAssignmentRepository? repository})
      : _repository = repository ??
            (Get.isRegistered<MechanicAssignmentRepository>()
                ? Get.find<MechanicAssignmentRepository>()
                : Get.put(MechanicAssignmentRepository()));

  // Mode Toggle
  final RxBool isReassignMode = false.obs;

  // Search State
  final RxString searchQuery = ''.obs;

  final Rxn<WorkItemOption> selectedWorkItem = Rxn<WorkItemOption>();

  // Backward-compatible alias to PaginationMixin.items
  RxList<JobSheetWorkItem> get jobSheets => items;

  final RxSet<String> selectedJobSheetIds = <String>{}.obs;

  final RxString sortBy = 'createdAt'.obs;
  final RxString sortOrder = 'desc'.obs;
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;

  bool get isSelectionMade => selectedWorkItem.value != null;

  final Rxn<MechanicOption> selectedMechanicInSheet = Rxn<MechanicOption>();
  final RxList<MechanicOption> assignedMechanicsToSubmit = <MechanicOption>[].obs;
  final RxBool isSubmitting = false.obs;

  final Rxn<String> selectedJobSheetIdForFAB = Rxn<String>();
  final RxList<MechanicOption> selectedMechanicsForFAB = <MechanicOption>[].obs;

  @override
  void onInit() {
    super.onInit();
    limit.value = 10;
  }

  @override
  Future<PaginationResult<JobSheetWorkItem>> fetchPage({
    required int page,
    required int limit,
  }) async {
    if (selectedWorkItem.value == null) {
      return const PaginationResult(
        items: [],
        totalPages: 1,
        totalRecords: 0,
      );
    }
    final result = await _repository.fetchJobSheetWorkItems(
      page: page,
      limit: limit,
      workItemId: selectedWorkItem.value!.workItemId,
      searchQuery: searchQuery.value,
      sortBy: sortBy.value,
      sortOrder: sortOrder.value,
      activeFilters: activeFilters,
      isReassignMode: isReassignMode.value,
    );
    return PaginationResult(
      items: result.items,
      totalPages: result.totalPages,
      totalRecords: result.totalRecords,
    );
  }

  void toggleMode(bool reassign) {
    isReassignMode.value = reassign;
    selectedWorkItem.value = null;
    searchQuery.value = '';
    selectedJobSheetIds.clear();
    selectedJobSheetIdForFAB.value = null;
    resetPaginationState();
  }

  void onWorkItemChanged(String? id) {
    searchQuery.value = '';
    selectedJobSheetIds.clear();
    selectedJobSheetIdForFAB.value = null;
    if (id != null) {
      refreshList();
    } else {
      selectedWorkItem.value = null;
      resetPaginationState();
    }
  }

  void toggleSelection(JobSheetWorkItem item) {
    if (selectedJobSheetIds.contains(item.id)) {
      selectedJobSheetIds.remove(item.id);
    } else {
      if (isReassignMode.value) {
        selectedJobSheetIds.clear();
      }
      selectedJobSheetIds.add(item.id);
    }
  }

  void toggleSelectAll() {
    if (isReassignMode.value) return;
    if (isAllSelected) {
      selectedJobSheetIds.clear();
    } else {
      selectedJobSheetIds.addAll(items.map((item) => item.id));
    }
  }

  bool get isAllSelected => items.isNotEmpty && selectedJobSheetIds.length == items.length;

  void addMechanicToAssignment() {
    if (selectedMechanicInSheet.value != null) {
      if (!assignedMechanicsToSubmit.any((m) => m.id == selectedMechanicInSheet.value!.id)) {
        assignedMechanicsToSubmit.add(selectedMechanicInSheet.value!);
      }
      selectedMechanicInSheet.value = null;
    }
  }

  void removeMechanicFromAssignment(String id) {
    assignedMechanicsToSubmit.removeWhere((m) => m.id == id);
  }

  void clearAssignment() {
    assignedMechanicsToSubmit.clear();
    selectedMechanicInSheet.value = null;
  }

  Future<void> submitAssignment() async {
    if (selectedJobSheetIds.isEmpty || assignedMechanicsToSubmit.isEmpty) return;

    isSubmitting.value = true;
    try {
      final List<String> sheetIds = items
          .where((item) => selectedJobSheetIds.contains(item.id))
          .map((item) => item.jobSheetId)
          .toSet()
          .toList();

      final mechanicIds = assignedMechanicsToSubmit.map((m) => m.id).toList();

      final result = await _repository.assignMechanics(
        jobSheetIds: sheetIds,
        workItemId: selectedWorkItem.value?.workItemId,
        mechanicIds: mechanicIds,
      );

      if (result.isSuccess) {
        clearAssignment();
        selectedJobSheetIds.clear();
        Get.back();
        SnackbarHelper.showSuccess(result.message, title: "Success");

        if (selectedWorkItem.value != null) {
          refreshList();
        }
      } else {
        SnackbarHelper.showError(result.message, title: "Error");
      }
    } catch (e) {
      SnackbarHelper.showError(e.toString(), title: "Error");
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> submitFABReassignment(String remark) async {
    isSubmitting.value = true;

    try {
      final result = await _repository.submitFABReassignment(
        jobSheetId: selectedJobSheetIdForFAB.value,
        workItemId: selectedWorkItem.value?.workItemId,
        mechanicIds: selectedMechanicsForFAB.map((m) => m.id).toList(),
        remark: remark,
      );

      if (result.isSuccess) {
        selectedJobSheetIds.clear();
        selectedJobSheetIdForFAB.value = null;
        selectedMechanicsForFAB.clear();
        Get.back();
        SnackbarHelper.showSuccess(result.message, title: "Success");

        if (selectedWorkItem.value != null) {
          refreshList();
        }
      } else {
        SnackbarHelper.showError(result.message, title: "Error");
      }
    } catch (e) {
      SnackbarHelper.showError(e.toString(), title: "Error");
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> submitReassignment(JobSheetWorkItem item, String reason) async {
    final mechanicId = selectedMechanicInSheet.value?.id;
    if (mechanicId == null || mechanicId.isEmpty) {
      SnackbarHelper.showError("Please select a mechanic", title: "Error");
      return;
    }

    isSubmitting.value = true;
    try {
      final result = await _repository.submitReassignment(
        assignmentId: item.assignmentId ?? '',
        mechanicId: mechanicId,
        reason: reason,
      );

      if (result.isSuccess) {
        selectedJobSheetIds.clear();
        selectedMechanicInSheet.value = null;
        Get.back();
        SnackbarHelper.showSuccess(result.message, title: "Success");
        if (selectedWorkItem.value != null) {
          refreshList();
        }
      } else {
        SnackbarHelper.showError(result.message, title: "Error");
      }
    } catch (e) {
      SnackbarHelper.showError(e.toString(), title: "Error");
    } finally {
      isSubmitting.value = false;
    }
  }

  void applyFilterAndSort({
    required Map<String, dynamic> filters,
    required String sortField,
    required String order,
  }) {
    activeFilters.assignAll(filters);
    sortBy.value = sortField;
    sortOrder.value = order;
    if (selectedWorkItem.value != null) {
      refreshList();
    }
  }

  void onSearch(String value) {
    searchQuery.value = value;
    if (selectedWorkItem.value != null) {
      refreshList();
    }
  }

  void clearSearch() {
    searchQuery.value = '';
    if (selectedWorkItem.value != null) {
      refreshList();
    }
  }
}
