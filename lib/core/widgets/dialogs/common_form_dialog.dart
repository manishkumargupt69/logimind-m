import 'package:flutter/material.dart';

/// A standardized, premium modal form dialog used across the application.
///
/// Features:
/// - Standardized gradient/primary header with rounded top corners, title, optional badge, and close button.
/// - Flexible scrollable content body with keyboard awareness and constraint control.
/// - Dynamic action buttons in the footer:
///   - [Close] (left-aligned outlined button)
///   - [Save] (outlined primary button for in-place saves)
///   - [Save & Close] / [Submit] (filled primary button for save and close actions)
///   - Custom action widgets or custom footer replacement.
class CommonFormDialog extends StatelessWidget {
  /// The title text displayed in the header.
  final String title;

  /// Optional badge text (e.g. "0 Added", "3 Selected") displayed next to title.
  final String? badgeText;

  /// Optional custom badge widget.
  final Widget? badgeWidget;

  /// Whether to display the circular close icon on the top right.
  final bool showCloseIcon;

  /// Callback when the close icon is tapped. Defaults to `Navigator.of(context).pop()`.
  final VoidCallback? onClose;

  /// Optional header trailing widget (e.g., custom icon buttons).
  final Widget? headerTrailing;

  /// Custom background color for header. Defaults to `Theme.of(context).colorScheme.primary`.
  final Color? headerColor;

  /// The main content widget inside the dialog body.
  final Widget? content;

  /// Alternatively, a list of child widgets displayed in a Column.
  final List<Widget>? children;

  /// Optional widget displayed above the scrollable content (e.g. warning banner, deadline banner).
  final Widget? topContent;

  /// Optional widget displayed below the scrollable content but above the footer.
  final Widget? bottomContent;

  /// Whether the body content is scrollable. Defaults to `true`.
  final bool scrollable;

  /// Body content padding. Defaults to `EdgeInsets.all(16)`.
  final EdgeInsetsGeometry? contentPadding;

  /// Maximum height constraint for the dialog.
  final double? maxHeight;

  /// Maximum width constraint for the dialog.
  final double? maxWidth;

  /// Whether to display the bottom footer bar. Defaults to `true`.
  final bool showFooter;

  /// Footer container padding. Defaults to `EdgeInsets.symmetric(horizontal: 16, vertical: 12)`.
  final EdgeInsetsGeometry? footerPadding;

  /// Background color for footer container. Defaults to `Colors.grey.shade50`.
  final Color? footerColor;

  /// Whether to show the Close button on the left of footer. Defaults to `true`.
  final bool showCloseButton;

  /// Text for the Close button. Defaults to `'Close'`.
  final String closeButtonText;

  /// Callback for the Close button. Defaults to [onClose] or `Navigator.of(context).pop()`.
  final VoidCallback? onCloseButton;

  /// Custom button style for the Close button.
  final ButtonStyle? closeButtonStyle;

  /// Whether to show the Save button in footer. Defaults to `false`.
  final bool showSaveButton;

  /// Text for the Save button. Defaults to `'Save'`.
  final String saveButtonText;

  /// Callback when Save button is tapped.
  final VoidCallback? onSave;

  /// Whether the Save button is currently in loading state.
  final bool isSaving;

  /// Custom button style for the Save button.
  final ButtonStyle? saveButtonStyle;

  /// Whether to show the Save & Close (or Submit) button in footer.
  final bool showSaveAndCloseButton;

  /// Text for the Save & Close button. Defaults to `'Save & Close'`.
  final String saveAndCloseButtonText;

  /// Callback when Save & Close button is tapped.
  final VoidCallback? onSaveAndClose;

  /// Whether the Save & Close button is currently in loading state.
  final bool isSavingAndClosing;

  /// Custom button style for the Save & Close button.
  final ButtonStyle? saveAndCloseButtonStyle;

  /// Optional inset padding from screen borders. Defaults to `EdgeInsets.symmetric(horizontal: 10, vertical: 20)`.
  final EdgeInsets? insetPadding;

