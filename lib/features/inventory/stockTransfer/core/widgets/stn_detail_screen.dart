import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/features/inventory/stockTransfer/core/models/stn_shared_models.dart';
import 'package:transportation/features/inventory/stockTransfer/core/widgets/stn_detail_widgets.dart';

/// Centralized, unified STN Detail View Screen.
/// Replaces duplicated detail sheets across generateStn, dispatchStn, dispatchedStn, receiveStn, and receivedStn.
class StnDetailScreen extends StatefulWidget {
  final String stnId;
  final String appBarTitle;
  final String categoryTag;
  final String lineItemsHeaderLabel;
  final RxBool isLoadingDetails;
  final Rxn<StnItem> selectedItemDetails;
  final RxString? detailsErrorMessage;
  final Future<void> Function(String id) onFetchDetails;
  final Widget? Function(BuildContext context, StnItem item)? bottomActionBuilder;

  const StnDetailScreen({
    super.key,
    required this.stnId,
    required this.isLoadingDetails,
    required this.selectedItemDetails,
    required this.onFetchDetails,
    this.detailsErrorMessage,
    this.appBarTitle = 'Stock Transfer Details',
    this.categoryTag = 'INVENTORY • STOCK TRANSFER',
    this.lineItemsHeaderLabel = 'LINE ITEMS',
    this.bottomActionBuilder,
  });

  @override
  State<StnDetailScreen> createState() => _StnDetailScreenState();
}

