import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:marquee/marquee.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/routes/app_routes.dart';
import '../controllers/empty_trip_controller.dart';
import '../models/empty_trip_model.dart';
import 'empty_trip_detail_sheet.dart';

class EmptyTripListScreen extends GetView<EmptyTripController> {
  const EmptyTripListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() {
      final searchActive = controller.searchQuery.value.isNotEmpty;
      final isSorted = controller.sortBy.value.isNotEmpty && controller.sortBy.value != 'createdAt';
      final hasActiveFilters = controller.activeFilters.isNotEmpty;
      final isFilterSortActive = isSorted || hasActiveFilters;

      final count = controller.totalRecords.value > 0
          ? controller.totalRecords.value
          : controller.emptyTripList.length;

      return CommonModulePage(
        backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
        title: 'empty_trip'.tr,
        subtitle: 'Total $count records',
        showSearch: true,
        isSearchActive: searchActive,
        onSearchClosed: () {
          controller.searchQuery.value = '';
          controller.refreshList();
        },
        searchBar: CommonSearchBar(
          hintText: 'Search by trip#, source or destination...',
          initialValue: controller.searchQuery.value,
          onSearch: (val) {
            controller.searchQuery.value = val;
            controller.refreshList();
          },
          onClear: () {
            controller.searchQuery.value = '';
            controller.refreshList();
          },
        ),
        showFilterSort: true,
        isFilterSortActive: isFilterSortActive,
        onFilterSortPressed: () => _showFilterSortSheet(context),
        showRefresh: true,
        onRefresh: controller.refreshList,
        floatingActionButton: FloatingActionButton(
          heroTag: 'empty_trip_add_fab',
          onPressed: () {
            controller.resetForm(forceClear: true);
            controller.fetchFormData();
            Get.toNamed(AppRoutes.emptyTripForm, arguments: {"type": "NEW"});
          },
          backgroundColor: theme.primaryColor,
          elevation: 4,
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
        ),
        body: CommonPagedListView<EmptyTripModel>(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 80),
          emptyIcon: Icons.assignment_late_outlined,
          emptyTitle: 'no_empty_trips_found'.tr,
          emptySubtitle: searchActive || isFilterSortActive
              ? 'Try adjusting your search or filter criteria.'
              : 'Try searching another keyword or click refresh.',
          emptyAction: searchActive || isFilterSortActive
              ? OutlinedButton(
                  onPressed: () {
                    controller.searchQuery.value = '';
                    controller.resetFilters();
                  },
                  child: const Text('Clear Filters'),
                )
              : null,
          itemBuilder: (context, trip, index) => _EmptyTripCard(trip: trip),
        ),
      );
    });
  }

  Future<void> _showFilterSortSheet(BuildContext context) async {
    final result = await CommonFilterSortSheet.show(
      context,
      columns: const [
        FilterColumn(
          label: 'Trip Number',
          field: 'tripNumber',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Source',
          field: 'source',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Destination',
          field: 'destination',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Route Name',
          field: 'routeName',
          type: ColumnDataType.text,
        ),
        FilterColumn(
          label: 'Status',
          field: 'status.codeValue',
          type: ColumnDataType.dropdown,
          options: ['CREATED', 'RELEASED', 'STARTED', 'COMPLETED', 'CANCELLED'],
        ),
        FilterColumn(
          label: 'Ownership Type',
          field: 'ownershipType',
          type: ColumnDataType.dropdown,
          options: ['Own', 'Market', 'Attached'],
        ),
      ],
      initialFilters: controller.activeFilters,
      sortOptions: const [
        SortOption(label: 'Created Date', value: 'createdAt'),
        SortOption(label: 'Trip Number', value: 'tripNumber'),
        SortOption(label: 'Source', value: 'source'),
        SortOption(label: 'Destination', value: 'destination'),
      ],
      initialSortBy: controller.sortBy.value,
      initialSortOrder: controller.sortOrder.value,
    );

    if (result != null) {
      controller.applyFilterSort(
        filters: result.filters,
        newSortBy: result.sortBy,
        newSortOrder: result.sortOrder,
      );
    }
  }
}

class _EmptyTripCard extends StatelessWidget {
  final EmptyTripModel trip;
  const _EmptyTripCard({required this.trip});