  /// Optional custom action buttons shown in the footer.
  final List<Widget>? customActions;

  /// Optional complete replacement for the footer widget.
  final Widget? customFooter;

  const CommonFormDialog({
    super.key,
    required this.title,
    this.badgeText,
    this.badgeWidget,
    this.showCloseIcon = true,
    this.onClose,
    this.headerTrailing,
    this.headerColor,
    this.content,
    this.children,
    this.topContent,
    this.bottomContent,
    this.scrollable = true,
    this.contentPadding,
    this.maxHeight,
    this.maxWidth,
    this.insetPadding,
    this.showFooter = true,
    this.footerPadding,
    this.footerColor,
    this.showCloseButton = true,
    this.closeButtonText = 'Close',
    this.onCloseButton,
    this.closeButtonStyle,
    this.showSaveButton = false,
    this.saveButtonText = 'Save',
    this.onSave,
    this.isSaving = false,
    this.saveButtonStyle,
    this.showSaveAndCloseButton = false,
    this.saveAndCloseButtonText = 'Save & Close',
    this.onSaveAndClose,
    this.isSavingAndClosing = false,
    this.saveAndCloseButtonStyle,
    this.customActions,
    this.customFooter,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final screenH = MediaQuery.of(context).size.height;
    final screenW = MediaQuery.of(context).size.width;

    final effectiveMaxH = maxHeight ?? (screenH * 0.88);
    final effectiveMaxW = maxWidth ?? (screenW * 0.96).clamp(320.0, 700.0);

    return Dialog(
      insetPadding: insetPadding ?? const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(
          maxHeight: effectiveMaxH,
          maxWidth: effectiveMaxW,
        ),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Header Bar ───────────────────────────────────────────
            _buildHeader(context, theme, scheme),

            // ── Top Fixed Content (e.g. Banners) ─────────────────────
            ?topContent,

            // ── Main Body Content ────────────────────────────────────
            Flexible(
              child: _buildBody(context),
            ),

            // ── Bottom Fixed Content ─────────────────────────────────
            ?bottomContent,

            // ── Footer Bar ───────────────────────────────────────────
            if (showFooter) _buildFooter(context, theme, scheme),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ThemeData theme, ColorScheme scheme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: headerColor ?? scheme.primary,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (badgeWidget != null) ...[
                  const SizedBox(width: 8),
                  badgeWidget!,
                ] else if (badgeText != null && badgeText!.trim().isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      badgeText!,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          ?headerTrailing,
          if (showCloseIcon) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () {
                if (onClose != null) {
                  onClose!();
                } else {
                  Navigator.of(context).pop();
                }
              },
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final effectivePadding = contentPadding ?? const EdgeInsets.all(16);

    Widget bodyWidget;
    if (content != null) {
      bodyWidget = content!;
    } else if (children != null) {
      bodyWidget = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: children!,
      );
    } else {
      bodyWidget = const SizedBox.shrink();
    }

    Widget contentWidget;
    if (scrollable) {
      contentWidget = SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: effectivePadding,
        physics: const ClampingScrollPhysics(),
        child: bodyWidget,
      );
    } else {
      contentWidget = Padding(
        padding: effectivePadding,
        child: bodyWidget,
      );
    }

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      behavior: HitTestBehavior.translucent,
      child: contentWidget,
    );
  }

