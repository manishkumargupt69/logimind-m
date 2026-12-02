import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/utils/formatting_utils.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../controllers/bid_pending_controller.dart';

part '../widgets/bid_format_utils.dart';
part '../widgets/bid_card.dart';
part '../widgets/rfq_summary_card.dart';
part '../widgets/common_widgets.dart';
part '../widgets/equipment_models.dart';
part '../widgets/equipment_section.dart';
part '../widgets/equipment_info_dialog.dart';
part '../widgets/handler_models.dart';
part '../widgets/handler_section.dart';
part '../widgets/handler_persons_dialog.dart';
part '../widgets/bid_response_bottom_sheet.dart';

class BidPendingScreen extends StatelessWidget {
  const BidPendingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.isRegistered<BidPendingController>()
        ? Get.find<BidPendingController>()
        : Get.put(BidPendingController());

    return Obx(() {
      final isSorted =
          c.sortBy.value.isNotEmpty && c.sortBy.value != 'tripNumber';
      final hasActiveFilters = c.activeFilters.isNotEmpty;
      final isFilterSortActive = isSorted || hasActiveFilters;

      final count =
          c.totalRecords.value > 0 ? c.totalRecords.value : c.bids.length;

      final q = c.query.value.trim().toLowerCase();
      final filteredList = c.bids.where((b) {
        if (q.isEmpty) return true;
        final hay = [
          b.bidNumber,
          b.tripNumber,
          b.status,
          b.supplierCodeValue,
          b.bidType,
        ].whereType<String>().join(' ').toLowerCase();
        return hay.contains(q);
      }).toList();

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        title: 'Bid Pending',
        subtitle: 'Total $count pending bids',
        showSearch: true,
        isSearchActive: c.query.value.isNotEmpty,
        onSearchClosed: () {
          c.query.value = '';
        },
        searchBar: CommonSearchBar(
          hintText: 'Search by Bid, Trip, Type or Status...',
          initialValue: c.query.value,
          onSearch: (val) {
            c.query.value = val;
          },
        ),
        showFilterSort: true,
        isFilterSortActive: isFilterSortActive,
        onFilterSortPressed: () => _showFilterSortSheet(context, c),
        showRefresh: true,
        onRefresh: () => c.fetchBids(resetPage: true),
        body: CommonPagedListView<BidListItem>(
          items: filteredList,
          isLoading: c.isLoading.value && c.bids.isEmpty,
          isLoadingMore: c.isLoading.value && c.bids.isNotEmpty,
          totalRecords: c.totalRecords.value,
          errorMessage: c.errorMessage.value,
          onRefresh: () => c.fetchBids(resetPage: true),
          onLoadMore: () => c.fetchBids(resetPage: false),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
          emptyIcon: Icons.gavel_outlined,
          emptyTitle: 'No pending bids found',
          emptySubtitle: c.errorMessage.value.isEmpty
              ? 'Try modifying your search or click refresh.'
              : c.errorMessage.value,
          itemBuilder: (context, bid, index) => _BidCard(
            bid: bid,
            onOpenResponse: () => _openResponseBottomSheet(context, bid),
            onInterested: () => _handleMarkInterested(context, c, bid),
          ),
        ),
      );
    });
  }

  Future<void> _showFilterSortSheet(
    BuildContext context,
    BidPendingController c,
  ) async {
    final result = await CommonFilterSortSheet.show(
      context,
      columns: const [
        FilterColumn(
          label: 'Bid Number',
          field: 'bidNumber',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Trip Number',
          field: 'tripNumber',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Bid Type',
          field: 'bidType',
          type: ColumnDataType.dropdown,
          options: ['VEHICLE', 'EQUIPMENT', 'HANDLER'],
        ),
        FilterColumn(
          label: 'Status',
          field: 'supplierStatus',
          type: ColumnDataType.dropdown,
          options: [
            'Cancelled',
            'Responded',
            'Quotation Received',
            'Recreated',
            'Created',
            'Selected',
          ],
        ),
        FilterColumn(
          label: 'Mode',
          field: 'mode',
          type: ColumnDataType.dropdown,
          options: ['Road', 'Train', 'Air', 'Sea'],
        ),
        FilterColumn(
          label: 'Bid Date',
          field: 'bidDate',
          type: ColumnDataType.date,
        ),
        FilterColumn(
          label: 'Last Response Date',
          field: 'lastResponseDate',
          type: ColumnDataType.date,
        ),
      ],
      initialFilters: c.activeFilters,
      sortOptions: const [
        SortOption(label: 'Trip Number', value: 'tripNumber'),
        SortOption(label: 'Bid Number', value: 'bidNumber'),
        SortOption(label: 'Bid Type', value: 'bidType'),
        SortOption(label: 'Asking Price', value: 'askingPrice'),
        SortOption(label: 'Bid Date', value: 'bidDate'),
        SortOption(label: 'Last Response Date', value: 'lastResponseDate'),
        SortOption(label: 'Status', value: 'supplierStatus'),
      ],
      initialSortBy: c.sortBy.value,
      initialSortOrder: c.sortOrder.value,
    );

    if (result != null) {
      c.activeFilters.assignAll(result.filters);
      c.sortBy.value = result.sortBy;
      c.sortOrder.value = result.sortOrder;
      c.fetchBids(resetPage: true);
    }
  }

  void _handleMarkInterested(
    BuildContext context,
    BidPendingController c,
    BidListItem bid,
  ) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    final error = await c.markAsInterested(bid);

    if (context.mounted) {
      Navigator.of(context).pop(); // Dismiss loading indicator
    }

    if (error != null) {
      Get.snackbar(
        'Error',
        error,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } else {
      Get.snackbar(
        'Success',
        'Marked as interested successfully.',
        backgroundColor: const Color(0xFF059669),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    }
  }
}
