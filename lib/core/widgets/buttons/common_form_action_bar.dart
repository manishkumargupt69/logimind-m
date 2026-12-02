import 'package:flutter/material.dart';

/// A standardized form button styled after the application design system.
/// Features fixed 42px height, 12px border radius, scale-down text fitting,
/// and integrated loading state.
class CommonFormButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String label;
  final IconData? icon;
  final bool isLoading;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final BorderSide? borderSide;
  final double height;
  final double borderRadius;
  final bool isElevated;

  const CommonFormButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon,
    this.isLoading = false,
    this.backgroundColor,
    this.foregroundColor,
    this.borderSide,
    this.height = 42.0,
    this.borderRadius = 12.0,
    this.isElevated = false,
  });

  /// 1. Standard Cancel button (Outlined grey)
  factory CommonFormButton.cancel({
    Key? key,
    required VoidCallback? onPressed,
    String label = 'Cancel',
    IconData? icon,
    bool isLoading = false,
  }) {
    return CommonFormButton(
      key: key,
      onPressed: onPressed,
      label: label,
      icon: icon,
      isLoading: isLoading,
      isElevated: false,
      foregroundColor: Colors.grey.shade700,
      borderSide: BorderSide(color: Colors.grey.shade300, width: 1.0),
    );
  }

  /// 2. Standard Previous button (Outlined grey with left chevron)
  factory CommonFormButton.prev({
    Key? key,
    required VoidCallback? onPressed,
    String label = 'Prev',
    IconData icon = Icons.chevron_left,
    bool isLoading = false,
  }) {
    return CommonFormButton(
      key: key,
      onPressed: onPressed,
      label: label,
      icon: icon,
      isLoading: isLoading,
      isElevated: false,
      foregroundColor: Colors.grey.shade700,
      borderSide: BorderSide(color: Colors.grey.shade300, width: 1.0),
    );
  }

  /// 3. Standard Save Draft button (Outlined primary or grey with save icon)
  factory CommonFormButton.saveDraft({
    Key? key,
    required VoidCallback? onPressed,
    String label = 'Save',
    IconData icon = Icons.save_outlined,
    bool isLoading = false,
    Color? primaryColor,
    bool useGreyBorder = false,
  }) {
    final fg = useGreyBorder ? Colors.grey.shade700 : (primaryColor ?? const Color(0xFF1E5BB0));
    final border = BorderSide(
      color: useGreyBorder
          ? Colors.grey.shade300
          : ((primaryColor ?? const Color(0xFF1E5BB0)).withValues(alpha: 0.5)),
      width: 1.0,
    );

    return CommonFormButton(
      key: key,
      onPressed: onPressed,
      label: label,
      icon: icon,
      isLoading: isLoading,
      isElevated: false,
      foregroundColor: fg,
      borderSide: border,
    );
  }

  /// 4. Standard Save button (Outlined grey with save icon, as in JobSheet)
  factory CommonFormButton.save({
    Key? key,
    required VoidCallback? onPressed,
    String label = 'Save',
    IconData icon = Icons.save_outlined,
    bool isLoading = false,
    bool useGreyBorder = true,
    Color? primaryColor,
  }) {
    final fg = useGreyBorder ? Colors.grey.shade700 : (primaryColor ?? const Color(0xFF1E5BB0));
    final border = BorderSide(
      color: useGreyBorder
          ? Colors.grey.shade300
          : ((primaryColor ?? const Color(0xFF1E5BB0)).withValues(alpha: 0.5)),
      width: 1.0,
    );

    return CommonFormButton(
      key: key,
      onPressed: onPressed,
      label: label,
      icon: icon,
      isLoading: isLoading,
      isElevated: false,
      foregroundColor: fg,
      borderSide: border,
    );
  }

  /// 5. Standard Submit button (Filled emerald green with checkmark icon)
  factory CommonFormButton.submit({
    Key? key,
    required VoidCallback? onPressed,
    String label = 'Submit',
    IconData icon = Icons.check_circle_outline,
    bool isLoading = false,
    Color backgroundColor = const Color(0xFF16A34A),
  }) {
    return CommonFormButton(
      key: key,
      onPressed: onPressed,
      label: label,
      icon: icon,
      isLoading: isLoading,
      isElevated: true,
      backgroundColor: backgroundColor,
      foregroundColor: Colors.white,
    );
  }

  /// 6. Standard Next button (Filled primary with right chevron)
  factory CommonFormButton.next({
    Key? key,
    required VoidCallback? onPressed,
    String label = 'Next',
    IconData icon = Icons.chevron_right,
    bool isLoading = false,
    Color? primaryColor,
  }) {
    return CommonFormButton(
      key: key,
      onPressed: onPressed,
      label: label,
      icon: icon,
      isLoading: isLoading,
      isElevated: true,
      backgroundColor: primaryColor ?? const Color(0xFF1E5BB0),
      foregroundColor: Colors.white,
    );
  }

  /// 7. Generic Primary button
  factory CommonFormButton.primary({
    Key? key,
    required VoidCallback? onPressed,
    required String label,
    IconData? icon,
    bool isLoading = false,
    Color? backgroundColor,
    Color foregroundColor = Colors.white,
  }) {
    return CommonFormButton(
      key: key,
      onPressed: onPressed,
      label: label,
      icon: icon,
      isLoading: isLoading,
      isElevated: true,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
    );
  }

  /// 8. Generic Outlined button
  factory CommonFormButton.outlined({
    Key? key,
    required VoidCallback? onPressed,
    required String label,
    IconData? icon,
    bool isLoading = false,
    Color? borderColor,
    Color? foregroundColor,
  }) {
    return CommonFormButton(
      key: key,
      onPressed: onPressed,
      label: label,
      icon: icon,
      isLoading: isLoading,
      isElevated: false,
      foregroundColor: foregroundColor ?? Colors.grey.shade700,
      borderSide: BorderSide(
        color: borderColor ?? Colors.grey.shade300,
        width: 1.0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveFg = foregroundColor ?? (isElevated ? Colors.white : theme.primaryColor);
    final effectiveBg = backgroundColor ?? (isElevated ? theme.primaryColor : Colors.transparent);
    final effectiveBorderSide =
        borderSide ?? (isElevated ? BorderSide.none : BorderSide(color: Colors.grey.shade300));

    final borderRadiusObj = BorderRadius.circular(borderRadius);

    final content = FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isLoading)
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: isElevated ? Colors.white : effectiveFg,
              ),
            )
          else ...[
            if (icon != null) ...[
              Icon(icon, size: 16, color: effectiveFg),
              const SizedBox(width: 3),
            ],
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: effectiveFg,
              ),
            ),
          ],
        ],
      ),
    );

    return SizedBox(
      height: height,
      child: isElevated
          ? ElevatedButton(
              onPressed: isLoading ? null : onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: effectiveBg,
                foregroundColor: effectiveFg,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: borderRadiusObj),
                padding: EdgeInsets.zero,
              ),
              child: content,
            )
          : OutlinedButton(
              onPressed: isLoading ? null : onPressed,
              style: OutlinedButton.styleFrom(
                side: effectiveBorderSide,
                shape: RoundedRectangleBorder(borderRadius: borderRadiusObj),
                foregroundColor: effectiveFg,
                padding: EdgeInsets.zero,
              ),
              child: content,
            ),
    );
  }
}

