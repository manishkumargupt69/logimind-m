import 'package:flutter/material.dart';

class SlidingModeToggle extends StatelessWidget {
  final bool isRightSelected;
  final String leftLabel;
  final String rightLabel;
  final Function(bool) onToggle;

  const SlidingModeToggle({
    super.key,
    required this.isRightSelected,
    required this.leftLabel,
    required this.rightLabel,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      height: 42,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(Colors.white.withValues(alpha: 0.35), theme.primaryColor),
            Color.alphaBlend(Colors.white.withValues(alpha: 0.10), theme.primaryColor),
            Color.alphaBlend(Colors.black.withValues(alpha: 0.18), theme.primaryColor),
          ],
        ),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Stack(
        children: [
          // The Sliding Pill
          AnimatedAlign(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            alignment: isRightSelected ? Alignment.centerRight : Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              child: Container(
                margin: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Interaction Layer
          Row(
            children: [
              _buildToggleOption(
                label: leftLabel,
                isSelected: !isRightSelected,
                onTap: () => onToggle(false),
                theme: theme,
              ),
              _buildToggleOption(
                label: rightLabel,
                isSelected: isRightSelected,
                onTap: () => onToggle(true),
                theme: theme,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildToggleOption({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required ThemeData theme,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 250),
            style: TextStyle(
              color: isSelected ? const Color(0xFF0D3C75) : Colors.white,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              fontSize: 13,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}
