import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/utils/formatting_utils.dart';
import 'package:transportation/core/widgets/widgets.dart';
import 'package:transportation/routes/app_routes.dart';
import '../controllers/cn_details_controller.dart';
import '../models/cn_model.dart';
import '../views/cn_details_page.dart';
import '../views/cn_form_screen.dart';
import '../../../../core/services/api/api_service.dart';
import '../../../../core/services/api/endpoints.dart';
import '../filter/cn_filter.dart';
import '../views/goods_info_step.dart';
import 'cn_deps_details_dialog.dart';
import 'cn_upload_pod_dialog.dart';
import 'cn_confirm_helper.dart';
import '../repositories/cn_repository.dart';
import '../../../../routes/app_pages.dart';
import '../../../../core/utils/snackbar_helper.dart';

class CnCard extends StatelessWidget {
  final CnModel? model;
  final Map<String, dynamic>? data;

  const CnCard({
    super.key,
    this.model,
    this.data,
  });

  Widget _typeBadge(String text) {
    Color bg;
    Color textColor;
    Color dotColor;

    final lower = text.toLowerCase();
    if (lower == 'commercial') {
      bg = const Color(0xFFECFDF5);
      textColor = const Color(0xFF047857);
      dotColor = const Color(0xFF10B981);
    } else if (lower == 'hhg') {
      bg = const Color(0xFFEFF6FF);
      textColor = const Color(0xFF1D4ED8);
      dotColor = const Color(0xFF3B82F6);
    } else {
      bg = const Color(0xFFFFFBEB);
      textColor = const Color(0xFFB45309);
      dotColor = const Color(0xFFF59E0B);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            text.toUpperCase(),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: textColor,
              fontSize: 9.5,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String status) {
    Color bg;
    Color textColor;
    final val = status.toUpperCase();

    if (val == 'CONFIRMED' || val == 'DELIVERED') {
      bg = const Color(0xFF10B981); // Emerald green
      textColor = Colors.white;
    } else if (val == 'SUBMITTED') {
      bg = const Color(0xFFF59E0B); // Amber / Orange
      textColor = Colors.white;
    } else if (val == 'DRAFT') {
      bg = const Color(0xFF3B82F6); // Blue
      textColor = Colors.white;
    } else if (val == 'PENDING') {
      bg = const Color(0xFF8B5CF6); // Purple
      textColor = Colors.white;
    } else if (val == 'CANCELLED') {
      bg = const Color(0xFFEF4444); // Red
      textColor = Colors.white;
    } else {
      bg = const Color(0xFF64748B); // Slate
      textColor = Colors.white;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        val,
        style: TextStyle(
          fontWeight: FontWeight.w900,
          color: textColor,
          fontSize: 9.5,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final isDark = theme.brightness == Brightness.dark;

    final item = model ??
        (data != null
            ? CnModel.fromJson(data!)
            : const CnModel(id: ''));

    final id = item.id;
    final number = item.displayGcNumber;
    final status = item.displayStatus;
    final isConfirmed = item.isConfirmed;
    final customerName = item.displayCustomerName;
    final consigneeName = FormattingUtils.s(item.consigneeName);
    final consignorName = FormattingUtils.s(item.consignorName);
    final cnType = item.displayType;

    final originBranch = item.originBranchName;
    final deliveryBranch = item.deliveryBranchName;
    final vehicleType = item.vehicleTypeDisplay.isNotEmpty ? item.vehicleTypeDisplay : '—';

    // Format GC Date as dd/MM/yyyy
    String formattedDate = '';
    try {
      final gcDateRaw = item.gcDate ?? '';
      if (gcDateRaw.isNotEmpty) {
        final parsed = FormattingUtils.parseDateTime(gcDateRaw);
        if (parsed != null) {
          formattedDate = DateFormat('dd/MM/yyyy').format(parsed);
        } else {
          formattedDate = gcDateRaw;
        }
      }
    } catch (_) {
      formattedDate = item.gcDate ?? '';
    }

    // Format Delivery / Expected Date (EDD / RDD) as dd/MM/yyyy
    final eddRaw = FormattingUtils.s(item.edd).isNotEmpty
        ? FormattingUtils.s(item.edd)
        : (FormattingUtils.s(item.expectedDeliveryDate).isNotEmpty
            ? FormattingUtils.s(item.expectedDeliveryDate)
            : FormattingUtils.s(item.rdd));
    String formattedEdd = '';
    if (eddRaw.isNotEmpty) {
      try {
        final parsed = FormattingUtils.parseDateTime(eddRaw);
        if (parsed != null) {
          formattedEdd = DateFormat('dd/MM/yyyy').format(parsed);
        } else {
          formattedEdd = eddRaw;
        }
      } catch (_) {
        formattedEdd = eddRaw;
      }
    }

    final num totalDist = FormattingUtils.asNum(
      item.totalDistance ?? FormattingUtils.map(item.rawJson['shipmentDetails'])?['totalDistance'],
    );
    String formattedDistance = '';
    if (totalDist > 0) {
      formattedDistance = '${NumberFormat('#,##,###.##').format(totalDist)} km';
    }

    final num totalPkgs = item.numTotalPackages;
    final String packageUom = FormattingUtils.s(item.packageUom);

    final num totalWt = item.numTotalWeight;
    final String weightUom = FormattingUtils.s(item.weightUom ?? item.loadWeightUom);

    final num totalVol = item.numTotalVolume;
    final String volumeUom = FormattingUtils.s(item.volumeUom);

    String consignorDisplay = consignorName;
    if (consignorName.contains(' - ')) {
      consignorDisplay = consignorName.split(' - ')[0].trim();
    }
    String consigneeDisplay = consigneeName;
    if (consigneeName.contains(' - ')) {
      consigneeDisplay = consigneeName.split(' - ')[0].trim();
    }

    void openDetails() {
      Get.to(() => CnDetailsPage(model: item));
    }

    return CommonCard(
      onTap: openDetails,
      header: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        color: primaryColor.withValues(alpha: 0.05),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text(
                        number.isEmpty ? 'No CN' : number,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: primaryColor,
                          fontSize: 19.0,
                          letterSpacing: 0.2,
                        ),
                      ),
                      if (cnType.isNotEmpty)
                        _typeBadge(cnType),
                      _statusBadge(status),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    customerName.isNotEmpty ? customerName : '—',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : const Color(0xFF334155),
                      fontSize: 13.0,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Three-dot Dropdown Menu
            Theme(
              data: Theme.of(context).copyWith(
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
              ),
              child: PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                tooltip: 'More actions',
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                  ),
                  child: const Icon(
                    Icons.more_vert_rounded,
                    size: 16,
                    color: Color(0xFF475569),
                  ),
                ),
                onSelected: (value) async {
                  if (value == 'confirm') {
                    _handleConfirmCn(context, id, number, item);
                  } else if (value == 'view') {
                    openDetails();
                  } else if (value == 'edit') {
                    if (id.isNotEmpty) {
                      Get.to(
                        () => const CnFormScreen(),
                        arguments: {'mode': 'edit', 'id': id},
                      );
                    }
                  } else if (value == 'print_label') {
                    _handlePrintLabel(context, id);
                  } else if (value == 'deps') {
                    if (id.isNotEmpty) {
                      CnDepsDetailsDialogHelper.showForCn(
                        context,
                        id,
                        number,
                      );
                    }
                  } else if (value == 'add_trip') {
                    _handleAddTrip(context, id, number, item);
                  } else if (value == 'pod') {
                    if (id.isNotEmpty) {
                      showCnUploadPodDialog(context, cnId: id, cnNumber: number);
                    }
                  } else if (value == 'visibility') {
                    if (number.isNotEmpty && number != 'No CN') {
                      Get.toNamed(
                        AppRoutes.cnTracking,
                        arguments: {
                          'gcId': id,
                          'gcNumber': number,
                          'cnNumber': number,
                        },
                      );
                    } else {
                      SnackbarHelper.showWarning(
                        'CN number is required for tracking.',
                        title: 'Unavailable',
                      );
                    }
                  }
                },
                itemBuilder: (context) => [
                  if (!isConfirmed && !item.isDraft && id.isNotEmpty)
                    const PopupMenuItem<String>(
                      value: 'confirm',
                      height: 38,
                      child: Row(
                        children: [
                          Icon(Icons.check_circle_outline_rounded, size: 16, color: Color(0xFF10B981)),
                          SizedBox(width: 8),
                          Text(
                            'Confirm CN',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const PopupMenuItem<String>(
                    value: 'view',
                    height: 38,
                    child: Row(
                      children: [
                        Icon(Icons.visibility_outlined, size: 16, color: Color(0xFF1D4ED8)),
                        SizedBox(width: 8),
                        Text(
                          'View Details',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'edit',
                    height: 38,
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 16, color: primaryColor),
                        const SizedBox(width: 8),
                        const Text(
                          'Edit CN',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'print_label',
                    height: 38,
                    child: Row(
                      children: [
                        Icon(Icons.print_outlined, size: 16, color: Color(0xFF64748B)),
                        SizedBox(width: 8),
                        Text(
                          'Print Label',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'deps',
                    height: 38,
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, size: 16, color: Color(0xFFD97706)),
                        SizedBox(width: 8),
                        Text(
                          'DEPS',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isConfirmed && id.isNotEmpty)
                    const PopupMenuItem<String>(
                      value: 'add_trip',
                      height: 38,
                      child: Row(
                        children: [
                          Icon(Icons.add_road_rounded, size: 16, color: Color(0xFF0284C7)),
                          SizedBox(width: 8),
                          Text(
                            'Add Trip',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (number.isNotEmpty && number != 'No CN')
                    const PopupMenuItem<String>(
                      value: 'visibility',
                      height: 38,
                      child: Row(
                        children: [
                          Icon(Icons.location_on_outlined, size: 16, color: Color(0xFF7C3AED)),
                          SizedBox(width: 8),
                          Text(
                            'Visibility',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (id.isNotEmpty)
                    const PopupMenuItem<String>(
                      value: 'pod',
                      height: 38,
                      child: Row(
                        children: [
                          Icon(Icons.assignment_turned_in_outlined, size: 16, color: Color(0xFF0D9488)),
                          SizedBox(width: 8),
                          Text(
                            'POD',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Origin Branch -> Delivery Branch
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  originBranch.isNotEmpty ? originBranch : '—',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.0),
                child: Icon(Icons.arrow_forward_rounded, size: 14, color: Color(0xFF64748B)),
              ),
              Expanded(
                child: Text(
                  deliveryBranch.isNotEmpty ? deliveryBranch : '—',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Row 2: DATE & DELIVERY
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RichText(
                text: TextSpan(
                  children: [
                    const TextSpan(
                      text: 'DATE: ',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.3,
                      ),
                    ),
                    TextSpan(
                      text: formattedDate.isNotEmpty ? formattedDate : '—',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
              RichText(
                text: TextSpan(
                  children: [
                    const TextSpan(
                      text: 'DELIVERY: ',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.3,
                      ),
                    ),
                    TextSpan(
                      text: formattedEdd.isNotEmpty ? formattedEdd : '—',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Row 3: VEHICLE & DISTANCE
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RichText(
                text: TextSpan(
                  children: [
                    const TextSpan(
                      text: 'VEHICLE: ',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.3,
                      ),
                    ),
                    TextSpan(
                      text: vehicleType,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
              RichText(
                text: TextSpan(
                  children: [
                    const TextSpan(
                      text: 'DISTANCE: ',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.3,
                      ),
                    ),
                    TextSpan(
                      text: formattedDistance.isNotEmpty ? formattedDistance : '—',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Row 4: Consignee Destination Address
          if (consigneeName.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 14, color: Color(0xFF64748B)),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    consigneeName,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : const Color(0xFF1E293B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),

          // Row 5: Stats (Packages | Weight | Volume)
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TOTAL PACKAGES',
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          totalPkgs > 0 ? totalPkgs.toString() : '0',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : const Color(0xFF1E293B),
                          ),
                        ),
                        if (totalPkgs > 0 && packageUom.isNotEmpty) ...[
                          Text(
                            ' $packageUom',
                            style: const TextStyle(
                              fontSize: 8.5,
                              color: Color(0xFF64748B),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                height: 20,
                width: 1,
                color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text(
                      'TOTAL WEIGHT',
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          totalWt > 0 ? NumberFormat('#,##,###.##').format(totalWt) : '0',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : const Color(0xFF1E293B),
                          ),
                        ),
                        if (totalWt > 0 && weightUom.isNotEmpty) ...[
                          Text(
                            ' $weightUom',
                            style: const TextStyle(
                              fontSize: 8.5,
                              color: Color(0xFF64748B),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                height: 20,
                width: 1,
                color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'TOTAL VOLUME',
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          totalVol > 0 ? NumberFormat('#,##,###.##').format(totalVol) : '0',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : const Color(0xFF1E293B),
                          ),
                        ),
                        if (totalVol > 0 && volumeUom.isNotEmpty) ...[
                          Text(
                            ' $volumeUom',
                            style: const TextStyle(
                              fontSize: 8.5,
                              color: Color(0xFF64748B),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Row 6: Consignor / Consignee
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'CONSIGNOR',
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      consignorDisplay.isNotEmpty ? consignorDisplay : '—',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'CONSIGNEE',
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      consigneeDisplay.isNotEmpty ? consigneeDisplay : '—',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _handleConfirmCn(BuildContext context, String gcId, String gcNumber, CnModel item) async {
    await CnConfirmHelper.confirmCn(
      context,
      gcId: gcId,
      gcNumber: gcNumber,
      item: item,
      data: data,
    );
  }
  void _handlePrintLabel(BuildContext context, String id) async {
    if (id.isEmpty) return;
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      final apiService = Get.find<ApiService>();
      final uri = Endpoints.detailsGc(id);
      final response = await apiService.postJson(
        uri,
        CNManagementFilter.fetchPrintLabelDetails,
      );

      if (context.mounted && Navigator.of(context, rootNavigator: true).canPop()) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      if (response is Map && (response['status'] == 'success' || response['success'] == true)) {
        final rawData = response['data'];
        final data = (rawData is Map && rawData['data'] is Map)
            ? rawData['data'] as Map<String, dynamic>
            : (rawData is Map ? rawData as Map<String, dynamic> : <String, dynamic>{});

        final cnNo = data['gcNumber']?.toString() ?? '';
        final customerName = (data['customerName'] ?? data['customer']?['name'] ?? data['customer']?['nameCode'] ?? '').toString();
        final source = (data['servingBranch']?['branchName'] ?? data['bookingBranch']?['branchName'] ?? data['consignorAddress'] ?? '').toString();
        final destination = (data['deliveryBranch']?['branchName'] ?? '').toString();
        final destCode = (data['deliveryBranch']?['branchCode'] ?? data['deliveryBranch']?['nameCode'] ?? '').toString();

        final List<GhuPrintLabelData> labels = [];
        final shipmentDetails = data['shipmentDetails'];
        if (shipmentDetails is List) {
          for (final s in shipmentDetails.whereType<Map>()) {
            final ghuName = (s['ghuName'] ?? s['name'] ?? '').toString();
            final weight = "${s['weight'] ?? ''} ${s['weightUom'] ?? 'KG'}".trim();

            final labelSerials = s['labelSerials'];
            final serials = s['serials'];
            final List<String> serialList = [];

            if (labelSerials is List && labelSerials.isNotEmpty) {
              for (final ls in labelSerials) {
                final sn = (ls is Map ? ls['serialNo'] : ls)?.toString().trim() ?? '';
                if (sn.isNotEmpty) serialList.add(sn);
              }
            } else if (serials is List && serials.isNotEmpty) {
              for (final ser in serials) {
                final sn = (ser is Map ? ser['serialNo'] : ser)?.toString().trim() ?? '';
                if (sn.isNotEmpty) serialList.add(sn);
              }
            } else if (s['serialNo'] != null) {
              final sn = s['serialNo'].toString().trim();
              if (sn.isNotEmpty) serialList.add(sn);
            }

            for (final serial in serialList) {
              labels.add(
                GhuPrintLabelData(
                  serialNumber: serial,
                  ghuName: ghuName,
                  weight: weight,
                  customerName: customerName,
                  cnNo: cnNo,
                  source: source,
                  destination: destination,
                  destCode: destCode,
                ),
              );
            }
          }
        }

        if (labels.isEmpty) {
          SnackbarHelper.showWarning(
            'No label serials found for this CN.',
            title: 'No Labels to Print',
          );
          return;
        }

        if (context.mounted) {
          showPrintGhuLabelsDialog(context, labels: labels, title: 'Print All GHU Labels');
        }
      } else {
        final msg = response?['message']?.toString() ?? 'Failed to fetch CN details for printing';
        SnackbarHelper.showError(msg, title: 'Error');
      }
    } catch (e) {
      if (context.mounted && Navigator.of(context, rootNavigator: true).canPop()) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      SnackbarHelper.showError(e.toString(), title: 'Error');
    }
  }

  void _handleAddTrip(BuildContext context, String id, String number, CnModel? item) async {
    if (id.isEmpty) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      final repo = Get.isRegistered<CnRepository>()
          ? Get.find<CnRepository>()
          : Get.put(CnRepository());
      final jobs = await repo.fetchJobsForCn(id);

      if (context.mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      if (jobs.isEmpty) {
        SnackbarHelper.showWarning(
          'No booking jobs found for CN $number.',
          title: 'No Jobs',
        );
        return;
      }

      Get.toNamed(
        AppRoutes.tripPlanningForm,
        arguments: {
          'isFromAddTrip': true,
          'initialJobs': jobs,
          'cnId': id,
          'cnNumber': number,
        },
      );
    } catch (e) {
      if (context.mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      SnackbarHelper.showError('Error adding trip: $e', title: 'Error');
    }
  }
}