class _StnDetailScreenState extends State<StnDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onFetchDetails(widget.stnId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;

    return Obx(() {
      if (widget.isLoadingDetails.value) {
        return CommonCustomDetailsPage(
          appBarTitle: widget.appBarTitle,
          body: const SizedBox(
            height: 300,
            child: Center(child: CircularProgressIndicator()),
          ),
        );
      }

      final item = widget.selectedItemDetails.value;
      if (item == null) {
        final errorMsg = (widget.detailsErrorMessage?.value.isNotEmpty ?? false)
            ? widget.detailsErrorMessage!.value
            : 'Failed to load stock transfer details';

        return CommonCustomDetailsPage(
          appBarTitle: widget.appBarTitle,
          body: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 48.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline_rounded, color: Colors.red, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    errorMsg,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => widget.onFetchDetails(widget.stnId),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      final stnNo = item.stnNo.isEmpty ? widget.appBarTitle : item.stnNo;
      final bottomAction = widget.bottomActionBuilder?.call(context, item);

      return CommonCustomDetailsPage(
        appBarTitle: widget.appBarTitle,
        padding: const EdgeInsets.all(16),
        bottomAction: bottomAction,
        children: [
          // 1. Reference Header
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.categoryTag.toUpperCase(),
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 9.5,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stnNo,
                          style: TextStyle(
                            color: primaryColor,
                            fontWeight: FontWeight.w900,
                            fontSize: 20,
                            letterSpacing: -0.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (item.itemGroup.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            'Item Group: ${item.itemGroup}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (item.status.isNotEmpty) CommonCardBadge.status(item.status),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 2. Transfer Location & Store
          StnDetailSectionCard(
            title: 'LOCATION & STORE DETAILS',
            children: [
              StnDetailRow('From Location', item.fromLocation.isEmpty ? '—' : item.fromLocation, Icons.location_on_outlined),
              StnDetailRow('From Store', item.fromStore.isEmpty ? '—' : item.fromStore, Icons.storefront_outlined),
              StnDetailRow('To Location', item.toLocation.isEmpty ? '—' : item.toLocation, Icons.flag_outlined),
              StnDetailRow('To Store', item.toStore.isEmpty ? '—' : item.toStore, Icons.store_outlined, isLast: true),
            ],
          ),
          const SizedBox(height: 16),

          // 3. Timelines Card
          StnDetailSectionCard(
            title: 'TIMELINES & AUDIT',
            children: [
              StnDetailRow('Transfer Date', formatStnDateTime(item.stockTransferDate), Icons.calendar_today_outlined),
              if (item.dispatchDate != null && item.dispatchDate!.isNotEmpty)
                StnDetailRow('Dispatch Date', formatStnDateTime(item.dispatchDate), Icons.local_shipping_outlined),
              if (item.receiveDate != null && item.receiveDate!.isNotEmpty)
                StnDetailRow('Receive Date', formatStnDateTime(item.receiveDate), Icons.event_available_outlined),
              StnDetailRow('Created At', formatStnDateTime(item.createdAt), Icons.access_time),
              StnDetailRow('Created By', item.createdBy.isEmpty ? '—' : item.createdBy, Icons.person_outline, isLast: true),
            ],
          ),

          // 4. Reason & Remarks (if available)
          if (item.reason.isNotEmpty || item.remarks.isNotEmpty) ...[
            const SizedBox(height: 16),
            StnDetailSectionCard(
              title: 'REASON & REMARKS',
              children: [
                if (item.reason.isNotEmpty)
                  StnDetailRow('Reason', item.reason, Icons.help_outline, isLast: item.remarks.isEmpty),
                if (item.remarks.isNotEmpty)
                  StnDetailRow('Remarks', item.remarks, Icons.comment_outlined, isLast: true),
              ],
            ),
          ],
          const SizedBox(height: 16),

          // 5. Line Items Card
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${widget.lineItemsHeaderLabel.toUpperCase()} (${item.lines.length})',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              if (item.lines.isEmpty)
                const CommonCard(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: Text('No line items found for this transfer.')),
                  ),
                )
              else
                ...item.lines.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final line = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildLineCard(context, idx + 1, line, theme),
                  );
                }),
            ],
          ),
          const SizedBox(height: 24),
        ],
      );
    });
  }

  Widget _buildLineCard(BuildContext context, int index, StnLine line, ThemeData theme) {
    final titleName = line.itemNameCode.isNotEmpty
        ? line.itemNameCode
        : (line.itemName.isNotEmpty ? line.itemName : 'Line Item #$index');

    final reqSerials = line.serialNumbers;
    final dispSerials = line.dispatchSerialNumbers;
    final recSerials = line.receiveSerialNumbers;

    return CommonCard(
      header: CommonCardHeader(
        title: titleName,
        titleFontSize: 14,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
      bodyPadding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (line.itemSubGroup.isNotEmpty) ...[
            Text(
              'Sub Group: ${line.itemSubGroup}',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
          ],
          // Metrics Row
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('REQUESTED', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurfaceVariant)),
                    const SizedBox(height: 2),
                    Text('${line.requestedQty} ${line.uom}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      line.availableQty > 0 ? 'AVAILABLE' : 'DISPATCHED',
                      style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      line.availableQty > 0 ? '${line.availableQty} ${line.uom}' : '${line.dispatchedQty} ${line.uom}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('RECEIVED', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurfaceVariant)),
                    const SizedBox(height: 2),
                    Text('${line.receivedQty} ${line.uom}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: theme.primaryColor)),
                  ],
                ),
              ),
            ],
          ),
          if (line.serialNumber || reqSerials.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildSerialChip(
              context,
              title: 'REQUESTED SERIALS (${reqSerials.length})',
              serials: reqSerials,
              itemName: titleName,
              color: theme.primaryColor,
            ),
          ],
          if (dispSerials.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildSerialChip(
              context,
              title: 'DISPATCHED SERIALS (${dispSerials.length})',
              serials: dispSerials,
              itemName: titleName,
              color: Colors.green,
            ),
          ],
          if (recSerials.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildSerialChip(
              context,
              title: 'RECEIVED SERIALS (${recSerials.length})',
              serials: recSerials,
              itemName: titleName,
              color: Colors.indigo,
            ),
          ],
          if (line.remarks != null && line.remarks!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Remarks: ${line.remarks}',
              style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSerialChip(
    BuildContext context, {
    required String title,
    required List<String> serials,
    required String itemName,
    required Color color,
  }) {
    return InkWell(
      onTap: () => _showSerialsDialog(context, serials, itemName, title: title),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.qr_code_rounded, size: 16, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 12, color: color),
          ],
        ),
      ),
    );
  }

  void _showSerialsDialog(
    BuildContext context,
    List<String> serials,
    String itemName, {
    String title = 'Serial Numbers',
  }) {
    showCommonFormDialog(
      context: context,
      title: title,
      badgeText: ' ',
      barrierDismissible: true,
      showFooter: false,
      content: serials.isEmpty
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'No serial numbers available',
                  style: TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ),
            )
          : GridView.builder(
              shrinkWrap: true,
              itemCount: serials.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 3.5,
              ),
              itemBuilder: (context, index) {
                final sn = serials[index];
                return Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
                    ),
                  ),
                  child: Text(
                    sn,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                );
              },
            ),
    );
  }
}
