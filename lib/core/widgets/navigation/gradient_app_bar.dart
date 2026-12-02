import 'package:flutter/material.dart';

class GradientAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Widget? leading;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final bool centerTitle;

  const GradientAppBar({
    super.key,
    required this.title,
    this.leading,
    this.actions,
    this.bottom,
    this.centerTitle = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Automatically fall back to white back arrow button if leading is null and we can pop
    Widget? leadingWidget = leading;
    if (leadingWidget == null && Navigator.of(context).canPop()) {
      leadingWidget = IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      );
    }

    return AppBar(
      backgroundColor: Colors.transparent, // Transparent to show the gradient underneath
      elevation: 0,
      centerTitle: centerTitle,
      leading: leadingWidget,
      actions: actions,
      bottom: bottom,
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color.alphaBlend(
                Colors.white.withValues(alpha: 0.35), // Glowing top-left accent
                theme.primaryColor,
              ),
              Color.alphaBlend(
                Colors.white.withValues(alpha: 0.10), // Smooth transitional middle
                theme.primaryColor,
              ),
              Color.alphaBlend(
                Colors.black.withValues(alpha: 0.18), // Rich bottom-right shadow depth
                theme.primaryColor,
              ),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(
    kToolbarHeight + (bottom?.preferredSize.height ?? 0.0),
  );
}