  void _showDateTimeDialog(BuildContext context, String id, String title, Function(DateTime, String) onConfirm, {DateTime? initialDate}) {
    Get.dialog(
      _DateTimeDialogContent(
        title: title,
        initialDate: initialDate,
        onConfirm: onConfirm,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final scheme = theme.colorScheme;
    final c = Get.find<EmptyTripController>();
    final id = trip.id;

    final tripNo = trip.displayTitle;
    final vehicle = trip.vehicleNumber;
    final driver = trip.driverName;
    final tripSheetNo = trip.tripSheetNumber;
    final source = trip.source ?? '—';
    final destination = trip.destination ?? '—';
    final routeName = trip.routeName ?? '—';
    final status = trip.statusCode;

    final startDate = _fmtDate(trip.startDate ?? '');
    final endDate = _fmtDate(trip.endDate ?? '');
    final ownershipType = trip.ownershipType ?? '—';

    final statusLower = status.toLowerCase();
    final bool canSetStart = statusLower == 'created' || statusLower == 'released';
    final bool canSetEnd = statusLower == 'started';
    final bool showEdit = statusLower == 'created' || statusLower == 'released' || statusLower == 'pending';
    final bool showCancel = statusLower == 'created' || statusLower == 'released' || statusLower == 'pending' || statusLower == 'started';
    final bool showRelease = statusLower == 'created';

    final displayTitle = tripNo;
    final displaySubtitle = (vehicle != '—' && vehicle.isNotEmpty) ? tripSheetNo : tripNo;

    final hasStartDate = startDate != '-' && startDate != '—' && startDate.isNotEmpty;
    final hasEndDate = endDate != '-' && endDate != '—' && endDate.isNotEmpty;
    final hasDates = hasStartDate || hasEndDate;

    return CommonCard(
      onTap: () {
        c.fetchDetails(id);
        showEmptyTripDetailSheet(context);
      },
      header: CommonCardHeader(
        title: displayTitle,
        leading: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    displayTitle,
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
              ],
            ),
            const SizedBox(height: 3),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  Text(
                    displaySubtitle,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF64748B),
                      fontSize: 11.5,
                    ),
                  ),
                  if (ownershipType != '—' && ownershipType.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    CommonCardBadge.type(ownershipType),
                  ],
                  if (status.isNotEmpty && status != '—') ...[
                    const SizedBox(width: 6),
                    CommonCardBadge.status(status),
                  ],
                ],
              ),
            ),
          ],
        ),
        actions: [
          CommonCardMenuButton<String>(
            onSelected: (val) {
              if (val == 'view') {
                c.fetchDetails(id);
                showEmptyTripDetailSheet(context);
              } else if (val == 'set_start') {
                final existingStr = trip.startDate;
                DateTime? initial;
                if (existingStr != null && existingStr != '—' && existingStr != '-') {
                  try {
                    initial = DateTime.parse(existingStr).toLocal();
                  } catch (_) {}
                }
                _showDateTimeDialog(context, id, 'set_start_date'.tr, (d, r) => c.setTripStartDate(id, d, r), initialDate: initial);
              } else if (val == 'set_end') {
                final existingStr = trip.endDate;
                DateTime? initial;
                if (existingStr != null && existingStr != '—' && existingStr != '-') {
                  try {
                    initial = DateTime.parse(existingStr).toLocal();
                  } catch (_) {}
                }
                _showDateTimeDialog(context, id, 'set_end_date'.tr, (d, r) => c.setTripEndDate(id, d, r), initialDate: initial);
              } else if (val == 'edit') {
                c.setEditData(trip);
              } else if (val == 'release') {
                showCommonDialog(
                  title: 'Release Trip',
                  message: 'Are you sure you want to release the trip?',
                  confirmText: 'Release',
                  onConfirm: () => c.releaseTrip(id),
                );
              } else if (val == 'cancel') {
                showCommonDialog(
                  title: 'Cancel Trip',
                  message: 'Are you sure you want to cancel the trip?',
                  confirmText: 'Cancel',
                  isError: true,
                  onConfirm: () => c.cancelTrip(id),
                );
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'view',
                height: 38,
                child: Row(
                  children: [
                    const Icon(Icons.visibility_outlined, size: 16, color: Color(0xFF1D4ED8)),
                    const SizedBox(width: 8),
                    Text('view_details'.tr, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              if (canSetStart)
                PopupMenuItem(
                  value: 'set_start',
                  height: 38,
                  child: Row(
                    children: [
                      const Icon(Icons.login_rounded, size: 16, color: Color(0xFF0284C7)),
                      const SizedBox(width: 8),
                      Text('set_start'.tr, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              if (canSetEnd)
                PopupMenuItem(
                  value: 'set_end',
                  height: 38,
                  child: Row(
                    children: [
                      const Icon(Icons.logout_rounded, size: 16, color: Color(0xFFD97706)),
                      const SizedBox(width: 8),
                      Text('set_end'.tr, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              if (showEdit)
                PopupMenuItem(
                  value: 'edit',
                  height: 38,
                  child: Row(
                    children: [
                      const Icon(Icons.edit_outlined, size: 16, color: Color(0xFF5B30A6)),
                      const SizedBox(width: 8),
                      Text('edit'.tr, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              if (showRelease)
                PopupMenuItem(
                  value: 'release',
                  height: 38,
                  child: Row(
                    children: [
                      const Icon(Icons.rocket_launch_outlined, size: 16, color: Color(0xFF059669)),
                      const SizedBox(width: 8),
                      const Text('Release', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              if (showCancel)
                PopupMenuItem(
                  value: 'cancel',
                  height: 38,
                  child: Row(
                    children: [
                      const Icon(Icons.cancel_outlined, size: 16, color: Colors.red),
                      const SizedBox(width: 8),
                      Text('cancel'.tr, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Colors.red)),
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
          // Source -> Destination Route Badge Box
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('SOURCE', style: theme.textTheme.bodySmall?.copyWith(fontSize: 8.5, fontWeight: FontWeight.bold, color: scheme.onSurfaceVariant, letterSpacing: 0.4)),
                    const SizedBox(height: 2),
                    _marqueeOrText(source, theme, isStart: true),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.arrow_forward_rounded, size: 16, color: scheme.primary),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('DESTINATION', style: theme.textTheme.bodySmall?.copyWith(fontSize: 8.5, fontWeight: FontWeight.bold, color: scheme.onSurfaceVariant, letterSpacing: 0.4)),
                    const SizedBox(height: 2),
                    _marqueeOrText(destination, theme, isStart: false),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (routeName != '—') ...[
            CommonCardMetaText(
              label: 'ROUTE',
              value: routeName,
              labelFontSize: 8.5,
              valueFontSize: 12.0,
            ),
            const SizedBox(height: 8),
          ],

          // Row 1: DRIVER & VEHICLE
          CommonCardRow(
            leftLabel: 'DRIVER',
            leftValue: driver,
            rightLabel: 'Vehicle',
            rightValue: vehicle,
            rightAlignRightColumn: true,
            valueFontSize: 12,
          ),
          const SizedBox(height: 10),

          // Row 2: Schedule Stats Row (START DATE | END DATE)
          if (hasDates) ...[
            CommonCardStatsRow(
              items: [
                CommonCardStatItem(
                  label: 'START DATE',
                  value: startDate,
                ),
                CommonCardStatItem(
                  label: 'END DATE',
                  value: endDate,
                  alignment: CrossAxisAlignment.end,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _marqueeOrText(String text, ThemeData theme, {required bool isStart}) {
    if (text.length > 20) {
      return SizedBox(
        height: 16,
        child: Marquee(
          text: text,
          style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w900),
          scrollAxis: Axis.horizontal,
          crossAxisAlignment: isStart ? CrossAxisAlignment.start : CrossAxisAlignment.end,
          blankSpace: 20.0,
          velocity: 30.0,
          pauseAfterRound: const Duration(seconds: 1),
          startPadding: 0.0,
          accelerationDuration: const Duration(seconds: 1),
          accelerationCurve: Curves.linear,
          decelerationDuration: const Duration(milliseconds: 500),
          decelerationCurve: Curves.easeOut,
        ),
      );
    }
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: isStart ? TextAlign.start : TextAlign.end,
      style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w900),
    );
  }
}

String _fmtDate(String d) {
  if (d.isEmpty || d == '—') return '-';
  try {
    return DateFormat('dd-MM-yyyy HH:mm').format(DateTime.parse(d).toLocal());
  } catch (_) {
    return d;
  }
}

class _DateTimeDialogContent extends StatefulWidget {
  final String title;
  final DateTime? initialDate;
  final Function(DateTime, String) onConfirm;

  const _DateTimeDialogContent({
    required this.title,
    this.initialDate,
    required this.onConfirm,
  });

  @override
  State<_DateTimeDialogContent> createState() => _DateTimeDialogContentState();
}

class _DateTimeDialogContentState extends State<_DateTimeDialogContent> {
  late DateTime _selectedDate;
  late final TextEditingController _dateController;
  late final TextEditingController _remarkController;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate ?? DateTime.now();
    _dateController = TextEditingController(
      text: DateFormat('dd/MM/yyyy HH:mm').format(_selectedDate),
    );
    _remarkController = TextEditingController();
  }

  @override
  void dispose() {
    _dateController.dispose();
    _remarkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CommonFormDialog(
      title: widget.title,
      maxWidth: 400,
      showSaveAndCloseButton: true,
      saveAndCloseButtonText: 'submit'.tr,
      onSaveAndClose: () {
        Get.back();
        widget.onConfirm(_selectedDate, _remarkController.text);
      },
      children: [
        CustomTextField(
          label: 'date_and_time'.tr,
          isRequired: true,
          hintText: 'select_date_time'.tr,
          controller: _dateController,
          readOnly: true,
          suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: _selectedDate,
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
            );
            if (date != null && context.mounted) {
              final time = await showTimePicker(
                context: context,
                initialTime: TimeOfDay.fromDateTime(_selectedDate),
              );
              if (time != null) {
                setState(() {
                  _selectedDate = DateTime(
                    date.year,
                    date.month,
                    date.day,
                    time.hour,
                    time.minute,
                  );
                  _dateController.text =
                      DateFormat('dd/MM/yyyy HH:mm').format(_selectedDate);
                });
              }
            }
          },
        ),
        const SizedBox(height: 16),
        CustomTextField(
          controller: _remarkController,
          label: 'remark'.tr,
          hintText: 'enter_remark'.tr,
          maxLines: 2,
        ),
      ],
    );
  }
}
