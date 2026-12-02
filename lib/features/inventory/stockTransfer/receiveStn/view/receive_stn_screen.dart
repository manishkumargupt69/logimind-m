import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/cards/common_card.dart';
import 'package:transportation/core/widgets/inputs/common_search_bar.dart';
import 'package:transportation/core/widgets/lists/common_paged_list_view.dart';
import 'package:transportation/core/widgets/pages/common_module_page.dart';
import 'package:transportation/features/inventory/stockTransfer/core/widgets/stn_detail_widgets.dart';
import 'package:transportation/features/inventory/stockTransfer/receiveStn/controller/receive_stn_controller.dart';
import 'package:transportation/features/inventory/stockTransfer/core/models/stn_shared_models.dart';
import 'package:transportation/features/inventory/stockTransfer/receiveStn/view/receive_stn_detail_page.dart';
import 'package:transportation/features/inventory/stockTransfer/receiveStn/view/widgets/receive_dialog.dart';

class ReceiveStnScreen extends GetView<ReceiveStnController> {
  const ReceiveStnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final totalRecords = controller.totalRecords.value > 0
          ? controller.totalRecords.value
          : controller.items.length;

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        title: 'Receive STN',
        subtitle: 'Total $totalRecords records',
        showSearch: true,
        isSearchActive: controller.query.value.isNotEmpty,
        onSearchClosed: () {
          controller.query.value = '';
          controller.refreshList();
        },
        searchBar: CommonSearchBar(
          hintText: 'Search by STN / Location / Store / Status...',
          initialValue: controller.query.value,
          onSearch: (val) {
            controller.query.value = val;
            controller.refreshList();
          },
          onClear: () {
            controller.query.value = '';
            controller.refreshList();
          },
        ),
        showRefresh: true,
        onRefresh: controller.refreshList,
        body: CommonPagedListView<StnItem>(
          controller: controller,
          emptyTitle: 'No pending receipt stock transfers found',
          emptyIcon: Icons.inventory_2_outlined,
          emptySubtitle: controller.errorMessage.value.isEmpty
              ? 'Try modifying your search or click refresh.'
              : controller.errorMessage.value,
          itemBuilder: (context, item, index) {
            return _PendingReceiptCard(item: item);
          },
        ),
      );
    });
  }
}

class _PendingReceiptCard extends StatelessWidget {
  final StnItem item;
  const _PendingReceiptCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final stnNo = item.stnNo.isEmpty ? 'STN' : item.stnNo;
    final transferDate = formatStnDateShort(item.stockTransferDate);
    final dispatchDate = formatStnDateShort(item.dispatchDate);
    final totalDispatched = item.totalDispatchedQty;
    final canReceive = (item.dispatchDate ?? '').trim().isNotEmpty &&
        (item.receiveDate ?? '').trim().isEmpty;

    return CommonCard(
      onTap: () => openStnReceivedPendingDetailSheet(context, item),
      header: CommonCardHeader(
        title: stnNo,
        leading: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(
                  child: Text(
                    stnNo,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : theme.primaryColor,
                      fontSize: 18.0,
                      letterSpacing: 0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$totalDispatched QTY',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Row(
              children: [
                Text(
                  item.itemGroup.isEmpty ? 'Stock Transfer' : item.itemGroup,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF64748B),
                    fontSize: 11.5,
                  ),
                ),
                if (item.status.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  CommonCardBadge.status(item.status),
                ],
              ],
            ),
          ],
        ),
        actions: [
          CommonCardMenuButton<String>(
            onSelected: (val) {
              if (val == 'view') {
                openStnReceivedPendingDetailSheet(context, item);
              } else if (val == 'receive') {
                ReceiveDialog.show(context, item.id);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem<String>(
                value: 'view',
                height: 38,
                child: Row(
                  children: [
                    Icon(Icons.visibility_outlined, size: 16, color: Color(0xFF1D4ED8)),
                    SizedBox(width: 8),
                    Text('View Details', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              if (canReceive)
                const PopupMenuItem<String>(
                  value: 'receive',
                  height: 38,
                  child: Row(
                    children: [
                      Icon(Icons.inventory_2_outlined, size: 16, color: Color(0xFF2E7D32)),
                      SizedBox(width: 8),
                      Text('Receive STN', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
      bodyPadding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // FROM -> TO Location Box
          StnFromToRouteBox(
            fromLocation: item.fromLocation,
            fromStore: item.fromStore,
            toLocation: item.toLocation,
            toStore: item.toStore,
          ),
          const SizedBox(height: 12),

          // Schedule Stats Row
          CommonCardStatsRow(
            items: [
              CommonCardStatItem(
                label: 'TRANSFER DATE',
                value: transferDate,
              ),
              CommonCardStatItem(
                label: 'DISPATCH DATE',
                value: dispatchDate,
                alignment: CrossAxisAlignment.end,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
