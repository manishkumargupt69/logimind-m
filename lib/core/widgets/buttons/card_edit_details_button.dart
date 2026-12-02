import 'package:flutter/material.dart';

class CardEditDetailsButton extends StatelessWidget {
  final String leftLabel;
  final IconData leftIcon;
  final VoidCallback? onLeftTap;
  final String rightLabel;
  final IconData rightIcon;
  final VoidCallback? onRightTap;
  final double height;
  final bool showLeftButton;

  const CardEditDetailsButton({
    super.key,
    this.leftLabel = 'Edit',
    this.leftIcon = Icons.edit_outlined,
    this.onLeftTap,
    this.rightLabel = 'Details',
    this.rightIcon = Icons.arrow_forward,
    this.onRightTap,
    this.height = 48,
    this.showLeftButton = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLeftEnabled = onLeftTap != null;
    final isRightEnabled = onRightTap != null;

    // Premium Linear Gradient generated dynamically using the theme's primaryColor
    final gradientColors = [
      Color.alphaBlend(
        Colors.white.withOpacity(0.35),
        theme.primaryColor,
      ),
      Color.alphaBlend(
        Colors.white.withOpacity(0.10),
        theme.primaryColor,
      ),
      Color.alphaBlend(
        Colors.black.withOpacity(0.18),
        theme.primaryColor,
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: theme.dividerColor, width: 1.0),
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            // Left Action (Edit)
            if (showLeftButton) ...[
              Expanded(
                child: InkWell(
                  onTap: onLeftTap,
                  child: Container(
                    height: height,
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          leftIcon,
                          size: 16,
                          color: isLeftEnabled ? theme.primaryColor : theme.disabledColor,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          leftLabel,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isLeftEnabled ? theme.primaryColor : theme.disabledColor,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Vertical Divider
              Container(
                width: 1.0,
                height: height,
                color: theme.dividerColor,
              ),
            ],
            // Right Action (Details with linear gradient)
            Expanded(
              child: InkWell(
                onTap: onRightTap,
                child: Container(
                  height: height,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: isRightEnabled
                        ? LinearGradient(
                      colors: gradientColors,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                        : null,
                    color: isRightEnabled ? null : theme.disabledColor,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        rightLabel,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isRightEnabled ? Colors.white : Colors.white60,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        rightIcon,
                        size: 16,
                        color: isRightEnabled ? Colors.white : Colors.white60,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}