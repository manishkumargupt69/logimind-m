import 'package:get/get.dart';
import 'package:transportation/core/mixins/pagination_mixin.dart';
import 'package:transportation/core/utils/local_storage/storage_helper.dart';
import 'package:transportation/core/widgets/dialogs/common_dialog.dart';
import '../models/vendor_team_models.dart';
import '../repositories/vendor_team_repository.dart';

class VendorTeamController extends GetxController with PaginationMixin<VendorTeamMember> {
  final VendorTeamRepository _repository;

  VendorTeamController({VendorTeamRepository? repository})
      : _repository = repository ??
            (Get.isRegistered<VendorTeamRepository>()
                ? Get.find<VendorTeamRepository>()
                : Get.put(VendorTeamRepository()));

  final RxBool isUpdating = false.obs;
  final RxString searchQuery = ''.obs;
  final RxString sortBy = 'createdAt'.obs;
  final RxString sortOrder = 'desc'.obs;
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;

  // Backward-compatible alias to PaginationMixin.items
  RxList<VendorTeamMember> get members => items;

  List<VendorTeamMember> get filteredMembers {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return members;
    return members.where((item) {
      final name = item.fullName.toLowerCase();
      final code = item.teamMember.toLowerCase();
      final role = item.role?.nameCode.toLowerCase() ?? '';
      return name.contains(query) || code.contains(query) || role.contains(query);
    }).toList();
  }

  void applySorting(String field, String order) {
    sortBy.value = field;
    sortOrder.value = order;
    refreshList();
  }

  void resetSorting() {
    sortBy.value = 'createdAt';
    sortOrder.value = 'desc';
    refreshList();
  }

  void applyDynamicFilters(Map<String, dynamic> filters) {
    activeFilters.assignAll(filters);
    refreshList();
  }

  void resetFilters() {
    activeFilters.clear();
    refreshList();
  }

  @override
  void onInit() {
    super.onInit();
    refreshList();

    // Debounce the search query to avoid spamming the API on every keypress
    debounce(
      searchQuery,
      (_) => refreshList(),
      time: const Duration(milliseconds: 500),
    );
  }

  /// Backward-compatible bridge for existing callers of fetch()
  Future<void> fetch({required bool reset}) async {
    if (reset) {
      await refreshList();
    } else {
      await loadMore();
    }
  }

  @override
  Future<PaginationResult<VendorTeamMember>> fetchPage({
    required int page,
    required int limit,
  }) async {
    try {
      return await _repository.fetchVendorTeamPage(
        page: page,
        limit: limit,
        sortBy: sortBy.value,
        sortOrder: sortOrder.value,
        activeFilters: activeFilters,
        searchQuery: searchQuery.value,
      );
    } catch (e) {
      if (items.isEmpty) {
        showCommonDialog(title: 'Error', message: e.toString().replaceFirst('Exception: ', ''), isError: true);
      }
      rethrow;
    }
  }

  Future<bool> updateVendorTeam({
    required String id,
    required Map<String, dynamic> data,
  }) async {
    if (isUpdating.value) return false;
    isUpdating.value = true;
    try {
      final vendorId = (data['vendorId']?.toString().trim() ?? '');
      if (vendorId.isEmpty) {
        final ud = await StorageHelper.getUserData();
        final savedVendorId = ud?.vendorId?.toString().trim();
        if (savedVendorId != null && savedVendorId.isNotEmpty) {
          data['vendorId'] = savedVendorId;
        }
      }

      final response = await _repository.updateVendorTeamStatus(id: id, data: data);

      final status = response?['status']?.toString();
      final msg = response?['message']?.toString();

      if (status?.toLowerCase() == 'success') {
        final updated = response?['data'] is Map
            ? VendorTeamMember.fromJson(
                Map<String, dynamic>.from(response!['data'] as Map),
              )
            : null;
        if (updated != null) {
          final index = members.indexWhere((m) => m.id == updated.id);
          if (index >= 0) {
            members[index] = updated;
          }
        }
        showCommonDialog(
          title: 'Success',
          message: msg ?? 'Vendor team member updated successfully',
          isError: false,
        );
        return true;
      }

      showCommonDialog(
        title: 'Error',
        message: msg ?? 'Failed to update vendor team member',
        isError: true,
      );
      return false;
    } catch (e) {
      showCommonDialog(title: 'Error', message: e.toString(), isError: true);
      return false;
    } finally {
      isUpdating.value = false;
    }
  }
}
