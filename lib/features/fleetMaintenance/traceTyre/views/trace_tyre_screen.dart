import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:transportation/core/constants/app_colors.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../controllers/trace_tyre_controller.dart';
import '../models/trace_tyre_model.dart';

class TraceTyreScreen extends GetView<TraceTyreController> {
  const TraceTyreScreen({super.key});

  Color get primaryColor => Get.theme.primaryColor;
  static const textColor = Color(0xFF1E293B);
  static const secondaryTextColor = Color(0xFF64748B);

  @override
  Widget build(BuildContext context) {
    return CommonModulePage(
      backgroundColor: Get.isDarkMode ? AppColors.black : AppColors.white,
      title: 'Trace Tyre',
      subtitleWidget: Obx(() {
        final tyre = controller.tyreDetails.value;
        if (tyre == null) {
          return Text(
            'Select a tyre to view history',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.8),
              fontWeight: FontWeight.w400,
            ),
          );
        }
        return Text(
          tyre.tyreNumber ?? 'Tyre Details',
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withValues(alpha: 0.8),
            fontWeight: FontWeight.w400,
          ),
        );
      }),
      showBackButton: true,
      onBackPressed: () => Get.back(),
      showSearch: false,
      showRefresh: true,
      onRefresh: () async {
        if (controller.selectedTyreId.value.isNotEmpty) {
          await controller.fetchTyreDetails(controller.selectedTyreId.value);
        }
      },
      body: Column(
        children: [
          _buildTopSelector(context),
          Expanded(
            child: Obx(() {
              final isSelected = controller.selectedTyreId.value.isNotEmpty;
              final isLoading = controller.isLoading.value;
              final errorMessage = controller.errorMessage.value;
              final tyre = controller.tyreDetails.value;

              if (isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (errorMessage.isNotEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline_rounded, size: 56, color: Colors.redAccent),
                        const SizedBox(height: 12),
                        Text(
                          errorMessage,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => controller.fetchTyreDetails(controller.selectedTyreId.value),
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (!isSelected) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.tire_repair, size: 60, color: Colors.grey),
                      SizedBox(height: 12),
                      Text(
                        'Select a tyre to trace its history',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }

              if (tyre == null) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history_rounded, size: 60, color: Colors.grey),
                      SizedBox(height: 12),
                      Text(
                        'No trace history found for this tyre',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  if (controller.selectedTyreId.value.isNotEmpty) {
                    await controller.fetchTyreDetails(controller.selectedTyreId.value);
                  }
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Column(
                    children: [
                      _buildBasicInfoCard(context, tyre),
                      _buildHistorySection(context, tyre.histories),
                      _buildStatusHistorySection(context, tyre.statusHistories),
                      _buildScrapSection(context, tyre.scrap),
                      _buildRemouldSection(context, tyre.remoulds),
                      _buildClaimSection(context, tyre.claims),
                      _buildTransferSection(context, tyre.stockTransfers),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildTopSelector(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? theme.cardColor : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Obx(() => LazyMockupSearchableDropdown<String>(
        label: "Search Tyre Number",
        hint: "Select Tyre",
        value: controller.selectedTyreId.value.isEmpty ? null : controller.selectedTyreId.value,
        selectedOptionData: controller.selectedTyreId.value.isEmpty ? null : controller.selectedOptionData,
        endpoint: Endpoints.searchTyreMaster(),
        payload: const {
          "sortOrder": "asc",
          "sortBy": "tyreNumber",
          "select": {"id": true, "tyreNumber": true},
          "page": 1,
          "limit": 20,
        },
        optionLabel: "tyreNumber",
        optionValue: "id",
        labelField: "tyreNumber",
        onChanged: (val) {
          if (val != null) {
            controller.selectedTyreLabel.value = '';
            controller.fetchTyreDetails(val);
          } else {
            controller.resetSelection();
          }
        },
        onOptionSelected: (data) {
          if (data != null) {
            controller.selectedOptionData.value = Map<String, dynamic>.from(data);
          }
        },
      )),
    );
  }

  Widget _buildBasicInfoCard(BuildContext context, TraceTyreDetailModel tyre) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: CommonCard(
        header: CommonCardHeader(
          title: tyre.tyreNumber ?? '--',
          leading: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: isDark ? const Color(0xFF334155) : Colors.grey.shade200,
                  child: ClipOval(
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Image.asset(
                        'assets/tyre_image.png',
                        width: 32,
                        height: 32,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Icon(Icons.tire_repair, size: 20, color: primaryColor),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tyre.tyreNumber ?? '--',
                      style: TextStyle(
                        color: isDark ? Colors.white : primaryColor,
                        fontWeight: FontWeight.w900,
                        fontSize: 17,
                        letterSpacing: 0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (tyre.make != null || tyre.model != null)
                      Text(
                        "${tyre.make ?? ''} (Model: ${tyre.model ?? ''})".trim(),
                        style: TextStyle(
                          color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF64748B),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (tyre.inventoryStatusName != null)
                  CommonCardBadge.type(tyre.inventoryStatusName!),
                if (tyre.stockStatusName != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: CommonCardBadge.status(tyre.stockStatusName!),
                  ),
              ],
            ),
          ],
        ),
        bodyPadding: const EdgeInsets.all(14),
        child: Column(
          children: [
            // Vendor Row
            if (tyre.vendorName != null && tyre.vendorName != 'null' && tyre.vendorName!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Text(
                      "Vendor: ",
                      style: TextStyle(
                        color: isDark ? const Color(0xFFCBD5E1) : Colors.grey.shade700,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        tyre.vendorName!,
                        style: TextStyle(
                          color: isDark ? Colors.white : textColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Location & Store Row
            _buildInfoRowGroup([
              _infoItem(context, "Location", tyre.currentLocationName),
              _infoItem(context, "Store", tyre.currentStoreName, alignment: Alignment.centerRight),
            ]),

            const SizedBox(height: 4),

            // Expandable Tyre Details
            Theme(
              data: theme.copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                title: Text(
                  'Tyre Details',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : textColor,
                  ),
                ),
                children: [
                  _buildInfoRowGroup([
                    _infoItem(context, "Size", tyre.size),
                    _infoItem(context, "Total Kms", tyre.totalKms?.toStringAsFixed(0), alignment: Alignment.center),
                    _infoItem(context, "Current Kms", tyre.currentKms?.toStringAsFixed(0), alignment: Alignment.centerRight),
                  ]),
                  _buildInfoRowGroup([
                    _infoItem(context, "Current Depth", tyre.currentDepth?.toStringAsFixed(1)),
                    _infoItem(context, "Type", tyre.tyreTypeName, alignment: Alignment.center),
                    _infoItem(context, "Life", tyre.life?.toStringAsFixed(0), alignment: Alignment.centerRight),
                  ]),
                  _buildInfoRowGroup([
                    _infoItem(context, "Purchase Date", _fmtDt(tyre.purchaseDate, isShort: true)),
                    _infoItem(context, "Purchase Cost", tyre.purchaseCost?.toStringAsFixed(0), alignment: Alignment.center),
                    _infoItem(context, "Current Cost", tyre.currentCost?.toStringAsFixed(0), alignment: Alignment.centerRight),
                  ]),
                  _buildInfoRowGroup([
                    _infoItem(context, "Wheel Position", tyre.wheelPositionName),
                    _infoItem(context, "Initial KM", tyre.initialKm?.toStringAsFixed(0), alignment: Alignment.center),
                    _infoItem(context, "Bill No", tyre.purchaseBillNo, alignment: Alignment.centerRight),
                  ]),
                  _buildInfoRowGroup([
                    _infoItem(context, "Make", tyre.make),
                    _infoItem(context, "Model", tyre.model, alignment: Alignment.centerRight),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionWrapper(BuildContext context, String title, IconData icon, List<Widget> children) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isDark ? theme.cardColor : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isDark ? const Color(0xFF334155) : Colors.black.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
          childrenPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
          visualDensity: VisualDensity.compact,
          leading: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, size: 18, color: primaryColor),
          ),
          title: Text(
            title,
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: isDark ? Colors.white : textColor),
          ),
          subtitle: Text(
            "View ${title.toLowerCase()} details",
            style: TextStyle(fontSize: 10, color: isDark ? const Color(0xFF94A3B8) : secondaryTextColor),
          ),
          children: children.isEmpty
              ? [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12, top: 4),
                    child: Text(
                      "No records found",
                      style: TextStyle(color: isDark ? const Color(0xFF94A3B8) : secondaryTextColor, fontSize: 11, fontStyle: FontStyle.italic),
                    ),
                  )
                ]
              : children,
        ),
      ),
    );
  }

  Widget _buildHistoryCard(BuildContext context, TyreHistory h) {
    return _buildCardWrapper(
      context: context,
      title: h.movementTypeName ?? '--',
      date: _fmtDt(h.receiveDate ?? h.issueDate),
      icon: Icons.directions_car_outlined,
      children: [
        _buildInfoRowGroup([
          _infoItem(context, "Issue Location", h.issueLocationName),
          _infoItem(context, "Receive Location", h.receiptLocationName, alignment: Alignment.centerRight),
        ]),
        _buildInfoRowGroup([
          _infoItem(context, "Vehicle", h.vehicleNumber),
          _infoItem(context, "Position", h.tyrePositionName, alignment: Alignment.center),
          _infoItem(context, "Issue Date", _fmtDt(h.issueDate, isShort: true), alignment: Alignment.centerRight),
        ]),
        _buildInfoRowGroup([
          _infoItem(context, "Receive Date", _fmtDt(h.receiveDate, isShort: true)),
          _infoItem(context, "Start KM", h.startKms?.toStringAsFixed(0), alignment: Alignment.center),
          _infoItem(context, "End KM", h.endKms?.toStringAsFixed(0), alignment: Alignment.centerRight),
        ]),
        _buildInfoRowGroup([
          _infoItem(context, "Run KM", h.runKms?.toStringAsFixed(0)),
          _infoItem(context, "Vehicle Start KM", h.vehicleStartKms?.toStringAsFixed(0), alignment: Alignment.center),
          _infoItem(context, "Vehicle End KM", h.vehicleEndKms?.toStringAsFixed(0), alignment: Alignment.centerRight),
        ]),
        _buildInfoRowGroup([
          _infoItem(context, "Start Depth", h.issueNsd?.toStringAsFixed(0)),
          _infoItem(context, "End Depth", h.receiptNsd?.toStringAsFixed(0), alignment: Alignment.centerRight),
        ]),
        _buildInfoRowGroup([
          _infoItem(context, "Inventory Status", h.inventoryStatusName),
          _infoItem(context, "Stock Status", h.stockStatusName, alignment: Alignment.centerRight),
        ]),
        if (h.remarks != null && h.remarks!.isNotEmpty && h.remarks != 'null')
          _buildRichInfoRow(context, "Remarks: ", h.remarks!, isFullWidth: true),
      ],
    );
  }

  Widget _buildStatusHistoryCard(BuildContext context, StatusHistory s) {
    return _buildCardWrapper(
      context: context,
      title: 'Status Change',
      date: _fmtDt(s.createdAt),
      icon: Icons.sync_alt,
      children: [
        Row(
          children: [
            Expanded(child: _buildStatusBox(context, 'FROM', s.fromStatusName ?? '—')),
            const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Icon(Icons.arrow_forward, size: 16, color: secondaryTextColor)),
            Expanded(child: _buildStatusBox(context, 'TO', s.toStatusName ?? '—', highlight: true)),
          ],
        ),
        const SizedBox(height: 10),
        _buildRichInfoRow(context, "Changed by: ", s.createdBy ?? '—'),
      ],
    );
  }

  Widget _buildScrapCard(BuildContext context, ScrapDetail s) {
    return _buildCardWrapper(
      context: context,
      title: 'Scrap Entry',
      date: _fmtDt(s.scrapDate),
      icon: Icons.delete_outline,
      children: [
        _buildInfoRowGroup([
          _infoItem(context, "Location", s.locationName),
          _infoItem(context, "Vendor", s.vendorName, alignment: Alignment.centerRight),
        ]),
        if (s.remarks != null)
          _buildRichInfoRow(context, "Remarks: ", s.remarks!, isFullWidth: true),
      ],
    );
  }

  Widget _buildRemouldCard(BuildContext context, RemouldDetail r) {
    return _buildCardWrapper(
      context: context,
      title: 'Remould Entry',
      date: _fmtDt(r.remouldDate),
      icon: Icons.autorenew,
      children: [
        _buildInfoRowGroup([
          _infoItem(context, "Location", r.locationName),
          _infoItem(context, "Vendor", r.vendorName, alignment: Alignment.center),
          _infoItem(context, "Cost", r.cost?.toStringAsFixed(0), alignment: Alignment.centerRight),
        ]),
      ],
    );
  }

  Widget _buildClaimCard(BuildContext context, ClaimDetail c) {
    return _buildCardWrapper(
      context: context,
      title: 'Claim Entry',
      date: _fmtDt(c.claimDate),
      icon: Icons.verified_user_outlined,
      children: [
        _buildInfoRowGroup([
          _infoItem(context, "Location", c.locationName),
          _infoItem(context, "Vendor", c.vendorName, alignment: Alignment.center),
          _infoItem(context, "Status", c.status, alignment: Alignment.centerRight),
        ]),
      ],
    );
  }

  Widget _buildTransferCard(BuildContext context, StockTransferDetail t) {
    return _buildCardWrapper(
      context: context,
      title: 'Transfer #${t.stnNumber ?? '—'}',
      date: _fmtDt(t.transferDate),
      icon: Icons.swap_horiz,
      children: [
        _buildInfoRowGroup([
          _infoItem(context, "From Loc", t.fromLocationName),
          _infoItem(context, "To Loc", t.toLocationName, alignment: Alignment.centerRight),
        ]),
        _buildInfoRowGroup([
          _infoItem(context, "From Store", t.fromStoreName),
          _infoItem(context, "To Store", t.toStoreName, alignment: Alignment.centerRight),
        ]),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // HELPERS
  // ---------------------------------------------------------------------------

  Widget _buildCardWrapper({
    required BuildContext context,
    required String title,
    required String date,
    required IconData icon,
    required List<Widget> children,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? theme.cardColor : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
            child: Row(
              children: [
                Icon(icon, size: 14, color: primaryColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                      color: isDark ? Colors.white : textColor,
                    ),
                  ),
                ),
                Text(
                  date,
                  style: TextStyle(
                    fontSize: 9,
                    color: isDark ? const Color(0xFF94A3B8) : secondaryTextColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Padding(padding: const EdgeInsets.all(12), child: Column(children: children)),
        ],
      ),
    );
  }

  Widget _buildInfoRowGroup(List<Widget?> items) {
    final visibleItems = items.where((item) => item != null).cast<Widget>().toList();
    if (visibleItems.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: visibleItems,
      ),
    );
  }

  Widget? _infoItem(BuildContext context, String label, String? value, {Alignment alignment = Alignment.centerLeft}) {
    final displayValue = (value == null || value.isEmpty || value == 'null' || value == '—') ? '--' : value;
    return Expanded(
      child: _buildRichInfoRow(context, "$label: ", displayValue, alignment: alignment),
    );
  }

  Widget _buildRichInfoRow(
    BuildContext context,
    String label,
    String value, {
    bool isFullWidth = false,
    Alignment alignment = Alignment.centerLeft,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRight = alignment == Alignment.centerRight;
    final isCenter = alignment == Alignment.center;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: isRight ? CrossAxisAlignment.end : (isCenter ? CrossAxisAlignment.center : CrossAxisAlignment.start),
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: isDark ? const Color(0xFFCBD5E1) : Colors.grey.shade700,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          value,
          maxLines: isFullWidth ? 4 : 2,
          overflow: TextOverflow.ellipsis,
          textAlign: isRight ? TextAlign.right : (isCenter ? TextAlign.center : TextAlign.left),
          style: TextStyle(
            color: isDark ? Colors.white : textColor,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ],
    );

    if (isFullWidth) {
      return SizedBox(
        width: double.infinity,
        child: content,
      );
    }

    return Align(
      alignment: alignment,
      child: content,
    );
  }

  Widget _buildStatusBox(BuildContext context, String label, String value, {bool highlight = false}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: highlight
            ? (isDark ? const Color(0xFF064E3B) : const Color(0xFFECFDF5))
            : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC)),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: highlight
              ? (isDark ? const Color(0xFF047857) : const Color(0xFFBBF7D0))
              : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w700,
              color: highlight
                  ? (isDark ? const Color(0xFF6EE7B7) : const Color(0xFF15803D))
                  : (isDark ? const Color(0xFF94A3B8) : secondaryTextColor),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: highlight
                  ? (isDark ? const Color(0xFFA7F3D0) : const Color(0xFF166534))
                  : (isDark ? Colors.white : textColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistorySection(BuildContext context, List<TyreHistory> data) =>
      _buildSectionWrapper(context, 'Tyre History', Icons.history, data.map((item) => _buildHistoryCard(context, item)).toList());
  Widget _buildStatusHistorySection(BuildContext context, List<StatusHistory> data) =>
      _buildSectionWrapper(context, 'Status History', Icons.swap_vert_circle_outlined, data.map((item) => _buildStatusHistoryCard(context, item)).toList());
  Widget _buildScrapSection(BuildContext context, List<ScrapDetail> data) =>
      _buildSectionWrapper(context, 'Scrap', Icons.delete_outline, data.map((item) => _buildScrapCard(context, item)).toList());
  Widget _buildRemouldSection(BuildContext context, List<RemouldDetail> data) =>
      _buildSectionWrapper(context, 'Remould', Icons.autorenew, data.map((item) => _buildRemouldCard(context, item)).toList());
  Widget _buildClaimSection(BuildContext context, List<ClaimDetail> data) =>
      _buildSectionWrapper(context, 'Claim', Icons.verified_user_outlined, data.map((item) => _buildClaimCard(context, item)).toList());
  Widget _buildTransferSection(BuildContext context, List<StockTransferDetail> data) =>
      _buildSectionWrapper(context, 'Stock Transfer', Icons.swap_horiz, data.map((item) => _buildTransferCard(context, item)).toList());

  String _fmtDt(String? dt, {bool isShort = false}) {
    if (dt == null || dt.isEmpty || dt == 'null') return '—';
    try {
      final parsed = DateTime.parse(dt);
      return DateFormat(isShort ? 'dd MMM yyyy' : 'dd MMM yy hh:mm a').format(parsed);
    } catch (_) {
      return dt;
    }
  }
}
