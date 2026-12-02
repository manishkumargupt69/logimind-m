import 'package:flutter/material.dart';

/// A standardized confirmation dialog used across the application for deletions,
/// cancellations, and critical confirmation prompts.
///
/// Features:
/// - Circular icon header (defaults to amber warning icon `Color(0xFFD97706)`).
/// - Bold title and descriptive message.
/// - Optional amber/warning info banner (e.g. material issue warning in JobSheet).
/// - Optional reason input field with validation (for deletion reasons).
/// - Optional custom content widget.
/// - Outlined Cancel button and styled Confirm/Delete button.
/// - Dark mode support.
class CommonConfirmationDialog extends StatefulWidget {
  /// The dialog title (e.g., 'Remove Tyre', 'Delete Complaint').
  final String title;

  /// The descriptive confirmation message.
  final String message;

  /// Optional text displayed in an amber info banner box.
  final String? infoBannerText;

  /// Optional custom banner widget.
  final Widget? bannerWidget;

  /// Optional custom body content injected below the message/banner.
  final Widget? content;

  /// Whether to display a text field for entering a reason. Defaults to `false`.
  final bool showReasonField;

  /// Whether the reason input is mandatory to proceed. Defaults to `false`.
  final bool isReasonRequired;

  /// Label for the reason text field. Defaults to `'Reason'`.
  final String? reasonLabel;

  /// Hint text for the reason text field. Defaults to `'Enter reason...'`.
  final String? reasonHintText;

  /// Maximum lines for the reason text field. Defaults to `2`.
  final int reasonMaxLines;

  /// Optional external controller for the reason field.
  final TextEditingController? reasonController;

  /// Text for the confirm button. Defaults to `'Delete'`.
  final String confirmText;

  /// Text for the cancel button. Defaults to `'Cancel'`.
  final String cancelText;

  /// Background color for the confirm button. Defaults to `Color(0xFFDC2626)`.
  final Color? confirmColor;

  /// Text color for the confirm button. Defaults to `Colors.white`.
  final Color? confirmTextColor;

  /// Icon displayed in the top circular container. Defaults to `Icons.warning_amber_rounded`.
  final IconData icon;

  /// Icon color. Defaults to `Color(0xFFD97706)`.
  final Color? iconColor;

  /// Background color of the circular icon container. Defaults to `Color(0xFFFEF3C7)`.
  final Color? iconBackgroundColor;

  /// Callback when confirmed.
  final VoidCallback? onConfirm;

  /// Callback when confirmed providing the entered reason string.
  final ValueChanged<String>? onConfirmWithReason;

  /// Callback when cancelled.
  final VoidCallback? onCancel;

  const CommonConfirmationDialog({
    super.key,
    required this.title,
    required this.message,
    this.infoBannerText,
    this.bannerWidget,
    this.content,
    this.showReasonField = false,
    this.isReasonRequired = false,
    this.reasonLabel,
    this.reasonHintText,
    this.reasonMaxLines = 2,
    this.reasonController,
    this.confirmText = 'Delete',
    this.cancelText = 'Cancel',
    this.confirmColor,
    this.confirmTextColor,
    this.icon = Icons.warning_amber_rounded,
    this.iconColor,
    this.iconBackgroundColor,
    this.onConfirm,
    this.onConfirmWithReason,
    this.onCancel,
  });

  @override
  State<CommonConfirmationDialog> createState() =>
      _CommonConfirmationDialogState();
}

class _CommonConfirmationDialogState extends State<CommonConfirmationDialog> {
  late final TextEditingController _reasonCtrl;
  bool _ownsController = false;
  String? _reasonError;

  @override
  void initState() {
    super.initState();
    if (widget.reasonController != null) {
      _reasonCtrl = widget.reasonController!;
    } else {
      _reasonCtrl = TextEditingController();
      _ownsController = true;
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _reasonCtrl.dispose();
    }
    super.dispose();
  }

