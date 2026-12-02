import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../cards/common_card.dart';
import '../sheets/common_details_sheet.dart';

/// Pure, reusable Details Page shell for modules across the application.
/// Provides a consistent AppBar, scrollable body container, and sticky bottom action bar.
///
/// This shell does NOT enforce ANY specific content design. Modules inject their
/// own custom widgets into [children] or [body].
class CommonCustomDetailsPage extends StatelessWidget {
  /// App bar title. Defaults to 'Details'.
  final String appBarTitle;

  /// Optional widget override for AppBar title.
  final Widget? appBarTitleWidget;

  /// Whether to show the back button. Defaults to true.
  final bool showBackButton;

  /// Callback when back button is pressed. Defaults to `Get.back()`.
  final VoidCallback? onBackPressed;

  /// Whether to show default action icons (search & menu) in the AppBar. Defaults to false.
  final bool showDefaultActions;

  /// Custom actions for the AppBar. Defaults to null (no actions).
  final List<Widget>? appBarActions;

  /// Callback when the default search button is tapped.
  final VoidCallback? onSearchTap;

  /// Callback when the default menu (more_vert) button is tapped.
  final VoidCallback? onMenuTap;

  /// Optional custom background color for the AppBar. Defaults to null (uses blue gradient).
  final Color? appBarBackgroundColor;

  /// Optional custom gradient for the AppBar.
  final Gradient? appBarGradient;

  /// Optional text/icon color for the AppBar. Defaults to Colors.white.
  final Color appBarForegroundColor;

  /// Optional custom toolbar height for the AppBar.
  final double? toolbarHeight;

  /// Center the title in the AppBar. Defaults to null (system/theme default).
  final bool? centerTitle;

  /// List of dynamic child widgets for the body.
  final List<Widget>? children;

  /// Optional single body widget instead of [children].
  final Widget? body;

  /// Optional sticky bottom action bar (e.g. submit, assign, or action buttons).
  final Widget? bottomAction;

  /// Optional floating action button.
  final Widget? floatingActionButton;

  /// Background color of the page. Defaults to `Color(0xFFFAFAFA)`.
  final Color backgroundColor;

  /// Content padding. Defaults to `EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0)`.
  final EdgeInsetsGeometry padding;

  /// Whether the body should be scrollable. Defaults to true.
  final bool scrollable;

  /// Scroll physics for the body.
  final ScrollPhysics? scrollPhysics;

  const CommonCustomDetailsPage({
    super.key,
    this.appBarTitle = 'Details',
    this.appBarTitleWidget,
    this.showBackButton = true,
    this.onBackPressed,
    this.showDefaultActions = false,
    this.appBarActions,
    this.onSearchTap,
    this.onMenuTap,
    this.appBarBackgroundColor,
    this.appBarGradient,
    this.appBarForegroundColor = Colors.white,
    this.toolbarHeight,
    this.centerTitle,
    this.children,
    this.body,
    this.bottomAction,
    this.floatingActionButton,
    this.backgroundColor = const Color(0xFFFAFAFA),
    this.padding = const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
    this.scrollable = true,
    this.scrollPhysics,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.primaryColor;

    final effectiveGradient = appBarGradient ??
        (appBarBackgroundColor == null
            ? LinearGradient(
                colors: [
                  Color.alphaBlend(Colors.white.withValues(alpha: 0.35), primary),
                  Color.alphaBlend(Colors.white.withValues(alpha: 0.10), primary),
                  Color.alphaBlend(Colors.black.withValues(alpha: 0.18), primary),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        toolbarHeight: toolbarHeight,
        backgroundColor: effectiveGradient != null ? Colors.transparent : (appBarBackgroundColor ?? primary),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: centerTitle,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        iconTheme: IconThemeData(color: appBarForegroundColor),
        flexibleSpace: effectiveGradient != null
            ? Container(
                decoration: BoxDecoration(
                  gradient: effectiveGradient,
                ),
              )
            : null,
        leading: showBackButton
            ? IconButton(
                icon: Icon(Icons.arrow_back, color: appBarForegroundColor),
                onPressed: onBackPressed ?? () => Get.back(),
              )
            : null,
        title: appBarTitleWidget ??
            Text(
              appBarTitle,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: appBarForegroundColor,
                fontSize: 18,
                letterSpacing: 0.2,
              ),
            ),
        actions: appBarActions ??
            (showDefaultActions || onSearchTap != null || onMenuTap != null
                ? [
                    if (showDefaultActions || onSearchTap != null)
                      IconButton(
                        icon: Icon(Icons.search, color: appBarForegroundColor),
                        onPressed: onSearchTap ?? () {},
                      ),
                    if (showDefaultActions || onMenuTap != null)
                      IconButton(
                        icon: Icon(Icons.more_vert, color: appBarForegroundColor),
                        onPressed: onMenuTap ?? () {},
                      ),
                  ]
                : null),
      ),
      body: SafeArea(
        child: _buildBody(context, theme),
      ),
      bottomNavigationBar: bottomAction != null
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
                border: Border(
                  top: BorderSide(color: Colors.grey.shade200),
                ),
              ),
              child: SafeArea(
                child: bottomAction!,
              ),
            )
          : null,
      floatingActionButton: floatingActionButton,
    );
  }

  Widget _buildBody(BuildContext context, ThemeData theme) {
    if (body != null) {
      return scrollable
          ? SingleChildScrollView(
              padding: padding,
              physics: scrollPhysics,
              child: body!,
            )
          : Padding(
              padding: padding,
              child: body!,
            );
    }

    final items = children ?? const <Widget>[];

    return scrollable
        ? SingleChildScrollView(
            padding: padding,
            physics: scrollPhysics,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: items,
            ),
          )
        : Padding(
            padding: padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: items,
            ),
          );
  }
}


void openCommonDetailsPage({
  required BuildContext context,
  required String title,
  required List<DetailSection> sections,
  String? subtitle,
  String? statusText,
  String appBarTitle = 'Details',
  Widget? bottomAction,
}) {
  Get.to(() => CommonDetailsPage(
        title: title,
        subtitle: subtitle,
        statusText: statusText,
        sections: sections,
        appBarTitle: appBarTitle,
        bottomAction: bottomAction,
      ));
}

class CommonDetailsPage extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? statusText;
  final List<DetailSection> sections;
  final String appBarTitle;
  final Widget? bottomAction;

  const CommonDetailsPage({
    super.key,
    required this.title,
    this.subtitle,
    this.statusText,
    required this.sections,
    this.appBarTitle = 'Details',
    this.bottomAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.primaryColor;

    return CommonCustomDetailsPage(
      appBarTitle: appBarTitle,
      bottomAction: bottomAction,
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        // 1. Header Card (Title, Subtitle, Status)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(99, 99, 99, 0.08),
                offset: Offset(0, 2),
                blurRadius: 6,
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : primaryColor,
                        letterSpacing: 0.2,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (statusText != null && statusText!.isNotEmpty) ...[
                const SizedBox(width: 12),
                CommonCardBadge.status(statusText!),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 2. Section Cards
        ...sections.map((section) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color.fromRGBO(99, 99, 99, 0.08),
                  offset: Offset(0, 2),
                  blurRadius: 6,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  section.title.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: primaryColor,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 14),
                ...section.items.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final item = entry.value;
                  final isLast = idx == section.items.length - 1;

                  return Padding(
                    padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: primaryColor.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(item.icon, size: 16, color: primaryColor),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.label,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.value,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : const Color(0xFF1E293B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          );
        }),
      ],
    );
  }
}
