import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum CustomButtonType { primary, outline, text }

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final CustomButtonType type;
  final bool isLoading;
  final double? width;
  final double height;
  final IconData? icon;
  final String? assetIcon;
  final Color? color;
  final Color? textColor;
  final Gradient? gradient;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.type = CustomButtonType.primary,
    this.isLoading = false,
    this.width,
    this.height = 56,
    this.icon,
    this.assetIcon,
    this.color,
    this.textColor,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: _buildButton(context),
    );
  }

  Widget _buildButton(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textStyle = theme.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w600,
    );

    switch (type) {
      case CustomButtonType.primary:
        final buttonGradient = gradient ?? LinearGradient(
          colors: [
            Color.alphaBlend(
              Colors.white.withValues(alpha: 0.35), // Glowing top-left accent
              color ?? colorScheme.primary,
            ),
            Color.alphaBlend(
              Colors.white.withValues(alpha: 0.10), // Smooth transitional middle
              color ?? colorScheme.primary,
            ),
            Color.alphaBlend(
              Colors.black.withValues(alpha: 0.18), // Rich bottom-right shadow depth
              color ?? colorScheme.primary,
            ),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );

        return Container(
          decoration: BoxDecoration(
            gradient: buttonGradient,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.25), // Thin glowing border highlight
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: (color ?? colorScheme.primary).withValues(alpha: 0.30), // Soft glowing drop shadow
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent, // Reveal the container gradient underneath
              shadowColor: Colors.transparent,     // Remove solid color shadow
              foregroundColor: textColor ?? colorScheme.onPrimary,
              padding: EdgeInsets.zero, // Remove default padding for better centering
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              elevation: 0,
            ),
            child: _buildContent(textColor ?? colorScheme.onPrimary, textStyle),
          ),
        );
      case CustomButtonType.outline:
        return OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: color ?? colorScheme.outline),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          child: _buildContent(textColor ?? colorScheme.onSurface, textStyle),
        );
      case CustomButtonType.text:
        return TextButton(
          onPressed: isLoading ? null : onPressed,
          style: TextButton.styleFrom(
            foregroundColor: color ?? colorScheme.primary,
          ),
          child: _buildContent(textColor ?? colorScheme.primary, textStyle),
        );
    }
  }

  Widget _buildContent(Color contentColor, TextStyle? baseStyle) {
    final style = baseStyle?.copyWith(color: contentColor);

    if (isLoading) {
      return SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          valueColor: AlwaysStoppedAnimation<Color>(contentColor),
        ),
      );
    }

    if (assetIcon != null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildAssetIcon(contentColor),
          const SizedBox(width: 12),
          Text(
            text,
            style: style,
          ),
        ],
      );
    }

    if (icon != null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: contentColor, size: 24),
          const SizedBox(width: 12),
          Text(
            text,
            style: style,
          ),
        ],
      );
    }

    return Center(
      child: Text(
        text,
        style: style,
      ),
    );
  }

  Widget _buildAssetIcon(Color contentColor) {
    if (assetIcon!.toLowerCase().endsWith('.svg')) {
      return SvgPicture.asset(
        assetIcon!,
        width: 24,
        height: 24,
        //colorFilter: ColorFilter.mode(contentColor, BlendMode.srcIn),
      );
    } else {
      return Image.asset(
        assetIcon!,
        width: 24,
        height: 24,
        color: contentColor,
      );
    }
  }
}