  void _handleConfirm() {
    if (widget.showReasonField && widget.isReasonRequired) {
      if (_reasonCtrl.text.trim().isEmpty) {
        setState(() {
          _reasonError = 'Reason is required';
        });
        return;
      }
    }

    Navigator.of(context).pop(true);
    widget.onConfirm?.call();
    widget.onConfirmWithReason?.call(_reasonCtrl.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final effectiveIconBg = widget.iconBackgroundColor ??
        (isDark ? const Color(0xFF78350F).withValues(alpha: 0.4) : const Color(0xFFFEF3C7));

    final effectiveIconColor = widget.iconColor ??
        (isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706));

    final effectiveConfirmColor = widget.confirmColor ?? const Color(0xFFDC2626);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      surfaceTintColor: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Top circular warning icon
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: effectiveIconBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                widget.icon,
                color: effectiveIconColor,
                size: 32,
              ),
            ),
            const SizedBox(height: 16),

            // Title
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
                color: isDark ? Colors.white : const Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),

            // Description / Message
            Text(
              widget.message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
                height: 1.35,
              ),
            ),

            // Optional info banner
            if (widget.bannerWidget != null) ...[
              const SizedBox(height: 14),
              widget.bannerWidget!,
            ] else if (widget.infoBannerText != null &&
                widget.infoBannerText!.isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF451A03).withValues(alpha: 0.5)
                      : const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF78350F)
                        : const Color(0xFFFDE68A),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 18,
                      color: isDark
                          ? const Color(0xFFFCD34D)
                          : const Color(0xFFB45309),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.infoBannerText!,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isDark
                              ? const Color(0xFFFDE68A)
                              : const Color(0xFF92400E),
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Custom content if provided
            if (widget.content != null) ...[
              const SizedBox(height: 12),
              widget.content!,
            ],

            // Optional Reason Input Field
            if (widget.showReasonField) ...[
              const SizedBox(height: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.reasonLabel != null) ...[
                    Text(
                      widget.reasonLabel!,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? const Color(0xFFCBD5E1)
                            : const Color(0xFF334155),
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],
                  TextField(
                    controller: _reasonCtrl,
                    maxLines: widget.reasonMaxLines,
                    onChanged: (val) {
                      if (_reasonError != null && val.trim().isNotEmpty) {
                        setState(() {
                          _reasonError = null;
                        });
                      }
                    },
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    decoration: InputDecoration(
                      hintText: widget.reasonHintText ?? 'Enter reason...',
                      hintStyle: TextStyle(
                        fontSize: 12.5,
                        color: isDark
                            ? const Color(0xFF64748B)
                            : Colors.grey.shade400,
                      ),
                      errorText: _reasonError,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      filled: true,
                      fillColor: isDark
                          ? const Color(0xFF0F172A)
                          : const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: isDark
                              ? const Color(0xFF334155)
                              : Colors.grey.shade300,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: isDark
                              ? const Color(0xFF334155)
                              : Colors.grey.shade300,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: theme.primaryColor,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 20),

            // Action buttons row
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pop(false);
                      widget.onCancel?.call();
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      side: BorderSide(
                        color: isDark
                            ? const Color(0xFF475569)
                            : Colors.grey.shade300,
                      ),
                    ),
                    child: Text(
                      widget.cancelText,
                      style: TextStyle(
                        color: isDark
                            ? const Color(0xFFCBD5E1)
                            : Colors.grey.shade700,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _handleConfirm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: effectiveConfirmColor,
                      foregroundColor:
                          widget.confirmTextColor ?? Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      widget.confirmText,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Helper function to display the standardized [CommonConfirmationDialog].
///
/// Returns `true` if the user confirmed, `false` or `null` if cancelled.
Future<bool?> showCommonConfirmationDialog({
  required BuildContext context,
  required String title,
  required String message,
  String? infoBannerText,
  Widget? bannerWidget,
  Widget? content,
  bool showReasonField = false,
  bool isReasonRequired = false,
  String? reasonLabel,
  String? reasonHintText,
  int reasonMaxLines = 2,
  TextEditingController? reasonController,
  String confirmText = 'Delete',
  String cancelText = 'Cancel',
  Color? confirmColor,
  Color? confirmTextColor,
  IconData icon = Icons.warning_amber_rounded,
  Color? iconColor,
  Color? iconBackgroundColor,
  VoidCallback? onConfirm,
  ValueChanged<String>? onConfirmWithReason,
  VoidCallback? onCancel,
  bool barrierDismissible = true,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (ctx) {
      return CommonConfirmationDialog(
        title: title,
        message: message,
        infoBannerText: infoBannerText,
        bannerWidget: bannerWidget,
        content: content,
        showReasonField: showReasonField,
        isReasonRequired: isReasonRequired,
        reasonLabel: reasonLabel,
        reasonHintText: reasonHintText,
        reasonMaxLines: reasonMaxLines,
        reasonController: reasonController,
        confirmText: confirmText,
        cancelText: cancelText,
        confirmColor: confirmColor,
        confirmTextColor: confirmTextColor,
        icon: icon,
        iconColor: iconColor,
        iconBackgroundColor: iconBackgroundColor,
        onConfirm: onConfirm,
        onConfirmWithReason: onConfirmWithReason,
        onCancel: onCancel,
      );
    },
  );
}
