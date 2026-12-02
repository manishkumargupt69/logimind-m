import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import 'package:transportation/core/widgets/dialogs/common_form_dialog.dart';
import '../../controllers/trip_execution_detail_controller.dart';
import '../../models/trip_execution_detail_model.dart';

class TripSkipRescheduleDialog extends StatefulWidget {
  final String tripId;
  final TripRouteSegmentItem segment;
  final TripExecutionDetailController controller;

  const TripSkipRescheduleDialog({
    super.key,
    required this.tripId,
    required this.segment,
    required this.controller,
  });

  @override
  State<TripSkipRescheduleDialog> createState() => _TripSkipRescheduleDialogState();
}

class _TripSkipRescheduleDialogState extends State<TripSkipRescheduleDialog> {
  String _selectedActionType = 'Skip'; // 'Skip' or 'Reschedule'
  String? _selectedAfterSegmentId;

  List<TripRouteSegmentItem> get _eligibleAfterLocations {
    final segments = widget.controller.routeSegments;
    if (segments.length <= 2) return [];

    final currentIndex = segments.indexWhere((s) => s.id == widget.segment.id);
    if (currentIndex < 0) return [];

    // Drops between current location and end location, excluding starting and ending points
    return segments.asMap().entries.where((entry) {
      final idx = entry.key;
      final s = entry.value;
      return idx > currentIndex && idx < segments.length - 1 && s.id != widget.segment.id;
    }).map((e) => e.value).toList();
  }

  @override
  void initState() {
    super.initState();
    final eligible = _eligibleAfterLocations;
    if (eligible.isNotEmpty) {
      _selectedAfterSegmentId = eligible.first.id;
    }
  }
  final TextEditingController _reasonController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  void _closeDialog() {
    if (mounted && Navigator.of(context).canPop()) {
      Navigator.of(context).pop(true);
      return;
    }
    Get.back();
  }

  Future<void> _handleSubmit() async {
    final reasonText = _reasonController.text.trim();
    if (reasonText.isEmpty) {
      SnackbarHelper.showWarning(
        'Please enter a reason.',
        title: 'Validation Error',
      );
      return;
    }

    if (_selectedActionType == 'Reschedule') {
      final eligible = _eligibleAfterLocations;
      if (eligible.isEmpty) {
        SnackbarHelper.showWarning(
          'No intermediate drop locations available to reschedule after.',
          title: 'Not Allowed',
        );
        return;
      }
      if (_selectedAfterSegmentId == null || _selectedAfterSegmentId!.isEmpty) {
        SnackbarHelper.showWarning(
          'Please select an after location.',
          title: 'Validation Error',
        );
        return;
      }

      final existingIds = widget.controller.routeSegments.map((s) => s.id).toList();
      existingIds.remove(widget.segment.id);
      final targetIndex = existingIds.indexOf(_selectedAfterSegmentId!);
      if (targetIndex != -1) {
        existingIds.insert(targetIndex + 1, widget.segment.id);
      } else {
        existingIds.add(widget.segment.id);
      }

      setState(() => _isSubmitting = true);

      final success = await widget.controller.submitRescheduleLocation(
        routeSegmentId: widget.segment.id,
        reason: reasonText,
        sequence: existingIds,
      );

      if (!mounted) return;
      setState(() => _isSubmitting = false);

      if (success) {
        _closeDialog();
      }
      return;
    }

    setState(() => _isSubmitting = true);

    final success = await widget.controller.submitSkipLocation(
      routeSegmentId: widget.segment.id,
      actionType: _selectedActionType,
      reason: reasonText,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (success) {
      _closeDialog();
    }
  }

  Widget _buildActionTypePill(String type) {
    final isSelected = _selectedActionType == type;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedActionType = type;
          if (type == 'Reschedule' && _selectedAfterSegmentId == null && _eligibleAfterLocations.isNotEmpty) {
            _selectedAfterSegmentId = _eligibleAfterLocations.first.id;
          }
        });
      },
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: isSelected ? Border.all(color: const Color(0xFFE2E8F0)) : null,
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          type,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? const Color(0xFF1E293B) : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          ElevatedButton.icon(
            onPressed: _isSubmitting ? null : _closeDialog,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            icon: const Icon(Icons.close, size: 16, color: Colors.white),
            label: const Text(
              'Cancel',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: _isSubmitting ? null : _handleSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4F46E5),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: _isSubmitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check, size: 16, color: Colors.white),
                      SizedBox(width: 6),
                      Text(
                        'Submit',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.of(context).size.height;
    final screenW = MediaQuery.of(context).size.width;

    return CommonFormDialog(
      title: 'Skip / Reschedule Location',
      maxHeight: screenH * 0.85,
      maxWidth: screenW.clamp(320.0, 520.0),
      headerColor: const Color(0xFF385386),
      showCloseIcon: true,
      onClose: _closeDialog,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      showFooter: true,
      customFooter: _buildFooter(),
      children: [
        // ── Action Type * ──────────────────────────────────────
        Row(
          children: const [
            Text(
              'Action Type',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            SizedBox(width: 4),
            Text(
              '*',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildActionTypePill('Skip'),
              const SizedBox(width: 4),
              _buildActionTypePill('Reschedule'),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // ── Info Banner ────────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFBFDBFE)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 18,
                color: Color(0xFF2563EB),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _selectedActionType == 'Skip'
                      ? 'The whole location will be skipped. You will no longer be able to arrive, load, unload, or depart from this location.'
                      : 'The location sequence will be changed. Please select the location after which this location should be rescheduled.',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF1E40AF),
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        if (_selectedActionType == 'Reschedule') ...[
          const SizedBox(height: 16),
          Row(
            children: const [
              Text(
                'After Location',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              SizedBox(width: 4),
              Text(
                '*',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_eligibleAfterLocations.isEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Text(
                'No intermediate drop locations available to reschedule after.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF64748B),
                  fontStyle: FontStyle.italic,
                ),
              ),
            )
          else
            DropdownButtonFormField<String>(
              value: _selectedAfterSegmentId,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF4F46E5), width: 1.5),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              items: _eligibleAfterLocations.map((seg) {
                return DropdownMenuItem<String>(
                  value: seg.id,
                  child: Text(
                    seg.displaySequenceAndLocation,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B)),
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (val) {
                setState(() => _selectedAfterSegmentId = val);
              },
            ),
        ],

        // ── Reason * ───────────────────────────────────────────
        Row(
          children: const [
            Text(
              'Reason',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            SizedBox(width: 4),
            Text(
              '*',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        TextFormField(
          controller: _reasonController,
          maxLines: 4,
          minLines: 3,
          style: const TextStyle(fontSize: 13.5, color: Color(0xFF1E293B)),
          decoration: InputDecoration(
            hintText: 'Enter Reason',
            hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
            contentPadding: const EdgeInsets.all(12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF4F46E5), width: 1.5),
            ),
            filled: true,
            fillColor: Colors.white,
          ),
        ),
      ],
    );
  }
}
