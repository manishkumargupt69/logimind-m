import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/routes/app_routes.dart';
import 'job_sheet_details_screen.dart';
import '../controllers/job_sheet_controller.dart';
import '../models/job_sheet_models.dart';
import 'package:transportation/core/widgets/widgets.dart';

class JobSheetScreen extends GetView<JobSheetController> {
  const JobSheetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSorted = controller.sortBy.value.isNotEmpty && controller.sortBy.value != 'createdAt';
      final hasActiveFilters = controller.activeFilters.isNotEmpty;
      final isFilterSortActive = isSorted || hasActiveFilters;

      final count = controller.totalRecords.value > 0
          ? controller.totalRecords.value
          : controller.jobSheets.length;

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        title: 'Job Sheets',
        subtitle: 'Total $count job sheets',
        showSearch: true,
        isSearchActive: controller.searchQuery.value.isNotEmpty,
        onSearchClosed: () {
          controller.searchQuery.value = '';
          controller.isSearchVisible.value = false;
        },
        searchBar: CommonSearchBar(
          hintText: 'Search by Job Sheet No. or Vehicle...',
          initialValue: controller.searchQuery.value,
          onSearch: (val) {
            controller.searchQuery.value = val;
          },
        ),
        showFilterSort: true,
        isFilterSortActive: isFilterSortActive,
        onFilterSortPressed: () => _showFilterSortSheet(context),
        showRefresh: true,
        onRefresh: controller.refreshList,
        floatingActionButton: GradientFloatingActionButton(
          label: 'Create',
          onTap: () async {
            await Get.toNamed(AppRoutes.jobSheetForm);
            controller.fetch(reset: true);
          },
        ),
        body: CommonPagedListView<JobSheetRecord>(
          controller: controller,
          items: controller.filteredJobSheets,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
          emptyIcon: Icons.build_circle_outlined,
          emptyTitle: 'No Job Sheets found',
          emptySubtitle: controller.errorMessage.value.isEmpty
              ? 'Try modifying your search or click refresh.'
              : controller.errorMessage.value,
          itemBuilder: (context, item, index) => _JobSheetCard(
            record: item,
            onInfo: () => _showJobSheetInfoDialog(context, item.id),
            onCancel: () => _showCancelJobSheetDialog(context, item.id),
            onOperationallyClose: () => _showOperationallyCloseDialog(context, item.id),
          ),
        ),
      );
    });
  }

  void _showOperationallyCloseDialog(BuildContext context, String jobSheetId) async {
    // Show a loading dialog first
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    final details = await controller.fetchJobSheetDetails(jobSheetId);
    Navigator.of(context).pop(); // Dismiss loading indicator

    if (details == null) {
      Get.snackbar(
        'Error',
        'Could not fetch Job Sheet details.',
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP, // Show at the top
      );
      return;
    }

    final jobNo = details['jobSheetNumber']?.toString() ?? '—';
    final vehicleNo = details['vehicleNumber']?.toString() ?? '—';
    final materialsList = details['materialRequirements'] as List? ?? [];

    // Temporary controllers for consumed qty fields
    final Map<String, TextEditingController> consumedControllers = {};
    for (var m in materialsList) {
      final reqId = m['id']?.toString() ?? '';
      final issued = m['issuedQty'] ?? 0;
      consumedControllers[reqId] = TextEditingController(text: issued.toString());
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final theme = Theme.of(context);

        Widget buildTableCell(String text, {bool isHeader = false, Alignment alignment = Alignment.centerLeft}) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
            child: Align(
              alignment: alignment,
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
                  color: isHeader ? const Color(0xFF475569) : const Color(0xFF1E293B),
                ),
              ),
            ),
          );
        }

        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
              maxWidth: MediaQuery.of(context).size.width * 0.95,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header (Matching Brand Theme)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: theme.primaryColor, // Matching brand primary color
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Operationally Close Job Sheet',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Colors.white,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, size: 16, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),

                // Body content
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Metadata card
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: RichText(
                                  text: TextSpan(
                                    style: const TextStyle(fontSize: 11, color: Colors.black87),
                                    children: [
                                      const TextSpan(text: 'Job Sheet No: ', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                                      TextSpan(text: jobNo, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                                    ],
                                  ),
                                ),
                              ),
                              Expanded(
                                child: RichText(
                                  text: TextSpan(
                                    style: const TextStyle(fontSize: 11, color: Colors.black87),
                                    children: [
                                      const TextSpan(text: 'Vehicle: ', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                                      TextSpan(text: vehicleNo, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        const Text(
                          'Material Requirements',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 10),

                        if (materialsList.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
                            child: Center(
                              child: Text(
                                'No material requirements mapped.',
                                style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
                              ),
                            ),
                          )
                        else
                          Table(
                            columnWidths: const {
                              0: FlexColumnWidth(0.8),  // #
                              1: FlexColumnWidth(3.0),  // Material Name
                              2: FlexColumnWidth(1.2),  // UOM
                              3: FlexColumnWidth(1.2),  // Issued
                              4: FlexColumnWidth(1.8),  // Consumed Qty Input
                            },
                            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                            children: [
                              // Table Header
                              TableRow(
                                decoration: const BoxDecoration(
                                  border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1.5)),
                                ),
                                children: [
                                  buildTableCell('#', isHeader: true),
                                  buildTableCell('Material', isHeader: true),
                                  buildTableCell('UOM', isHeader: true),
                                  buildTableCell('Issued', isHeader: true, alignment: Alignment.center),
                                  buildTableCell('Consumed', isHeader: true, alignment: Alignment.center),
                                ],
                              ),
                              // Table Rows
                              ...materialsList.asMap().entries.map((entry) {
                                final idx = entry.key;
                                final m = entry.value;
                                final reqId = m['id']?.toString() ?? '';
                                final itemName = m['item']?['itemName']?.toString() ?? m['item']?['itemCode']?.toString() ?? '—';
                                final uom = m['uom']?.toString() ?? m['item']?['uom']?.toString() ?? 'Each';
                                final issuedQty = m['issuedQty'] ?? 0;

                                return TableRow(
                                  decoration: const BoxDecoration(
                                    border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
                                  ),
                                  children: [
                                    buildTableCell('${idx + 1}'),
                                    buildTableCell(itemName),
                                    buildTableCell(uom),
                                    buildTableCell(issuedQty.toString(), alignment: Alignment.center),
                                    // Consumed Input Field
                                    Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                                      child: SizedBox(
                                        height: 32,
                                        child: TextField(
                                          controller: consumedControllers[reqId],
                                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                          decoration: InputDecoration(
                                            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                                            border: OutlineInputBorder(
                                              borderRadius: BorderRadius.circular(6),
                                              borderSide: BorderSide(color: Colors.grey.shade300),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderRadius: BorderRadius.circular(6),
                                              borderSide: BorderSide(color: theme.primaryColor, width: 1.5), // Matching theme border
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),

                // Dialog Footer Action Row
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Cancel Button
                      OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        ),
                        child: Text(
                          'Cancel',
                          style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Close Operationally Button
                      ElevatedButton(
                        onPressed: () async {
                          // Construct payloads (sends int if whole number, else double)
                          final materialsPayload = materialsList.map((m) {
                            final reqId = m['id']?.toString() ?? '';
                            final valStr = consumedControllers[reqId]?.text ?? '0';
                            final qtyDouble = double.tryParse(valStr) ?? 0.0;
                            final qty = qtyDouble == qtyDouble.toInt() ? qtyDouble.toInt() : qtyDouble;
                            return {
                              "materialRequestId": reqId,
                              "consumedQty": qty,
                            };
                          }).toList();

                          final success = await controller.closeJobSheetOperationally(
                            jobSheetId,
                            materialsPayload,
                          );

                          if (success) {
                            Navigator.of(context).pop(); // Close dialog on success
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.primaryColor, // Matching brand primary color
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        ),
                        child: const Text('Close Operationally', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showCancelJobSheetDialog(BuildContext context, String jobSheetId) async {
    // Show a loading dialog first
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    final details = await controller.fetchJobSheetDetails(jobSheetId);
    Navigator.of(context).pop(); // Dismiss loading indicator

    if (details == null) {
      Get.snackbar(
        'Error',
        'Could not fetch Job Sheet details.',
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    final jobNo = details['jobSheetNumber']?.toString() ?? '—';
    final vehicleNo = details['vehicleNumber']?.toString() ?? '—';
    final remarksCtrl = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;

        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
              maxWidth: MediaQuery.of(context).size.width * 0.95,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade600,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Cancel Job Sheet',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Colors.white,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, size: 16, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),

                // Body content
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  style: const TextStyle(fontSize: 11, color: Colors.black87),
                                  children: [
                                    const TextSpan(text: 'Job Sheet No: ', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                                    TextSpan(text: jobNo, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                                  ],
                                ),
                              ),
                            ),
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  style: const TextStyle(fontSize: 11, color: Colors.black87),
                                  children: [
                                    const TextSpan(text: 'Vehicle: ', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                                    TextSpan(text: vehicleNo, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Text(
                              'REMARKS',
                              style: TextStyle(
                                color: colorScheme.primary,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const Text(
                              ' *',
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: remarksCtrl,
                          maxLines: 3,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Enter Remarks',
                            hintStyle: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 14,
                            ),
                            contentPadding: const EdgeInsets.all(16),
                            filled: true,
                            fillColor: Colors.white,
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: Colors.grey.shade300,
                                width: 1.0,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: colorScheme.primary,
                                width: 1.4,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Dialog Footer Action Row
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Cancel Button
                      OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        ),
                        child: Text(
                          'Cancel',
                          style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Confirm Cancel Button
                      ElevatedButton(
                        onPressed: () async {
                          final remarks = remarksCtrl.text.trim();
                          if (remarks.isEmpty) {
                            showCommonDialog(
                              title: 'Required Field',
                              message: 'Remarks selection is required.',
                              isError: true,
                            );
                            return;
                          }
                          final success = await controller.cancelJobSheet(
                            jobSheetId,
                            remarks,
                          );
                          if (success) {
                            Navigator.of(context).pop(); // Close dialog on success
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade600,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        ),
                        child: const Text('Confirm Cancel', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showFilterSortSheet(BuildContext context) async {
    final result = await CommonFilterSortSheet.show(
      context,
      columns: const [
        FilterColumn(
          label: 'Job Sheet Number',
          field: 'jobSheetNumber',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Vehicle Number',
          field: 'vehicleNumber',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Workshop Type',
          field: 'workshopType',
          type: ColumnDataType.dropdown,
          options: ['OWN', 'VENDOR'],
        ),
        FilterColumn(
          label: 'Driver Name',
          field: 'driverName',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Vehicle In Date',
          field: 'vehicleInDate',
          type: ColumnDataType.date,
        ),
        FilterColumn(
          label: 'Created Date',
          field: 'createdAt',
          type: ColumnDataType.date,
        ),
      ],
      initialFilters: controller.activeFilters,
      sortOptions: const [
        SortOption(label: 'Job Sheet Number', value: 'jobSheetNumber'),
        SortOption(label: 'Vehicle Number', value: 'vehicleNumber'),
        SortOption(label: 'Workshop Type', value: 'workshopType'),
        SortOption(label: 'Vehicle In Date', value: 'vehicleInDate'),
        SortOption(label: 'Created Date', value: 'createdAt'),
        SortOption(label: 'Status', value: 'status.codeValue'),
      ],
      initialSortBy: controller.sortBy.value,
      initialSortOrder: controller.sortOrder.value,
    );

    if (result != null) {
      controller.activeFilters.assignAll(result.filters);
      controller.sortBy.value = result.sortBy;
      controller.sortOrder.value = result.sortOrder;
      controller.fetch(reset: true);
    }
  }

  void _showJobSheetInfoDialog(BuildContext context, String jobSheetId) async {
    // Show a loading dialog first
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    final details = await controller.fetchJobSheetDetails(jobSheetId);
    Navigator.of(context).pop(); // Dismiss loading indicator

    if (details == null) {
      Get.snackbar(
        'Error',
        'Could not fetch Job Sheet details.',
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    final jobNo = details['jobSheetNumber']?.toString() ?? '—';
    final vehicleNo = details['vehicleNumber']?.toString() ?? '—';
    List mechanicsList = details['mechanics'] as List? ?? [];
    if (mechanicsList.isEmpty && details['preventiveMaintenances'] is List) {
      final pms = details['preventiveMaintenances'] as List;
      final extractedMechs = <Map<String, dynamic>>[];
      for (final pm in pms) {
        if (pm is Map && pm['mechanics'] is List) {
          for (final m in pm['mechanics']) {
            if (m is Map) {
              extractedMechs.add(Map<String, dynamic>.from(m));
            }
          }
        }
      }
      mechanicsList = extractedMechs;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final theme = Theme.of(context);

        Widget buildWorkStatusBadge(String status) {
          Color bg = const Color(0xFFFEF3C7); // soft yellow
          Color fg = const Color(0xFFD97706);
          if (status.toLowerCase() == 'pending') {
            bg = const Color(0xFFD1FAE5); // soft green
            fg = const Color(0xFF059669);
          } else if (status.toLowerCase() == 'completed') {
            bg = const Color(0xFFDBEAFE); // soft blue
            fg = const Color(0xFF2563EB);
          }
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: fg,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          );
        }

        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
              maxWidth: MediaQuery.of(context).size.width * 0.95,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header (Matching Brand Theme)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: theme.primaryColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'jobSheet info',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Colors.white,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, size: 16, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),

                // Body content
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Metadata header (plain text Row like Cancel dialog)
                        Row(
                          children: [
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  style: const TextStyle(fontSize: 12, color: Colors.black87),
                                  children: [
                                    const TextSpan(text: 'Job Sheet No: ', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                                    TextSpan(text: jobNo, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                                  ],
                                ),
                              ),
                            ),
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  style: const TextStyle(fontSize: 12, color: Colors.black87),
                                  children: [
                                    const TextSpan(text: 'Vehicle: ', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                                    TextSpan(text: vehicleNo, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Section Title: Mechanics
                        Row(
                          children: [
                            const Icon(Icons.people_outline, size: 18, color: Colors.blueGrey),
                            const SizedBox(width: 6),
                            const Text(
                              'Mechanics',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade100,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                mechanicsList.length.toString(),
                                style: TextStyle(
                                  color: Colors.blue.shade800,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Cards content
                        if (mechanicsList.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
                            child: Center(
                              child: Text(
                                'No mechanics mapped.',
                                style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
                              ),
                            ),
                          )
                        else
                          Column(
                            children: mechanicsList.asMap().entries.map((entry) {
                              final idx = entry.key;
                              final m = entry.value;
                              
                              final name = m['name']?.toString() ?? '—';
                              final workItem = m['workItem']?['itemName']?.toString() ?? m['workItem']?['nameCode']?.toString() ?? '—';
                              final status = m['status']?['codeValue']?.toString() ?? '—';
                              final start = m['startDate']?.toString() ?? '—';
                              final end = m['endDate']?.toString() ?? '—';

                              // Build initials for avatar
                              String initials = '—';
                              final parts = name.trim().split(' ');
                              if (parts.length >= 2) {
                                initials = (parts[0][0] + parts[1][0]).toUpperCase();
                              } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
                                initials = parts[0][0].toUpperCase();
                              }

                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x40091E42),
                                      blurRadius: 8,
                                      spreadRadius: -2,
                                      offset: Offset(0, 4),
                                    ),
                                    BoxShadow(
                                      color: Color(0x14091E42),
                                      blurRadius: 0,
                                      spreadRadius: 1,
                                      offset: Offset(0, 0),
                                    ),
                                  ],
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 16,
                                            backgroundColor: const Color(0xFFE8EEFB),
                                            child: Text(
                                              initials,
                                              style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF4A68D6),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  name,
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.bold,
                                                    color: Color(0xFF1E293B),
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  'Mechanic #${idx + 1}',
                                                  style: const TextStyle(
                                                    fontSize: 9,
                                                    color: Colors.grey,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          buildWorkStatusBadge(status),
                                        ],
                                      ),
                                      const Divider(height: 16, color: Color(0xFFF1F5F9)),
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Icon(Icons.build_circle_outlined, size: 14, color: Colors.blueGrey),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: RichText(
                                              text: TextSpan(
                                                style: const TextStyle(fontSize: 11, color: Colors.black87),
                                                children: [
                                                  const TextSpan(text: 'Assigned Work: ', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                                                  TextSpan(text: workItem, style: const TextStyle(fontWeight: FontWeight.w500, color: Color(0xFF1E293B))),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Row(
                                              children: [
                                                const Icon(Icons.play_arrow_outlined, size: 14, color: Colors.blueGrey),
                                                const SizedBox(width: 4),
                                                RichText(
                                                  text: TextSpan(
                                                    style: const TextStyle(fontSize: 11, color: Colors.black87),
                                                    children: [
                                                      const TextSpan(text: 'Start: ', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                                                      TextSpan(text: start, style: const TextStyle(fontWeight: FontWeight.w500)),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Expanded(
                                            child: Row(
                                              children: [
                                                const Icon(Icons.stop_outlined, size: 14, color: Colors.blueGrey),
                                                const SizedBox(width: 4),
                                                RichText(
                                                  text: TextSpan(
                                                    style: const TextStyle(fontSize: 11, color: Colors.black87),
                                                    children: [
                                                      const TextSpan(text: 'End: ', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                                                      TextSpan(text: end, style: const TextStyle(fontWeight: FontWeight.w500)),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                      ],
                    ),
                  ),
                ),

                // Dialog Footer Action Row
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Close Button
                      ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                        ),
                        child: const Text('Close', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _JobSheetCard extends StatelessWidget {
  final JobSheetRecord record;
  final VoidCallback? onOperationallyClose;
  final VoidCallback? onCancel;
  final VoidCallback? onInfo;

  const _JobSheetCard({
    required this.record,
    this.onOperationallyClose,
    this.onCancel,
    this.onInfo,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = Get.find<JobSheetController>();

    // Fallbacks
    final vehicleNo = record.vehicleNumber != null && record.vehicleNumber!.isNotEmpty
        ? record.vehicleNumber!
        : 'Vehicle';

    // Parse created date
    String formattedDate = '';
    try {
      if (record.createdAt != null && record.createdAt!.isNotEmpty) {
        final parsed = DateTime.parse(record.createdAt!);
        formattedDate = DateFormat('dd/MM/yyyy').format(parsed);
      }
    } catch (_) {
      formattedDate = record.createdAt ?? '';
    }

    // Format location
    final String locationText = record.locationName != null && record.locationName!.isNotEmpty
        ? record.locationName!
        : 'Location';

    // Parse Supervisor name and code
    final String rawSupervisor = record.supervisorName ?? '—';
    String supervisorNameText = rawSupervisor;
    String supervisorCodeText = '';
    if (rawSupervisor.contains('(')) {
      final parts = rawSupervisor.split('(');
      supervisorNameText = parts[0].trim();
      supervisorCodeText = '(${parts[1].trim()}';
      if (!supervisorCodeText.endsWith(')')) {
        supervisorCodeText += ')';
      }
    }

    // Parse Tyre Supervisor name and code
    final String rawTyreSupervisor = record.tyreSupervisor?['nameCode']?.toString() ??
        record.tyreSupervisor?['name']?.toString() ??
        '—';
    String tyreSupervisorNameText = rawTyreSupervisor;
    String tyreSupervisorCodeText = '';
    if (rawTyreSupervisor.contains('(')) {
      final parts = rawTyreSupervisor.split('(');
      tyreSupervisorNameText = parts[0].trim();
      tyreSupervisorCodeText = '(${parts[1].trim()}';
      if (!tyreSupervisorCodeText.endsWith(')')) {
        tyreSupervisorCodeText += ')';
      }
    }

    // Parse Out Date
    String formattedOutDate = '';
    try {
      if (record.vehicleOutDate != null && record.vehicleOutDate!.isNotEmpty) {
        final parsed = DateTime.parse(record.vehicleOutDate!);
        formattedOutDate = DateFormat('dd/MM/yyyy').format(parsed);
      }
    } catch (_) {
      formattedOutDate = record.vehicleOutDate ?? '';
    }

    // Append date to workshop text if it is OUTSIDE
    final String workshopText = record.workshopType == 'OUTSIDE'
        ? '${record.vendorName ?? 'OUTSIDE'}${formattedOutDate.isNotEmpty ? ' ($formattedOutDate)' : ''}'
        : (record.workshopType ?? 'OWN');

    final rawStatus = (record.status?['codeValue'] ??
        record.status?['codeDescription'] ??
        record.status?['name'] ??
        record.status?['status'] ??
        '')
        .toString()
        .trim()
        .toUpperCase();

    final isOperationallyClosed = rawStatus == 'OPERATIONALLY_CLOSED' ||
        rawStatus == 'OPERATIONALLY CLOSED' ||
        (rawStatus.contains('OPERATIONALLY') && rawStatus.contains('CLOSED'));

    final isDark = theme.brightness == Brightness.dark;

    return Obx(() {
      final isSelected = controller.selectedJobSheetId.value == record.id;
      return CommonCard(
        isSelected: isSelected,
        onLongPress: () {
          if (controller.selectedJobSheetId.value == record.id) {
            controller.selectedJobSheetId.value = '';
          } else {
            controller.selectedJobSheetId.value = record.id;
          }
        },
        onTap: () {
          if (controller.selectedJobSheetId.value.isEmpty) {
            showJobSheetDetailSheet(context, record);
            return;
          }
          if (controller.selectedJobSheetId.value.isNotEmpty) {
            if (controller.selectedJobSheetId.value == record.id) {
              controller.selectedJobSheetId.value = '';
            } else {
              controller.selectedJobSheetId.value = record.id;
            }
          }
        },
        header: CommonCardHeader(
          title: vehicleNo,
          date: formattedDate,
          subtitle: record.jobSheetNumber,
          actions: [
            PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              iconSize: 20,
              constraints: const BoxConstraints(),
              icon: const Icon(Icons.more_vert, size: 20, color: Color(0xFF64748B)),
              onSelected: (val) async {
                if (val == 'view') {
                  showJobSheetDetailSheet(context, record);
                } else if (val == 'edit') {
                  await Get.toNamed(AppRoutes.jobSheetForm, arguments: {
                    'id': record.id,
                    'status': record.status?['codeValue'] ?? '',
                  });
                  controller.fetch(reset: true);
                } else if (val == 'info') {
                  onInfo?.call();
                } else if (val == 'cancel') {
                  onCancel?.call();
                } else if (val == 'close') {
                  onOperationallyClose?.call();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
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
                if (!isOperationallyClosed)
                  const PopupMenuItem(
                    value: 'edit',
                    height: 38,
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 16, color: Color(0xFF5B30A6)),
                        SizedBox(width: 8),
                        Text('Edit Details', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                if (onInfo != null)
                  const PopupMenuItem(
                    value: 'info',
                    height: 38,
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, size: 16, color: Color(0xFFD97706)),
                        SizedBox(width: 8),
                        Text('Job Sheet Info', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                if (onCancel != null)
                  const PopupMenuItem(
                    value: 'cancel',
                    height: 38,
                    child: Row(
                      children: [
                        Icon(Icons.cancel_outlined, size: 16, color: Color(0xFFDC2626)),
                        SizedBox(width: 8),
                        Text('Cancel Job Sheet', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                if (onOperationallyClose != null)
                  const PopupMenuItem(
                    value: 'close',
                    height: 38,
                    child: Row(
                      children: [
                        Icon(Icons.check_circle_outline, size: 16, color: Color(0xFF047857)),
                        SizedBox(width: 8),
                        Text('Operationally Close', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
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
            // Row 1: Driver Name | Badges inline
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    record.driverName ?? '—',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF1E293B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 12),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CommonCardBadge.type(workshopText),
                    const SizedBox(width: 6),
                    CommonCardBadge.status(record.status?['codeValue'] ?? 'DRAFT'),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Row 2: Location (No Label) | Model
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    locationText,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF1E293B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 12),
                CommonCardMetaText(
                  label: 'MODEL',
                  value: record.vehicleModelName ?? '—',
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Row 3: KM Readings (3 columns with dividers)
            CommonCardStatsRow(
              items: [
                CommonCardStatItem(
                  label: 'CURRENT KM',
                  value: record.kmReading != null
                      ? '${NumberFormat('#,##,###').format(record.kmReading)} km'
                      : '—',
                ),
                CommonCardStatItem(
                  label: 'PREVIOUS KM',
                  value: record.prevKmReading != null
                      ? '${NumberFormat('#,##,###').format(record.prevKmReading)} km'
                      : '—',
                  alignment: CrossAxisAlignment.center,
                ),
                CommonCardStatItem(
                  label: 'RUN KM',
                  value: record.kmRun != null
                      ? '${NumberFormat('#,##,###').format(record.kmRun)} km'
                      : '—',
                  alignment: CrossAxisAlignment.end,
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Row 4: Supervisor | Tyre Supervisor (with trailing chevron)
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: CommonCardRow(
                    leftLabel: 'SUPERVISOR',
                    leftValue: supervisorCodeText.isNotEmpty
                        ? '$supervisorNameText $supervisorCodeText'
                        : supervisorNameText,
                    rightLabel: 'TYRE SUPERVISOR',
                    rightValue: tyreSupervisorCodeText.isNotEmpty
                        ? '$tyreSupervisorNameText $tyreSupervisorCodeText'
                        : tyreSupervisorNameText,
                    leftFlex: 3,
                    rightFlex: 2,
                    rightAlignRightColumn: true,
                    showDivider: false,
                    maxLines: 1,
                    valueFontSize: 12,
                  ),
                ),
                const SizedBox(width: 4),
                InkWell(
                  onTap: () => showJobSheetDetailSheet(context, record),
                  borderRadius: BorderRadius.circular(12),
                  child: const Padding(
                    padding: EdgeInsets.all(2.0),
                    child: Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}

void showJobSheetDetailSheet(BuildContext context, JobSheetRecord record) {
  Get.to(
    () => JobSheetDetailsScreen(
      jobSheet: record,
      appBarTitle: 'Job Sheet Details',
      category: 'FLEET MAINTENANCE',
    ),
  );
}