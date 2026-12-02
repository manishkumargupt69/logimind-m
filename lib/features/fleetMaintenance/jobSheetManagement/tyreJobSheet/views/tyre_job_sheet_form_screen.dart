import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../controllers/tyre_job_sheet_form_controller.dart';

class TyreJobSheetFormScreen extends GetView<TyreJobSheetFormController> {
  const TyreJobSheetFormScreen({super.key});

  /// Set to true if Job Sheet & Vehicle Information card should be displayed at top
  static const bool showJobSheetInfoSection = false;

  Color _nsdColor(String status) {
    switch (status) {
      case 'Good':
        return const Color(0xFF16A34A); // Green
      case 'Warning':
        return const Color(0xFFD97706); // Amber/Orange
      case 'Critical':
        return const Color(0xFFDC2626); // Red
      default:
        return Colors.grey.shade600;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = Get.isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? AppColors.black : AppColors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        leading: Center(
          child: GestureDetector(
            onTap: () => Get.back(),
            child: const Icon(
              Icons.arrow_back,
              color: Colors.white,
              size: 24,
            ),
          ),
        ),
        title: Obx(() {
          final jsNo = controller.tyrejobSheetNumber.value;
          final vehicleNo = controller.vehicleNumber.value;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                jsNo.isNotEmpty ? 'Edit Tyre Job Sheet ($jsNo)' : 'Tyre Job Sheet Form',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 17,
                ),
              ),
              if (vehicleNo.isNotEmpty)
                Text(
                  vehicleNo,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.85),
                    fontWeight: FontWeight.w400,
                  ),
                ),
            ],
          );
        }),
        centerTitle: false,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color.alphaBlend(Colors.white.withValues(alpha: 0.35), theme.primaryColor),
                Color.alphaBlend(Colors.white.withValues(alpha: 0.10), theme.primaryColor),
                Color.alphaBlend(Colors.black.withValues(alpha: 0.18), theme.primaryColor),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          Obx(() {
            final submitted = controller.isSubmitted.value;
            return Container(
              margin: const EdgeInsets.only(right: 14),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: submitted
                    ? const Color(0xFF16A34A).withValues(alpha: 0.2)
                    : const Color(0xFFD97706).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: submitted ? const Color(0xFF16A34A) : const Color(0xFFD97706),
                  width: 1,
                ),
              ),
              child: Text(
                submitted ? 'SUBMITTED' : 'DRAFT',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                  letterSpacing: 0.3,
                ),
              ),
            );
          }),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return Container(
          color: isDark ? AppColors.black : Colors.white,
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (showJobSheetInfoSection) ...[
                          _buildSection1JobSheetInfo(context),
                          const SizedBox(height: 16),
                        ],

                        // Tyre Details & Wheel Position (WP) Log Section
                        _buildSection2TyreDetails(context),
                      ],
                    ),
                  ),
                ),
                _buildBottomActionBar(context),
              ],
            ),
          ),
        );
      }),
    );
  }

  // ===========================================================================
  // SECTION 1: Job Sheet & Vehicle Information
  // ===========================================================================
  Widget _buildSection1JobSheetInfo(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final isDark = Get.isDarkMode;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E2430) : Colors.white,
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
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Shaded Header Row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            color: primaryColor.withValues(alpha: 0.06),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.directions_car_rounded, size: 20, color: primaryColor),
                    const SizedBox(width: 8),
                    Obx(
                      () => Text(
                        controller.vehicleNumber.value.isNotEmpty
                            ? controller.vehicleNumber.value
                            : 'Vehicle Details',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: primaryColor,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ],
                ),
                Obx(
                  () => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      controller.tyrejobSheetNumber.value,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Body Content
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info Grid: Location, Model, Driver, Dates
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoColumn(
                        label: 'LOCATION',
                        value: controller.locationName.value,
                      ),
                    ),
                    Expanded(
                      child: _buildInfoColumn(
                        label: 'MODEL',
                        value: controller.modelName.value,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoColumn(
                        label: 'DRIVER',
                        value: controller.driverName.value.isNotEmpty
                            ? controller.driverName.value
                            : '—',
                      ),
                    ),
                    Expanded(
                      child: _buildInfoColumn(
                        label: 'DRIVER MOBILE',
                        value: controller.driverMobile.value.isNotEmpty
                            ? controller.driverMobile.value
                            : '—',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoColumn(
                        label: 'VEHICLE IN DATE',
                        value: controller.vehicleInDate.value != null
                            ? DateFormat('dd/MM/yyyy HH:mm').format(controller.vehicleInDate.value!)
                            : '—',
                      ),
                    ),
                    Expanded(
                      child: _buildInfoColumn(
                        label: 'VEHICLE OUT DATE',
                        value: controller.vehicleOutDate.value != null
                            ? DateFormat('dd/MM/yyyy HH:mm').format(controller.vehicleOutDate.value!)
                            : '—',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // 3-Column KM Readings with Dividers
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isDark ? Colors.white10 : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildKmReadingCol(
                          label: 'PREVIOUS KM',
                          value: controller.prevKmReading.value,
                          alignment: CrossAxisAlignment.start,
                        ),
                      ),
                      Container(height: 24, width: 1, color: const Color(0xFFE2E8F0)),
                      Expanded(
                        child: _buildKmReadingCol(
                          label: 'CURRENT KM',
                          value: controller.kmReading.value,
                          alignment: CrossAxisAlignment.center,
                        ),
                      ),
                      Container(height: 24, width: 1, color: const Color(0xFFE2E8F0)),
                      Expanded(
                        child: _buildKmReadingCol(
                          label: 'RUN KM',
                          value: controller.kmRun.value,
                          alignment: CrossAxisAlignment.end,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),
                const Divider(height: 1, color: Color(0xFFE2E8F0)),
                const SizedBox(height: 14),

                // Editable Fields in Section 1
                // Row: Expected Completion Date & Actual Completion Date
                Row(
                  children: [
                    Expanded(
                      child: _buildDateTimePickerTile(
                        context: context,
                        label: 'Expected Completion Date',
                        date: controller.expectedCompletionDate.value,
                        onTap: () => controller.pickExpectedCompletionDate(context),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildDateTimePickerTile(
                        context: context,
                        label: 'Actual Completion Date',
                        date: controller.actualCompletionDate.value,
                        onTap: () => controller.pickActualCompletionDate(context),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Tyre Supervisor Dropdown
                _buildTyreSupervisorSelector(context),

                const SizedBox(height: 12),

                // Remarks
                CustomTextField(
                  controller: controller.remarksCtrl,
                  label: 'Remarks',
                  hintText: 'Enter any additional remarks or notes...',
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoColumn({required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 9.0,
            fontWeight: FontWeight.bold,
            color: Color(0xFF94A3B8),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value.isNotEmpty ? value : '—',
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E293B),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildKmReadingCol({
    required String label,
    required int value,
    required CrossAxisAlignment alignment,
  }) {
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 8.5,
            fontWeight: FontWeight.bold,
            color: Color(0xFF94A3B8),
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              NumberFormat('#,##,###').format(value),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1E293B),
              ),
            ),
            const Text(
              ' km',
              style: TextStyle(
                fontSize: 8.5,
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDateTimePickerTile({
    required BuildContext context,
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    final isDark = Get.isDarkMode;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E2430) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calendar_today_outlined, size: 12, color: Theme.of(context).primaryColor),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF64748B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              date != null ? DateFormat('dd/MM/yyyy HH:mm').format(date) : 'Select Date & Time',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: date != null ? const Color(0xFF1E293B) : Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTyreSupervisorSelector(BuildContext context) {
    return Obx(() {
      return LazyMockupSearchableDropdown<String>(
        label: 'Tyre Supervisor',
        hint: 'Select Tyre Supervisor',
        value: controller.selectedTyreSupervisorId.value.isEmpty
            ? null
            : controller.selectedTyreSupervisorId.value,
        endpoint: Endpoints.searchUser(),
        optionLabel: 'nameCode',
        optionValue: 'id',
        labelField: 'nameCode',
        selectedOptionData: controller.selectedTyreSupervisorId.value.isEmpty
            ? null
            : {
                'id': controller.selectedTyreSupervisorId.value,
                'nameCode': controller.selectedTyreSupervisorName.value,
              },
        payload: {
          "page": 1,
          "limit": 100,
          "sortBy": "nameCode",
          "sortOrder": "asc",
          "filters": {
            if (controller.locationId.value.isNotEmpty)
              "userCompany": {
                "some": {
                  "userBranch": {
                    "some": {
                      "branchId": {"equals": controller.locationId.value},
                    },
                  },
                },
              },
          },
          "select": {"id": true, "name": true, "nameCode": true},
        },
        onChanged: (val) {},
        onOptionSelected: (opt) {
          controller.selectedTyreSupervisorName.value =
              opt?['nameCode']?.toString() ?? opt?['name']?.toString() ?? '';
          controller.selectedTyreSupervisorId.value = opt?['id']?.toString() ?? '';
        },
      );
    });
  }

  // ===========================================================================
  // SECTION 2: Tyre Details & Wheel Position (WP) Log
  // ===========================================================================
  Widget _buildSection2TyreDetails(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final isDark = Get.isDarkMode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Section Header Row with Title (Clean, directly on background)
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                'Tyre Details & Wheel Position (WP) Log',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E3E5C),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Summary Badges Row (Matching JobSheet tasks count style)
        Obx(() {
          final total = controller.totalTyresCount;
          final assigned = controller.wpAssignedCount;
          final unassigned = controller.wpUnassignedCount;

          return Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white12 : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Total Tyres: ',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white70 : Colors.grey.shade700,
                      ),
                    ),
                    Text(
                      '$total',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'WP Assigned: ',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1D4ED8),
                      ),
                    ),
                    Text(
                      '$assigned / $total',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1D4ED8),
                      ),
                    ),
                  ],
                ),
              ),
              if (unassigned > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '$unassigned Unassigned',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFB45309),
                    ),
                  ),
                ),
            ],
          );
        }),

        const SizedBox(height: 12),

        // List of Tyre Items (Rendered directly in form layout, not inside cards)
        Obx(() {
          if (controller.tyreDetails.isEmpty) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text(
                  'No tyres found for this Job Sheet.',
                  style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w600),
                ),
              ),
            );
          }

          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.tyreDetails.length,
            separatorBuilder: (context, index) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Divider(
                height: 1,
                thickness: 1,
                color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
              ),
            ),
            itemBuilder: (context, index) {
              final item = controller.tyreDetails[index];
              return _buildTyreItemCard(context, index, item);
            },
          );
        }),

        const SizedBox(height: 12),

        // Footer Warning & Legend
        _buildTyreDetailsFooter(context),
      ],
    );
  }

  Widget _buildTyreItemCard(BuildContext context, int index, TyreDetailItem item) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final isDark = Get.isDarkMode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Tyre Header Row (Directly in form layout, no card wrapper)
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFE0E7FF),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '#${index + 1}',
                style: const TextStyle(
                  color: Color(0xFF3730A3),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      item.tyreNumber,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: primaryColor,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'L: ${item.life}',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: item.stepney
                        ? const Color(0xFFFEF3C7)
                        : (isDark ? Colors.white10 : const Color(0xFFF1F5F9)),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    item.stepney ? 'Stepney: Yes' : 'Stepney: No',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                      color: item.stepney
                          ? const Color(0xFFB45309)
                          : (isDark ? Colors.white60 : const Color(0xFF64748B)),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: item.old ? const Color(0xFFF3E8FF) : const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    item.old ? 'Old: Yes' : 'Old: No',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                      color: item.old ? const Color(0xFF7E22CE) : const Color(0xFF047857),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Tyre Specs Row (Col 5: Make & Model, Col 6: Inventory Status)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                '${item.make} / ${item.model}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF1E293B),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              item.size.isNotEmpty
                  ? '${item.inventoryStatus} • ${item.size}'
                  : item.inventoryStatus,
              style: TextStyle(
                fontSize: 11,
                color: isDark ? Colors.white60 : Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Row 1: Last WP Date & Current WP Date (Col 7 & 8)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _buildReadOnlyField(
                context: context,
                label: 'Last WP Date',
                value: _formatDate(item.lastWPDate),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildCurrentWPDateField(
                context: context,
                item: item,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Row 2: Last WP & Current WP (Col 9 & 10)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _buildReadOnlyField(
                context: context,
                label: 'Last WP',
                value: item.lastWheelPositionName?.isNotEmpty == true
                    ? item.lastWheelPositionName!
                    : '—',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildCurrentWPDropdown(
                context: context,
                item: item,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Row 3: Last PSI & Current PSI (Col 11 & 12)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _buildReadOnlyField(
                context: context,
                label: 'Last PSI',
                value: '${item.lastPSI} PSI',
                labelSpacing: 8,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: CustomTextField(
                controller: item.currentPSICtrl,
                label: 'Current PSI',
                hintText: 'PSI',
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Row 4: Last NSD (mm) & Current NSD (mm) (Col 13 & 14)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _buildReadOnlyField(
                context: context,
                label: 'Last NSD (mm)',
                value: '${item.lastNSD} mm',
                labelSpacing: 8,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildCurrentNSDField(
                context: context,
                item: item,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Row 5: Prev KM & Total KM (Col 15 & 16)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _buildReadOnlyField(
                context: context,
                label: 'Prev KM',
                value: '${NumberFormat('#,##,###').format(item.prevKmRun)} km',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildReadOnlyField(
                context: context,
                label: 'Total KM',
                value: '${NumberFormat('#,##,###').format(item.totalKmRun)} km',
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.trim().isEmpty || raw.trim() == 'null' || raw.trim() == '-') {
      return '—';
    }
    try {
      final dt = DateTime.tryParse(raw);
      if (dt != null) {
        return DateFormat('dd-MM-yyyy').format(dt);
      }
    } catch (_) {}
    return raw;
  }

  Widget _buildReadOnlyField({
    required BuildContext context,
    required String label,
    required String value,
    Color? valueColor,
    FontWeight? valueWeight,
    double labelSpacing = 6.0,
  }) {
    final isDark = Get.isDarkMode;
    final primaryColor = Theme.of(context).primaryColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            color: primaryColor,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        SizedBox(height: labelSpacing),
        Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.centerLeft,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E2430) : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
            ),
          ),
          child: Text(
            value.isNotEmpty ? value : '—',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: valueWeight ?? FontWeight.w600,
              color: valueColor ?? (isDark ? Colors.white70 : const Color(0xFF334155)),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildCurrentWPDateField({
    required BuildContext context,
    required TyreDetailItem item,
  }) {
    final isDark = Get.isDarkMode;
    final primaryColor = Theme.of(context).primaryColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CURRENT WP DATE',
          style: TextStyle(
            color: primaryColor,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 6),
        Obx(() {
          final dt = item.currentWPDate.value;
          return InkWell(
            onTap: () => controller.pickCurrentWPDate(context, item),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              height: 38,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E2430) : Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isDark ? Colors.white24 : Colors.grey.shade300,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_month_outlined,
                    size: 15,
                    color: dt != null ? primaryColor : Colors.grey.shade500,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      dt != null ? DateFormat('dd-MM-yyyy').format(dt) : 'YYYY-MM-DD',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: dt != null
                            ? (isDark ? Colors.white : const Color(0xFF1E293B))
                            : Colors.grey.shade400,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildCurrentWPDropdown({
    required BuildContext context,
    required TyreDetailItem item,
  }) {
    return Obx(() {
      final selectedId = item.currentWheelPositionId.value;
      final selectedName = item.currentWheelPositionName.value;

      return LazyMockupSearchableDropdown<String>(
        key: ValueKey('wp_${item.id}_${selectedId}_$selectedName'),
        label: 'Current WP',
        hint: 'Select WP',
        value: selectedId.isNotEmpty ? selectedId : null,
        endpoint: Endpoints.searchGeneralCode(),
        optionLabel: 'codeValue',
        optionValue: 'id',
        labelField: 'codeValue',
        selectedOptionData: selectedId.isNotEmpty
            ? {
                'id': selectedId,
                'codeValue': selectedName,
              }
            : null,
        payload: const {
          "sortOrder": "asc",
          "sortBy": "codeValue",
          "filters": {"codeType": "TyreWheelPosition"},
          "select": {"id": true, "codeValue": true, "codeDescription": true},
          "page": 1,
          "limit": 10,
        },
        onChanged: (val) {
          item.currentWheelPositionId.value = val ?? '';
          if (val == null || val.isEmpty) {
            item.currentWheelPositionName.value = '';
          }
        },
        onOptionSelected: (opt) {
          if (opt != null) {
            item.currentWheelPositionId.value = opt['id']?.toString() ?? '';
            item.currentWheelPositionName.value = opt['codeValue']?.toString() ?? '';
          } else {
            item.currentWheelPositionId.value = '';
            item.currentWheelPositionName.value = '';
          }
        },
      );
    });
  }

  Widget _buildCurrentNSDField({
    required BuildContext context,
    required TyreDetailItem item,
  }) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: item.currentNSDCtrl,
      builder: (context, val, _) {
        final status = item.nsdStatus;
        final col = _nsdColor(status);
        return CustomTextField(
          controller: item.currentNSDCtrl,
          label: 'Current NSD (mm)',
          hintText: 'NSD',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          suffixIcon: Tooltip(
            message: 'NSD Status: $status',
            child: Container(
              margin: const EdgeInsets.all(12),
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: col,
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTyreDetailsFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.warning_amber_rounded, size: 16, color: Color(0xFFB45309)),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'NSD < 3mm flagged as warning / critical',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFB45309),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _buildLegendDot(const Color(0xFF16A34A), 'Good (≥6mm)'),
              const SizedBox(width: 12),
              _buildLegendDot(const Color(0xFFD97706), 'Warning (3-5mm)'),
              const SizedBox(width: 12),
              _buildLegendDot(const Color(0xFFDC2626), 'Critical (<3mm)'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
        ),
      ],
    );
  }

  // ===========================================================================
  // BOTTOM ACTION BAR: Cancel, Save, Submit (Matching JobSheet Form UI)
  // ===========================================================================
  Widget _buildBottomActionBar(BuildContext context) {
    return Obx(() {
      final isSaving = controller.isSaving.value;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
        decoration: BoxDecoration(
          color: Get.isDarkMode ? AppColors.black : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              offset: const Offset(0, -4),
              blurRadius: 10,
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              // 1. Cancel Button
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: OutlinedButton(
                    onPressed: isSaving ? null : () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.grey.shade300, width: 1.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      foregroundColor: Colors.grey.shade700,
                      padding: EdgeInsets.zero,
                    ),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.close, size: 16),
                          SizedBox(width: 4),
                          Text(
                            'Cancel',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // 2. Save Button
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: OutlinedButton(
                    onPressed: isSaving ? null : () => controller.saveOrSubmit(context: context, isSubmit: false),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.grey.shade300, width: 1.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      foregroundColor: Colors.grey.shade700,
                      padding: EdgeInsets.zero,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (isSaving)
                            const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.grey,
                              ),
                            )
                          else
                            const Icon(Icons.save_outlined, size: 16),
                          const SizedBox(width: 4),
                          const Text(
                            'Save',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // 3. Submit Button
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: ElevatedButton(
                    onPressed: isSaving ? null : () => controller.saveOrSubmit(context: context, isSubmit: true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF16A34A),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: EdgeInsets.zero,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (isSaving)
                            const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          else ...[
                            const Icon(Icons.check_circle_outline, size: 16),
                            const SizedBox(width: 4),
                            const Text(
                              'Submit',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
