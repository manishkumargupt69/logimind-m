import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/widgets/widgets.dart';
import '../../../controllers/trip_execution_detail_controller.dart';
import '../../../models/trip_execution_detail_model.dart';
import '../trip_ghu_scanner_sheet.dart';

class TripGhuTab extends StatelessWidget {
  final TripExecutionDetailController controller;
  final TripRouteSegmentItem segment;
  final void Function(TripRouteSegmentItem segment, List<TripGhuExecutionItem> scannedGhus, String opPrefix)
      onOpenScannedExecutionDialog;
  final void Function(TripConsignmentItem cn, {String? packageNumber}) onOpenDepsDialog;

  const TripGhuTab({
    super.key,
    required this.controller,
    required this.segment,
    required this.onOpenScannedExecutionDialog,
    required this.onOpenDepsDialog,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() => _buildGhuContent(context, theme));
  }

  Widget _buildGhuContent(BuildContext context, ThemeData theme) {
    final allGhuItems = segment.ghuItems;
    final pendingGhus = allGhuItems.where((g) => !controller.isGhuScanned(g)).toList();
    final scannedGhus = allGhuItems.where((g) => controller.isGhuScanned(g)).toList();
    // Only scanned items that have not yet been submitted / loaded
    final unsubmittedScannedGhus = scannedGhus.where((g) => !g.isCompleted).toList();

    // Determine operation prefix: Load for origin/stop 1, Unload for destination/last stop
    final String opPrefix = () {
      if (segment.unloadCns.isNotEmpty && segment.loadCns.isEmpty) return 'Unload';
      if (segment.loadCns.isNotEmpty && segment.unloadCns.isEmpty) return 'Load';
      if (segment.sequence == 1) return 'Load';
      if (controller.isLastSegment(controller.routeSegments.indexOf(segment))) return 'Unload';
      return 'Load';
    }();

    final pendingTitle = '$opPrefix Pending GHUs';
    final scannedTitle = '$opPrefix Scanned GHUs';

    final activeTab = controller.ghuFilterTab.value;
    final isStepDone = controller.isSegmentFinished(segment);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ─── Filter Tabs: All, Pending, Scanned ─
        _buildGhuFilterSegmentedTabs(
          activeTab: activeTab,
          allCount: allGhuItems.length,
          pendingCount: pendingGhus.length,
          scannedCount: scannedGhus.length,
        ),
        const SizedBox(height: 14),

        // ─── Section 1: Pending GHUs ──
        if (activeTab == 'ALL' || activeTab == 'PENDING') ...[
          _buildGhuSectionHeader(
            title: pendingTitle,
            count: pendingGhus.length,
            icon: Icons.format_list_bulleted_rounded,
            color: const Color(0xFF0284C7),
            actionButton: isStepDone
                ? const SizedBox.shrink()
                : _buildStartScanningButton(context, segment),
          ),
          const SizedBox(height: 10),
          if (pendingGhus.isEmpty)
            _buildEmptyTableBody('No pending GHUs found.')
          else
            Column(
              children: pendingGhus.map((ghu) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildGhuItemCard(segment, ghu, theme),
                );
              }).toList(),
            ),
          const SizedBox(height: 16),
        ],

        // ─── Section 2: Scanned GHUs ──
        if (activeTab == 'ALL' || activeTab == 'SCANNED') ...[
          _buildGhuSectionHeader(
            title: scannedTitle,
            count: scannedGhus.length,
            icon: Icons.check_circle_outline_rounded,
            color: const Color(0xFF059669),
            actionButton: const SizedBox.shrink(),
          ),
          const SizedBox(height: 10),
          if (scannedGhus.isEmpty)
            _buildEmptyTableBody('No GHUs scanned yet.')
          else
            Column(
              children: scannedGhus.map((ghu) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildGhuItemCard(segment, ghu, theme),
                );
              }).toList(),
            ),
          if (!isStepDone && unsubmittedScannedGhus.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildLoadScannedButton(segment, unsubmittedScannedGhus, opPrefix),
            const SizedBox(height: 16),
          ],
        ],

        if (!isStepDone && activeTab == 'PENDING' && unsubmittedScannedGhus.isNotEmpty) ...[
          _buildLoadScannedButton(segment, unsubmittedScannedGhus, opPrefix),
          const SizedBox(height: 16),
        ],
      ],
    );
  }

  Widget _buildLoadScannedButton(
    TripRouteSegmentItem segment,
    List<TripGhuExecutionItem> scannedGhus,
    String opPrefix,
  ) {
    final canSubmit = scannedGhus.isNotEmpty;
    return SizedBox(
      width: double.infinity,
      height: 42,
      child: ElevatedButton.icon(
        onPressed: canSubmit
            ? () => onOpenScannedExecutionDialog(segment, scannedGhus, opPrefix)
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF10B981),
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFD1FAE5),
          disabledForegroundColor: const Color(0xFF6EE7B7),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(
              color: canSubmit ? const Color(0xFF059669) : const Color(0xFFA7F3D0),
              width: 1,
            ),
          ),
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.3,
          ),
        ),
        icon: Icon(
          opPrefix == 'Load' ? Icons.upload_rounded : Icons.download_rounded,
          size: 18,
        ),
        label: Text(
          canSubmit ? '$opPrefix Scanned (${scannedGhus.length})' : '$opPrefix Scanned',
        ),
      ),
    );
  }

  Widget _buildStartScanningButton(BuildContext context, TripRouteSegmentItem segment) {
    return SizedBox(
      height: 30,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF10B981),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          elevation: 0,
        ),
        onPressed: () {
          TripGhuScannerSheet.show(
            context: context,
            segment: segment,
            controller: controller,
          );
        },
        icon: const Icon(Icons.qr_code_scanner_rounded, size: 14),
        label: const Text(
          'Scanning',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildEmptyTableBody(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Center(
        child: Text(
          message,
          style: const TextStyle(
            fontStyle: FontStyle.italic,
            fontSize: 12.5,
            color: Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  Widget _buildGhuFilterSegmentedTabs({
    required String activeTab,
    required int allCount,
    required int pendingCount,
    required int scannedCount,
  }) {
    return Container(
      padding: const EdgeInsets.all(3.5),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildGhuFilterTabItem(
              title: 'All',
              count: allCount,
              isSelected: activeTab == 'ALL',
              activeColor: const Color(0xFF0F172A),
              onTap: () => controller.setGhuFilterTab('ALL'),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _buildGhuFilterTabItem(
              title: 'Pending',
              count: pendingCount,
              isSelected: activeTab == 'PENDING',
              activeColor: const Color(0xFF0284C7),
              onTap: () => controller.setGhuFilterTab('PENDING'),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _buildGhuFilterTabItem(
              title: 'Scanned',
              count: scannedCount,
              isSelected: activeTab == 'SCANNED',
              activeColor: const Color(0xFF059669),
              onTap: () => controller.setGhuFilterTab('SCANNED'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGhuFilterTabItem({
    required String title,
    required int count,
    required bool isSelected,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          border: isSelected
              ? Border.all(color: activeColor.withValues(alpha: 0.2), width: 1.0)
              : null,
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 1.5),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected ? activeColor : const Color(0xFF64748B),
              ),
            ),
            const SizedBox(width: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
              decoration: BoxDecoration(
                color: isSelected
                    ? activeColor.withValues(alpha: 0.12)
                    : const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? activeColor : const Color(0xFF64748B),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGhuSectionHeader({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
    required Widget actionButton,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, size: 16, color: color),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        actionButton,
      ],
    );
  }

  Widget _buildGhuItemCard(
    TripRouteSegmentItem segment,
    TripGhuExecutionItem ghu,
    ThemeData theme,
  ) {
    final isStepDone = controller.isSegmentFinished(segment);
    final isDone = controller.isGhuScanned(ghu);

    final isLoad = ghu.isLoad;
    final typeColor = isLoad ? const Color(0xFF0284C7) : const Color(0xFF7C3AED);

    String ghuNum = (ghu.ghu.ghuNumber.isNotEmpty &&
            ghu.ghu.ghuNumber != '-' &&
            ghu.ghu.ghuNumber != '—')
        ? ghu.ghu.ghuNumber
        : ghu.displayGhuNumber;
    if (ghuNum.contains(',')) {
      final parts =
          ghuNum.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
      if (parts.isNotEmpty) {
        final itemIdx = (ghu.index - 1) % parts.length;
        ghuNum = parts[itemIdx];
      }
    }

    final hasValidGhuNum = ghuNum != '—' && ghuNum.isNotEmpty && ghuNum != '-';
    final hasDistinctSerial = hasValidGhuNum && !ghu.displayGhuName.contains(ghuNum);
    final titleText = hasDistinctSerial ? ghuNum : ghu.displayGhuName;
    final subtitleText = hasDistinctSerial ? ghu.displayGhuName : ghu.cnNumber;

    return CommonItemCard(
      index: ghu.index,
      indexWidget: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFFE0E7FF),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          '#${ghu.index}',
          style: const TextStyle(
            color: Color(0xFF3730A3),
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: titleText,
      subtitle: subtitleText,
      tag: CommonCardBadge.dot(
        label: isDone
            ? (ghu.isCompleted ? 'COMPLETED' : 'SCANNED')
            : (isStepDone ? 'NOT SCANNED' : 'PENDING'),
        color: isDone
            ? (ghu.isCompleted ? const Color(0xFF10B981) : const Color(0xFF059669))
            : (isStepDone ? const Color(0xFF94A3B8) : const Color(0xFFF59E0B)),
      ),
      actions: [
        if (!isDone && !isStepDone)
          SizedBox(
            height: 28,
            child: ElevatedButton.icon(
              onPressed: () {
                controller.selectedPendingGhuKeys.clear();
                controller.selectedPendingGhuKeys.add(ghu.uniqueKey);
                controller.scanSelectedGhus();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: typeColor,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                visualDensity: VisualDensity.compact,
              ),
              icon: const Icon(Icons.arrow_forward_rounded, size: 13),
              label: const Text(
                'Scan Now',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        if (isDone && !isStepDone && !ghu.isCompleted)
          CommonItemCardIconButton(
            icon: Icons.undo_rounded,
            backgroundColor: const Color(0xFFFEF2F2),
            iconColor: const Color(0xFFDC2626),
            onTap: () => controller.undoSingleGhu(ghu),
          ),
        if (isDone && !isStepDone)
          CommonItemCardIconButton(
            icon: Icons.warning_amber_rounded,
            backgroundColor: const Color(0xFFFEF3C7),
            iconColor: const Color(0xFFD97706),
            onTap: () => onOpenDepsDialog(ghu.consignment, packageNumber: ghu.displayGhuNumber.isNotEmpty ? ghu.displayGhuNumber : null),
          ),
      ],
      bodyPadding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'CN: ${ghu.cnNumber}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: typeColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  ghu.operationType.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: typeColor,
                  ),
                ),
              ),
            ],
          ),
          if (isDone) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 14,
                          color: Color(0xFF059669),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          ghu.isCompleted ? 'Loaded & Completed' : 'Scanned & Ready',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF047857),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (!isStepDone && !ghu.isCompleted) ...[
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () => controller.undoSingleGhu(ghu),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFDC2626),
                      side: const BorderSide(color: Color(0xFFFCA5A5)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    ),
                    icon: const Icon(Icons.undo_rounded, size: 13),
                    label: const Text(
                      'Undo',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}