/// A reusable, sticky bottom action bar for forms across the application.
/// Provides standard padding, subtle top elevation shadow, safe area protection,
/// and responsive button layout matching JobSheet specifications.
class CommonFormActionBar extends StatelessWidget {
  /// Custom list of button widgets. When specified, overrides the default convenience buttons.
  /// Each button is automatically expanded to fill available width equally.
  final List<Widget>? actions;

  // ─── Declarative Convenience Buttons ──────────────────────────────
  final VoidCallback? onCancel;
  final String cancelLabel;
  final IconData? cancelIcon;
  final bool? showCancel;

  final VoidCallback? onPrev;
  final String prevLabel;
  final IconData prevIcon;
  final bool? showPrev;

  final VoidCallback? onSaveDraft;
  final String saveDraftLabel;
  final IconData saveDraftIcon;
  final bool isSavingDraft;
  final bool? showSaveDraft;
  final bool saveDraftUsePrimaryColor;

  final VoidCallback? onSave;
  final String saveLabel;
  final IconData saveIcon;
  final bool isSaving;
  final bool? showSave;

  final VoidCallback? onSubmit;
  final String submitLabel;
  final IconData submitIcon;
  final bool isSubmitting;
  final bool? showSubmit;
  final Color submitColor;

  final VoidCallback? onNext;
  final String nextLabel;
  final IconData nextIcon;
  final bool isNextLoading;
  final bool? showNext;

  // ─── Bar Appearance ───────────────────────────────────────────────
  final Color? backgroundColor;
  final EdgeInsetsGeometry padding;
  final double spacing;
  final List<BoxShadow>? boxShadow;