  Widget _buildFooter(
      BuildContext context, ThemeData theme, ColorScheme scheme) {
    if (customFooter != null) return customFooter!;

    final handleClose = onCloseButton ?? onClose ?? () => Navigator.of(context).pop();

    return Container(
      padding: footerPadding ??
          const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: footerColor ?? Colors.grey.shade50,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // ── Left Side: Close / Cancel Button ──
          if (showCloseButton)
            OutlinedButton(
              onPressed: handleClose,
              style: closeButtonStyle ??
                  OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.grey.shade300),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(17),
                    ),
                    foregroundColor: Colors.grey.shade700,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 0,
                    ),
                  ),
              child: Text(
                closeButtonText,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          else
            const SizedBox.shrink(),

          // ── Right Side: Action Buttons ──
          if (customActions != null && customActions!.isNotEmpty)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: customActions!,
            )
          else
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Secondary Save Button
                if (showSaveButton) ...[
                  ElevatedButton(
                    onPressed: isSaving ? null : onSave,
                    style: saveButtonStyle ??
                        ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: scheme.primary,
                          elevation: 0,
                          side: BorderSide(
                            color: scheme.primary,
                            width: 1.0,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(17),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 0,
                          ),
                        ),
                    child: isSaving
                        ? SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: scheme.primary,
                            ),
                          )
                        : Text(
                            saveButtonText,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                  ),
                  if (showSaveAndCloseButton) const SizedBox(width: 8),
                ],

                // Primary Save & Close / Submit Button
                if (showSaveAndCloseButton)
                  ElevatedButton(
                    onPressed: isSavingAndClosing ? null : onSaveAndClose,
                    style: saveAndCloseButtonStyle ??
                        ElevatedButton.styleFrom(
                          backgroundColor: scheme.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(17),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 0,
                          ),
                        ),
                    child: isSavingAndClosing
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            saveAndCloseButtonText,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Helper function to display [CommonFormDialog] easily anywhere in the app.
Future<T?> showCommonFormDialog<T>({
  required BuildContext context,
  required String title,
  String? badgeText,
  Widget? badgeWidget,
  bool showCloseIcon = true,
  VoidCallback? onClose,
  Widget? headerTrailing,
  Color? headerColor,
  Widget? content,
  List<Widget>? children,
  Widget? topContent,
  Widget? bottomContent,
  bool scrollable = true,
  EdgeInsetsGeometry? contentPadding,
  double? maxHeight,
  double? maxWidth,
  bool barrierDismissible = false,
  bool showFooter = true,
  EdgeInsetsGeometry? footerPadding,
  Color? footerColor,
  bool showCloseButton = true,
  String closeButtonText = 'Close',
  VoidCallback? onCloseButton,
  ButtonStyle? closeButtonStyle,
  bool showSaveButton = false,
  String saveButtonText = 'Save',
  VoidCallback? onSave,
  bool isSaving = false,
  ButtonStyle? saveButtonStyle,
  bool showSaveAndCloseButton = false,
  String saveAndCloseButtonText = 'Save & Close',
  VoidCallback? onSaveAndClose,
  bool isSavingAndClosing = false,
  ButtonStyle? saveAndCloseButtonStyle,
  List<Widget>? customActions,
  Widget? customFooter,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (context) {
      return CommonFormDialog(
        title: title,
        badgeText: badgeText,
        badgeWidget: badgeWidget,
        showCloseIcon: showCloseIcon,
        onClose: onClose,
        headerTrailing: headerTrailing,
        headerColor: headerColor,
        content: content,
        topContent: topContent,
        bottomContent: bottomContent,
        scrollable: scrollable,
        contentPadding: contentPadding,
        maxHeight: maxHeight,
        maxWidth: maxWidth,
        showFooter: showFooter,
        footerPadding: footerPadding,
        footerColor: footerColor,
        showCloseButton: showCloseButton,
        closeButtonText: closeButtonText,
        onCloseButton: onCloseButton,
        closeButtonStyle: closeButtonStyle,
        showSaveButton: showSaveButton,
        saveButtonText: saveButtonText,
        onSave: onSave,
        isSaving: isSaving,
        saveButtonStyle: saveButtonStyle,
        showSaveAndCloseButton: showSaveAndCloseButton,
        saveAndCloseButtonText: saveAndCloseButtonText,
        onSaveAndClose: onSaveAndClose,
        isSavingAndClosing: isSavingAndClosing,
        saveAndCloseButtonStyle: saveAndCloseButtonStyle,
        customActions: customActions,
        customFooter: customFooter,
        children: children,
      );
    },
  );
}
