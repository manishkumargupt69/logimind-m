import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/localization/app_translations.dart';
import '../../../core/widgets/buttons/custom_button.dart';
import '../controllers/language_theme_controller.dart';

class LanguageThemeScreen extends GetView<LanguageThemeController> {
  const LanguageThemeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: DefaultTabController(
          length: 2,
          child: Builder(builder: (context) {
            final tab = DefaultTabController.of(context);
            return Column(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          children: [
                            Center(
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: colorScheme.primary.withValues(alpha: 0.3),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.settings_suggest_outlined,
                                  size: 48,
                                  color: colorScheme.primary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Center(
                              child: Text(
                                'welcome'.tr,
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Center(
                              child: Text(
                                'select_language_theme'.tr,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                      TabBar(
                        tabs: [
                          Tab(text: 'appearance'.tr),
                          Tab(text: 'language'.tr),
                        ],
                        labelColor: colorScheme.primary,
                        unselectedLabelColor: colorScheme.onSurfaceVariant,
                        indicatorColor: colorScheme.primary,
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            Obx(
                              () {
                                final selectedMode =
                                    controller.selectedThemeMode.value;
                                return ListView.separated(
                                  padding: const EdgeInsets.all(24),
                                  itemCount: controller.themes.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (context, index) {
                                    final item = controller.themes[index];
                                    final mode = item['mode'] as ThemeMode;
                                    final isSelected = selectedMode == mode;
                                    return _buildOptionCard(
                                      context,
                                      title: (item['key'] as String).tr,
                                      icon: item['icon'] as IconData,
                                      isSelected: isSelected,
                                      onTap: () => controller.setThemeMode(mode),
                                    );
                                  },
                                );
                              },
                            ),
                            Obx(
                              () {
                                final selectedLang =
                                    controller.selectedLanguage.value;
                                return ListView.separated(
                                  padding: const EdgeInsets.all(24),
                                  itemCount: controller.languages.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (context, index) {
                                    final lang = controller.languages[index];
                                    final isSelected = AppTranslations.normalizeCode(selectedLang) == AppTranslations.normalizeCode(lang.code);
                                    return _buildOptionCard(
                                      context,
                                      title: lang.name ?? '',
                                      icon: Icons.translate,
                                      isSelected: isSelected,
                                      onTap: () =>
                                          controller.setLanguage(lang.code!),
                                    );
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: AnimatedBuilder(
                    animation: tab.animation!,
                    builder: (context, _) {
                      final isLanguageTab = tab.index == 1;
                      return CustomButton(
                        text: isLanguageTab ? 'continue'.tr : 'next'.tr,
                        onPressed: isLanguageTab ? controller.onContinue : () => tab.animateTo(1),
                      );
                    },
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildOptionCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    bool isVertical = false,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final primaryForeground =
        ThemeData.estimateBrightnessForColor(colorScheme.primary) ==
                Brightness.dark
            ? Colors.white
            : Colors.black;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? colorScheme.primaryContainer : colorScheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? colorScheme.primary : colorScheme.outlineVariant,
              width: 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: colorScheme.shadow.withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: isVertical
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? colorScheme.primary
                            : colorScheme.surfaceContainerHighest,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        size: 22,
                        color: isSelected ? primaryForeground : colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                        color: isSelected
                            ? colorScheme.onPrimaryContainer
                            : colorScheme.onSurface,
                      ),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? colorScheme.primary
                            : colorScheme.surfaceContainerHighest,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        size: 24,
                        color: isSelected
                            ? primaryForeground
                            : colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                          color: isSelected
                              ? colorScheme.onPrimaryContainer
                              : colorScheme.onSurface,
                        ),
                      ),
                    ),
                    if (isSelected)
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check,
                          color: primaryForeground,
                          size: 14,
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