  const CommonFormActionBar({
    super.key,
    this.actions,
    this.onCancel,
    this.cancelLabel = 'Cancel',
    this.cancelIcon,
    this.showCancel,
    this.onPrev,
    this.prevLabel = 'Prev',
    this.prevIcon = Icons.chevron_left,
    this.showPrev,
    this.onSaveDraft,
    this.saveDraftLabel = 'Save',
    this.saveDraftIcon = Icons.save_outlined,
    this.isSavingDraft = false,
    this.showSaveDraft,
    this.saveDraftUsePrimaryColor = true,
    this.onSave,
    this.saveLabel = 'Save',
    this.saveIcon = Icons.save_outlined,
    this.isSaving = false,
    this.showSave,
    this.onSubmit,
    this.submitLabel = 'Submit',
    this.submitIcon = Icons.check_circle_outline,
    this.isSubmitting = false,
    this.showSubmit,
    this.submitColor = const Color(0xFF16A34A),
    this.onNext,
    this.nextLabel = 'Next',
    this.nextIcon = Icons.chevron_right,
    this.isNextLoading = false,
    this.showNext,
    this.backgroundColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    this.spacing = 6.0,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;

    final List<Widget> buttonWidgets = [];

    if (actions != null && actions!.isNotEmpty) {
      // Use custom actions provided by caller
      for (final action in actions!) {
        buttonWidgets.add(Expanded(child: action));
      }
    } else {
      // Build buttons from declarative parameters

      // 1. Cancel button
      final shouldShowCancel = showCancel ?? (onCancel != null);
      if (shouldShowCancel) {
        buttonWidgets.add(
          Expanded(
            child: CommonFormButton.cancel(
              onPressed: onCancel,
              label: cancelLabel,
              icon: cancelIcon,
            ),
          ),
        );
      }

      // 2. Prev button
      final shouldShowPrev = showPrev ?? (onPrev != null);
      if (shouldShowPrev) {
        buttonWidgets.add(
          Expanded(
            child: CommonFormButton.prev(
              onPressed: onPrev,
              label: prevLabel,
              icon: prevIcon,
            ),
          ),
        );
      }

      // 3. Save Draft button
      final shouldShowSaveDraft = showSaveDraft ?? (onSaveDraft != null);
      if (shouldShowSaveDraft) {
        buttonWidgets.add(
          Expanded(
            child: CommonFormButton.saveDraft(
              onPressed: onSaveDraft,
              label: saveDraftLabel,
              icon: saveDraftIcon,
              isLoading: isSavingDraft,
              primaryColor: primaryColor,
              useGreyBorder: !saveDraftUsePrimaryColor,
            ),
          ),
        );
      }

      // 4. Save button
      final shouldShowSave = showSave ?? (onSave != null);
      if (shouldShowSave) {
        buttonWidgets.add(
          Expanded(
            child: CommonFormButton.save(
              onPressed: onSave,
              label: saveLabel,
              icon: saveIcon,
              isLoading: isSaving,
            ),
          ),
        );
      }

      // 5. Submit button
      final shouldShowSubmit = showSubmit ?? (onSubmit != null);
      if (shouldShowSubmit) {
        buttonWidgets.add(
          Expanded(
            child: CommonFormButton.submit(
              onPressed: onSubmit,
              label: submitLabel,
              icon: submitIcon,
              isLoading: isSubmitting,
              backgroundColor: submitColor,
            ),
          ),
        );
      }

      // 6. Next button
      final shouldShowNext = showNext ?? (onNext != null);
      if (shouldShowNext) {
        buttonWidgets.add(
          Expanded(
            child: CommonFormButton.next(
              onPressed: onNext,
              label: nextLabel,
              icon: nextIcon,
              isLoading: isNextLoading,
              primaryColor: primaryColor,
            ),
          ),
        );
      }
    }

    if (buttonWidgets.isEmpty) {
      return const SizedBox.shrink();
    }

    // Insert spacing between items
    final List<Widget> childrenWithSpacing = [];
    for (int i = 0; i < buttonWidgets.length; i++) {
      childrenWithSpacing.add(buttonWidgets[i]);
      if (i < buttonWidgets.length - 1) {
        childrenWithSpacing.add(SizedBox(width: spacing));
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? theme.cardColor,
        boxShadow: boxShadow ??
            const [
              BoxShadow(
                color: Color(0x0F000000),
                offset: Offset(0, -2),
                blurRadius: 8,
              ),
            ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: padding,
          child: Row(
            children: childrenWithSpacing,
          ),
        ),
      ),
    );
  }
}
