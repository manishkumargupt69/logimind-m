import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:transportation/core/widgets/drawer/drawer_main/flutter_zoom_drawer.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_translations.dart';
import 'setting_controller.dart';
import '../language_theme/controllers/language_theme_controller.dart';
import '../profile/controllers/profile_controller.dart';
import 'package:transportation/core/services/uom/uom_service.dart';
import 'package:transportation/features/settings/uom/default_uom_screen.dart';

class SettingScreen extends GetView<SettingController> {
  final ScrollController? scrollController;
  const SettingScreen({super.key, this.scrollController});

  @override
  Widget build(BuildContext context) {
    final languageController = Get.find<LanguageThemeController>();
    final profileController = Get.find<ProfileController>();

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'setting'.tr,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: context.theme.appBarTheme.backgroundColor,
        elevation: 0,
        centerTitle: false,
        leading: ModalRoute.of(context)?.canPop == true
            ? IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        )
            : IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () => ZoomDrawer.of(context)?.toggle(),
        ),
      ),
      // 1. BACKDROP GRADIENT FOR THE FROSTED GLASS EFFECT
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: context.isDarkMode
                ? [
              context.theme.scaffoldBackgroundColor,
              Colors.black87,
            ]
                : [
              Colors.deepPurple.shade50.withValues(alpha: 0.3),
              Colors.white,
            ],
          ),
        ),
        child: ListView(
          controller: scrollController,
          padding: EdgeInsets.zero, // 2. NO HORIZONTAL PADDING (FULL-WIDTH)
          children: [
            _buildCard(context, [
              // 1. Permissions Card
              _buildCategoryItem(
                context: context,
                icon: Icons.security_outlined,
                title: 'permissions'.tr,
                subtitle: 'permissions_subtitle'.tr,
                onTap: () => Get.to(() => _PermissionsSubScreen(
                  controller: controller,
                  settingScreen: this,
                )),
                color: Colors.deepPurple,
              ),
              _buildDivider(context),

              // 2. Security Card
              _buildCategoryItem(
                context: context,
                icon: Icons.lock_outline,
                title: 'security'.tr,
                subtitle: 'security_subtitle'.tr,
                onTap: () => Get.to(() => _SecuritySubScreen(
                  profileController: profileController,
                  settingScreen: this,
                )),
                color: Colors.red,
              ),
              _buildDivider(context),

              // 3. Appearance Card
              _buildCategoryItem(
                context: context,
                icon: Icons.palette_outlined,
                title: 'appearance'.tr,
                subtitle: 'appearance_subtitle'.tr,
                onTap: () => Get.to(() => _AppearanceSubScreen(
                  controller: controller,
                  languageController: languageController,
                  settingScreen: this,
                )),
                color: Colors.blue,
              ),
              _buildDivider(context),

              // 4. Preferences Card
              _buildCategoryItem(
                context: context,
                icon: Icons.tune_outlined,
                title: 'preferences'.tr,
                subtitle: 'preferences_subtitle'.tr,
                onTap: () => Get.to(() => _PreferencesSubScreen(
                  profileController: profileController,
                  settingScreen: this,
                )),
                color: Colors.teal,
              ),
              _buildDivider(context),

              // 5. Support Card
              _buildCategoryItem(
                context: context,
                icon: Icons.help_outline,
                title: 'support'.tr,
                subtitle: 'support_subtitle'.tr,
                onTap: () => Get.to(() => _SupportSubScreen(
                  settingScreen: this,
                )),
                color: Colors.indigo,
              ),
            ]),
          ],
        ),
      ),
    );
  }

  // ==================== WIDGET BUILDERS ====================

  Widget _buildCategoryItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required Color color,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: context.isDarkMode ? Colors.white : AppColors.grey900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.isDarkMode ? Colors.white38 : AppColors.grey500,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 20,
                color: context.isDarkMode ? Colors.white30 : AppColors.grey400,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 1. FULL-WIDTH GLASS CARD STYLING
  Widget _buildCard(BuildContext context, List<Widget> children) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        // Frosted glass background depending on Light/Dark theme
        color: context.isDarkMode
            ? Colors.black.withValues(alpha: 0.25)
            : Colors.white.withValues(alpha: 0.60),
        border: Border(
          top: BorderSide(
            color: context.isDarkMode ? Colors.white10 : Colors.black.withValues(alpha: 0.05),
            width: 1,
          ),
          bottom: BorderSide(
            color: context.isDarkMode ? Colors.white10 : Colors.black.withValues(alpha: 0.05),
            width: 1,
          ),
        ),
      ),
      child: Column(children: children),
    );
  }

  // 2. EDGE-TO-EDGE SEPARATOR (NO INDENT)
  Widget _buildDivider(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 0.8,
      color: context.isDarkMode ? Colors.white10 : Colors.black.withValues(alpha: 0.06),
      indent: 0, // Removed standard indent to stretch full-width
      endIndent: 0,
    );
  }

  Widget _buildSettingItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    String? value,
    VoidCallback? onTap,
    Widget? trailing,
    required Color color,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 3,
                child: Text(
                  label,
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: context.isDarkMode ? Colors.white : AppColors.grey900,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (value != null)
                Expanded(
                  flex: 4,
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: context.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: context.isDarkMode ? Colors.white38 : AppColors.grey500,
                    ),
                  ),
                ),
              if (trailing != null)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: trailing,
                )
              else if (onTap != null)
                Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: context.isDarkMode ? Colors.white30 : AppColors.grey400,
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== DIALOG BUILDERS ====================

  void _showFontSizeDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: Text('font_size'.tr),
        content: Obx(
              () => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Text('A', style: TextStyle(fontSize: 14)),
                  Expanded(
                    child: Slider(
                      value: controller.fontSizeMultiplier.value,
                      min: 0.8,
                      max: 1.1,
                      divisions: 6,
                      label: '${(controller.fontSizeMultiplier.value * 100).round()}%',
                      onChanged: (value) => controller.updateFontSize(value),
                    ),
                  ),
                  const Text('A', style: TextStyle(fontSize: 24)),
                ],
              ),
              Text(
                '${(controller.fontSizeMultiplier.value * 100).round()}%',
                style: context.textTheme.titleMedium,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('ok'.tr)),
        ],
      ),
    );
  }

  void _showThemeDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
          decoration: BoxDecoration(
            color: context.theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'appearance'.tr,
                style: context.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: context.isDarkMode ? Colors.white : AppColors.grey900,
                ),
              ),
              const SizedBox(height: 20),
              Obx(
                    () => Column(
                  children: [
                    _buildThemeOption(
                      context: context,
                      icon: Icons.brightness_auto_outlined,
                      label: 'system_default'.tr,
                      value: 'system',
                    ),
                    _buildThemeOption(
                      context: context,
                      icon: Icons.light_mode_outlined,
                      label: 'light'.tr,
                      value: 'light',
                    ),
                    _buildThemeOption(
                      context: context,
                      icon: Icons.dark_mode_outlined,
                      label: 'dark'.tr,
                      value: 'dark',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Widget _buildThemeOption({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String value,
  }) {
    final isSelected = controller.themeMode.value == value;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.1)
              : (context.isDarkMode ? Colors.white10 : AppColors.grey100),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: isSelected
              ? AppColors.primary
              : (context.isDarkMode ? Colors.white70 : AppColors.grey600),
          size: 20,
        ),
      ),
      title: Text(
        label,
        style: context.textTheme.bodyLarge?.copyWith(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          color: isSelected
              ? AppColors.primary
              : (context.isDarkMode ? Colors.white : AppColors.grey900),
        ),
      ),
      trailing: isSelected
          ? Icon(Icons.check_circle, color: AppColors.primary)
          : null,
      onTap: () {
        controller.updateTheme(value);
        Navigator.pop(context);
      },
    );
  }

  Future<void> _showColorPickerDialog(BuildContext context) async {
    Color tempColor = AppColors.primary;
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('pick_a_color'.tr),
          content: SingleChildScrollView(
            child: ColorPicker(
              color: tempColor,
              onColorChanged: (Color color) => tempColor = color,
              width: 44,
              height: 44,
              borderRadius: 22,
              heading: Text(
                'select_color'.tr,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              subheading: Text(
                'select_color_shade'.tr,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('cancel'.tr),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text('ok'.tr),
              onPressed: () {
                controller.updatePrimaryColor(tempColor);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  String _getLanguageName(String code) {
    final languageController = Get.find<LanguageThemeController>();
    final normalized = AppTranslations.normalizeCode(code);
    final language = languageController.languages.firstWhereOrNull(
      (l) => AppTranslations.normalizeCode(l.code) == normalized,
    );
    return language?.name ?? code;
  }

  void _showLanguageDialog(BuildContext context, LanguageThemeController languageController) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
        decoration: BoxDecoration(
          color: context.theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'language'.tr,
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: context.isDarkMode ? Colors.white : AppColors.grey900,
              ),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: Obx(
                    () => ListView.builder(
                  shrinkWrap: true,
                  itemCount: languageController.languages.length,
                  itemBuilder: (context, index) {
                    final language = languageController.languages[index];
                    final selected = AppTranslations.normalizeCode(languageController.selectedLanguage.value) == AppTranslations.normalizeCode(language.code);
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(language.name ?? ''),
                      subtitle: Text(language.nativeName ?? ''),
                      trailing: selected
                          ? Icon(Icons.check_circle, color: AppColors.primary)
                          : null,
                      onTap: () {
                        languageController.setLanguage(language.code!);
                        Navigator.of(ctx).pop();
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Same bottom drawers from Company/Branch/Role selections ...
  void _showLanguageDialogFromProfile(BuildContext context, ProfileController profileController) {
    final hasLanguages = profileController.availableLanguages.isNotEmpty;
    final options = hasLanguages
        ? profileController.availableLanguages.map((l) => l.name ?? '').toList()
        : const ['English', 'हिंदी'];

    showSelectionBottomSheet(
      context: context,
      title: 'language'.tr,
      options: options,
      currentValue: profileController.language.value,
      onSelect: (val) {
        if (hasLanguages) {
          final lang = profileController.availableLanguages.firstWhereOrNull((l) => l.name == val);
          if (lang != null && lang.code != null) {
            profileController.changeLanguage(lang.code!);
          }
        } else {
          profileController.changeLanguage(val == 'हिंदी' ? 'hi' : 'en');
        }
      },
    );
  }

  void showSelectionBottomSheet({
    required BuildContext context,
    required String title,
    required List<String> options,
    required String currentValue,
    required Function(String) onSelect,
    bool showSearch = false,
  }) {
    String searchQuery = '';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredOptions = options
                .where((opt) => opt.toLowerCase().contains(searchQuery.toLowerCase()))
                .toList();

            return Container(
              height: MediaQuery.of(context).size.height * (showSearch ? 0.7 : 0.5),
              decoration: BoxDecoration(
                color: context.theme.scaffoldBackgroundColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(
                      color: context.isDarkMode ? Colors.white12 : Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          title,
                          style: context.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: context.isDarkMode ? Colors.white : AppColors.grey900,
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, color: context.isDarkMode ? Colors.white70 : AppColors.grey600),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  if (showSearch || options.length > 6)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Search...',
                          prefixIcon: const Icon(Icons.search, size: 20),
                          filled: true,
                          fillColor: context.isDarkMode ? Colors.white.withValues(alpha: 0.05) : AppColors.grey100,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          contentPadding: const EdgeInsets.symmetric(vertical: 0),
                        ),
                        onChanged: (val) {
                          setModalState(() {
                            searchQuery = val;
                          });
                        },
                      ),
                    ),
                  Expanded(
                    child: filteredOptions.isEmpty
                        ? const Center(child: Text('No options found'))
                        : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      itemCount: filteredOptions.length,
                      separatorBuilder: (context, index) => Divider(height: 1, color: context.isDarkMode ? Colors.white10 : Colors.grey[200]),
                      itemBuilder: (context, index) {
                        final option = filteredOptions[index];
                        final isSelected = option == currentValue;
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(vertical: 4),
                          title: Text(
                            option,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: isSelected ? AppColors.primary : (context.isDarkMode ? Colors.white70 : AppColors.grey800),
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                          trailing: isSelected
                              ? Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                            child: const Icon(Icons.check, color: Colors.white, size: 14),
                          )
                              : null,
                          onTap: () {
                            onSelect(option);
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void showCompanySelectionBottomSheet(BuildContext context, ProfileController profileController) {
    String searchQuery = '';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Obx(() {
              final filteredCompanies = profileController.allCompanies.where((comp) {
                final name = comp.company?.name ?? '';
                return name.toLowerCase().contains(searchQuery.toLowerCase());
              }).toList();

              return Container(
                height: MediaQuery.of(context).size.height * 0.7,
                decoration: BoxDecoration(
                  color: context.theme.scaffoldBackgroundColor,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 12),
                    Container(
                      width: 40, height: 4,
                      decoration: BoxDecoration(
                        color: context.isDarkMode ? Colors.white12 : Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 5),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'company'.tr,
                            style: context.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: context.isDarkMode ? Colors.white : AppColors.grey900,
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.close, color: context.isDarkMode ? Colors.white70 : AppColors.grey600),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      child: SizedBox(
                        height: 40,
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: 'Search...',
                            prefixIcon: const Icon(Icons.search, size: 20),
                            filled: true,
                            fillColor: context.isDarkMode ? Colors.white.withValues(alpha: 0.05) : AppColors.grey100,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            contentPadding: const EdgeInsets.symmetric(vertical: 0),
                          ),
                          onChanged: (val) {
                            setModalState(() {
                              searchQuery = val;
                            });
                          },
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                      child: Row(
                        children: [
                          const Spacer(),
                          SizedBox(
                            width: 60,
                            child: Center(
                              child: Text('Selected', style: context.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold, color: context.isDarkMode ? Colors.white60 : AppColors.grey500)),
                            ),
                          ),
                          const SizedBox(width: 16),
                          SizedBox(
                            width: 60,
                            child: Center(
                              child: Text('Default', style: context.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold, color: context.isDarkMode ? Colors.white60 : AppColors.grey500)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: filteredCompanies.isEmpty
                          ? const Center(child: Text('No options found'))
                          : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                        itemCount: filteredCompanies.length,
                        separatorBuilder: (context, index) => Divider(height: 1, color: context.isDarkMode ? Colors.white10 : Colors.grey[200]),
                        itemBuilder: (context, index) {
                          final company = filteredCompanies[index];
                          final companyName = company.company?.name ?? '';
                          final isCurrentActive = companyName == profileController.company.value;

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    onTap: () {
                                      profileController.onCompanySelected(companyName);
                                      Navigator.pop(context);
                                    },
                                    child: Text(
                                      companyName,
                                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                        color: isCurrentActive ? AppColors.primary : (context.isDarkMode ? Colors.white70 : AppColors.grey800),
                                        fontWeight: isCurrentActive ? FontWeight.bold : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                SizedBox(
                                  width: 60,
                                  child: Center(
                                    child: isCurrentActive
                                        ? Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                                      child: const Icon(Icons.check, color: Colors.white, size: 10),
                                    )
                                        : const SizedBox.shrink(),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                SizedBox(
                                  width: 60,
                                  child: Center(
                                    child: InkWell(
                                      onTap: () => profileController.setDefaultCompany(company),
                                      borderRadius: BorderRadius.circular(100),
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Obx(() {
                                          final isDefault = company.companyId == profileController.defaultCompanyId.value;
                                          return isDefault
                                              ? Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
                                            child: const Icon(Icons.check, color: Colors.white, size: 10),
                                          )
                                              : Container(
                                            width: 18, height: 18,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(color: context.isDarkMode ? Colors.white30 : AppColors.grey400, width: 2),
                                            ),
                                          );
                                        }),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            });
          },
        );
      },
    );
  }

  void showBranchSelectionBottomSheet(BuildContext context, ProfileController profileController) {
    String searchQuery = '';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Obx(() {
              final filteredBranches = profileController.availableBranches.where((branch) {
                final name = branch.branch?.branchName ?? '';
                return name.toLowerCase().contains(searchQuery.toLowerCase());
              }).toList();

              return Container(
                height: MediaQuery.of(context).size.height * 0.7,
                decoration: BoxDecoration(
                  color: context.theme.scaffoldBackgroundColor,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 12),
                    Container(
                      width: 40, height: 4,
                      decoration: BoxDecoration(
                        color: context.isDarkMode ? Colors.white12 : Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 5),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'branch'.tr,
                            style: context.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: context.isDarkMode ? Colors.white : AppColors.grey900,
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.close, color: context.isDarkMode ? Colors.white70 : AppColors.grey600),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                      child: SizedBox(
                        height: 40,
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: 'Search...',
                            prefixIcon: const Icon(Icons.search, size: 20),
                            filled: true,
                            fillColor: context.isDarkMode ? Colors.white.withValues(alpha: 0.05) : AppColors.grey100,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            contentPadding: const EdgeInsets.symmetric(vertical: 0),
                          ),
                          onChanged: (val) {
                            setModalState(() {
                              searchQuery = val;
                            });
                          },
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                      child: Row(
                        children: [
                          const Spacer(),
                          SizedBox(
                            width: 60,
                            child: Center(
                              child: Text('Selected', style: context.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold, color: context.isDarkMode ? Colors.white60 : AppColors.grey500)),
                            ),
                          ),
                          const SizedBox(width: 16),
                          SizedBox(
                            width: 60,
                            child: Center(
                              child: Text('Default', style: context.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold, color: context.isDarkMode ? Colors.white60 : AppColors.grey500)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: filteredBranches.isEmpty
                          ? const Center(child: Text('No options found'))
                          : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                        itemCount: filteredBranches.length,
                        separatorBuilder: (context, index) => Divider(height: 1, color: context.isDarkMode ? Colors.white10 : Colors.grey[200]),
                        itemBuilder: (context, index) {
                          final branch = filteredBranches[index];
                          final branchName = branch.branch?.branchName ?? '';
                          final isCurrentActive = branchName == profileController.branch.value;

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    onTap: () {
                                      profileController.onBranchSelected(branchName);
                                      Navigator.pop(context);
                                    },
                                    child: Text(
                                      branchName,
                                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                        color: isCurrentActive ? AppColors.primary : (context.isDarkMode ? Colors.white70 : AppColors.grey800),
                                        fontWeight: isCurrentActive ? FontWeight.bold : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                SizedBox(
                                  width: 60,
                                  child: Center(
                                    child: isCurrentActive
                                        ? Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                                      child: const Icon(Icons.check, color: Colors.white, size: 10),
                                    )
                                        : const SizedBox.shrink(),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                SizedBox(
                                  width: 60,
                                  child: Center(
                                    child: InkWell(
                                      onTap: () => profileController.setDefaultBranch(branch),
                                      borderRadius: BorderRadius.circular(100),
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Obx(() {
                                          final isDefault = branch.branchId == profileController.defaultBranchId.value;
                                          return isDefault
                                              ? Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
                                            child: const Icon(Icons.check, color: Colors.white, size: 10),
                                          )
                                              : Container(
                                            width: 18, height: 18,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(color: context.isDarkMode ? Colors.white30 : AppColors.grey400, width: 2),
                                            ),
                                          );
                                        }),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            });
          },
        );
      },
    );
  }

  void showRoleSelectionBottomSheet(BuildContext context, ProfileController profileController) {
    String searchQuery = '';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Obx(() {
              final filteredRoles = profileController.availableRoles.where((role) {
                final name = role.role?.roleName ?? '';
                return name.toLowerCase().contains(searchQuery.toLowerCase());
              }).toList();

              return Container(
                height: MediaQuery.of(context).size.height * 0.7,
                decoration: BoxDecoration(
                  color: context.theme.scaffoldBackgroundColor,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 12),
                    Container(
                      width: 40, height: 4,
                      decoration: BoxDecoration(
                        color: context.isDarkMode ? Colors.white12 : Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 5),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'select_role'.tr,
                            style: context.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: context.isDarkMode ? Colors.white : AppColors.grey900,
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.close, color: context.isDarkMode ? Colors.white70 : AppColors.grey600),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                      child: SizedBox(
                        height: 40,
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: 'Search...',
                            prefixIcon: const Icon(Icons.search, size: 20),
                            filled: true,
                            fillColor: context.isDarkMode ? Colors.white.withValues(alpha: 0.05) : AppColors.grey100,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            contentPadding: const EdgeInsets.symmetric(vertical: 0),
                          ),
                          onChanged: (val) {
                            setModalState(() {
                              searchQuery = val;
                            });
                          },
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                      child: Row(
                        children: [
                          const Spacer(),
                          SizedBox(
                            width: 60,
                            child: Center(
                              child: Text('Selected', style: context.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold, color: context.isDarkMode ? Colors.white60 : AppColors.grey500)),
                            ),
                          ),
                          const SizedBox(width: 16),
                          SizedBox(
                            width: 60,
                            child: Center(
                              child: Text('Default', style: context.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold, color: context.isDarkMode ? Colors.white60 : AppColors.grey500)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: filteredRoles.isEmpty
                          ? const Center(child: Text('No options found'))
                          : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                        itemCount: filteredRoles.length,
                        separatorBuilder: (context, index) => Divider(height: 1, color: context.isDarkMode ? Colors.white10 : Colors.grey[200]),
                        itemBuilder: (context, index) {
                          final role = filteredRoles[index];
                          final roleName = role.role?.roleName ?? '';
                          final isCurrentActive = roleName == profileController.role.value;

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    onTap: () {
                                      profileController.onRoleSelected(roleName);
                                      Navigator.pop(context);
                                    },
                                    child: Text(
                                      roleName,
                                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                        color: isCurrentActive ? AppColors.primary : (context.isDarkMode ? Colors.white70 : AppColors.grey800),
                                        fontWeight: isCurrentActive ? FontWeight.bold : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                SizedBox(
                                  width: 60,
                                  child: Center(
                                    child: isCurrentActive
                                        ? Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                                      child: const Icon(Icons.check, color: Colors.white, size: 10),
                                    )
                                        : const SizedBox.shrink(),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                SizedBox(
                                  width: 60,
                                  child: Center(
                                    child: InkWell(
                                      onTap: () => profileController.setDefaultRole(role),
                                      borderRadius: BorderRadius.circular(100),
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Obx(() {
                                          final isDefault = role.roleId == profileController.defaultRoleId.value;
                                          return isDefault
                                              ? Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
                                            child: const Icon(Icons.check, color: Colors.white, size: 10),
                                          )
                                              : Container(
                                            width: 18, height: 18,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(color: context.isDarkMode ? Colors.white30 : AppColors.grey400, width: 2),
                                            ),
                                          );
                                        }),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            });
          },
        );
      },
    );
  }
}

class _PermissionsSubScreen extends StatelessWidget {
  final SettingController controller;
  final SettingScreen settingScreen;
  const _PermissionsSubScreen({required this.controller, required this.settingScreen});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('permissions'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: context.theme.appBarTheme.backgroundColor,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: context.isDarkMode
                ? [
              context.theme.scaffoldBackgroundColor,
              Colors.black87,
            ]
                : [
              Colors.deepPurple.shade50.withValues(alpha: 0.3),
              Colors.white,
            ],
          ),
        ),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            settingScreen._buildCard(context, [
              Obx(
                    () => settingScreen._buildSettingItem(
                  context: context,
                  icon: Icons.fingerprint,
                  label: 'biometric_lock'.tr,
                  trailing: Switch(
                    value: controller.biometricEnabled.value,
                    onChanged: (value) async {
                      final ok = await controller.setBiometricEnabled(value);
                      if (!ok && value) {
                        Get.snackbar(
                          'biometric'.tr,
                          'biometric_unavailable_or_failed'.tr,
                          colorText: Colors.white,
                          backgroundColor: Colors.red,
                        );
                      }
                    },
                    activeColor: AppColors.primary,
                  ),
                  color: Colors.deepPurple,
                ),
              ),
              settingScreen._buildDivider(context),
              Obx(
                    () => settingScreen._buildSettingItem(
                  context: context,
                  icon: Icons.notifications_outlined,
                  label: 'push_notifications'.tr,
                  trailing: Switch(
                    value: controller.notificationsEnabled.value,
                    onChanged: controller.toggleNotifications,
                    activeColor: AppColors.primary,
                  ),
                  color: Colors.orange,
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

class _AppearanceSubScreen extends StatelessWidget {
  final SettingController controller;
  final LanguageThemeController languageController;
  final SettingScreen settingScreen;
  const _AppearanceSubScreen({
    required this.controller,
    required this.languageController,
    required this.settingScreen,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('appearance'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: context.theme.appBarTheme.backgroundColor,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: context.isDarkMode
                ? [
              context.theme.scaffoldBackgroundColor,
              Colors.black87,
            ]
                : [
              Colors.deepPurple.shade50.withValues(alpha: 0.3),
              Colors.white,
            ],
          ),
        ),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            settingScreen._buildCard(context, [
              Obx(
                    () => settingScreen._buildSettingItem(
                  context: context,
                  icon: Icons.palette_outlined,
                  label: 'appearance'.tr,
                  value: controller.themeMode.value.tr,
                  onTap: () => settingScreen._showThemeDialog(context),
                  color: Colors.blue,
                ),
              ),
              settingScreen._buildDivider(context),
              Obx(
                    () => settingScreen._buildSettingItem(
                  context: context,
                  icon: Icons.text_fields,
                  label: 'font_size'.tr,
                  value: '${(controller.fontSizeMultiplier.value * 100).round()}%',
                  onTap: () => settingScreen._showFontSizeDialog(context),
                  color: Colors.green,
                ),
              ),
              settingScreen._buildDivider(context),
              settingScreen._buildSettingItem(
                context: context,
                icon: Icons.color_lens_outlined,
                label: 'theme_color'.tr,
                value: 'change'.tr,
                onTap: () => settingScreen._showColorPickerDialog(context),
                color: Colors.deepPurple,
              ),
              settingScreen._buildDivider(context),
              Obx(
                    () => settingScreen._buildSettingItem(
                  context: context,
                  icon: Icons.language,
                  label: 'language'.tr,
                  value: settingScreen._getLanguageName(languageController.selectedLanguage.value),
                  onTap: () => settingScreen._showLanguageDialog(context, languageController),
                  color: Colors.pink,
                ),
              ),
              settingScreen._buildDivider(context),
              Obx(() {
                final uom = UomService.maybeTo;
                final weightUnit = uom?.selectedWeightUnit.value.symbol ?? 'TON';
                final volumeUnit = uom?.selectedVolumeUnit.value.symbol ?? 'CFT';
                return settingScreen._buildSettingItem(
                  context: context,
                  icon: Icons.straighten_outlined,
                  label: 'default_uom'.tr,
                  value: '$weightUnit | $volumeUnit',
                  onTap: () => Get.to(() => const DefaultUomScreen()),
                  color: Colors.amber.shade700,
                );
              }),
            ]),
          ],
        ),
      ),
    );
  }
}

class _PreferencesSubScreen extends StatelessWidget {
  final ProfileController profileController;
  final SettingScreen settingScreen;
  const _PreferencesSubScreen({required this.profileController, required this.settingScreen});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('preferences'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: context.theme.appBarTheme.backgroundColor,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: context.isDarkMode
                ? [
              context.theme.scaffoldBackgroundColor,
              Colors.black87,
            ]
                : [
              Colors.deepPurple.shade50.withValues(alpha: 0.3),
              Colors.white,
            ],
          ),
        ),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            settingScreen._buildCard(context, [
              Obx(
                    () => settingScreen._buildSettingItem(
                  context: context,
                  icon: Icons.calendar_today,
                  label: 'financial_year'.tr,
                  value: profileController.financialYear.value,
                      onTap: () => settingScreen.showSelectionBottomSheet(
                    context: context,
                    title: 'financial_year'.tr,
                    options: profileController.allFinancialYears
                        .map((e) => e.label ?? '')
                        .toList(),
                    currentValue: profileController.financialYear.value,
                    onSelect: profileController.onFinancialYearSelected,
                  ),
                  color: Colors.orange,
                ),
              ),
              settingScreen._buildDivider(context),
              Obx(
                    () => settingScreen._buildSettingItem(
                  context: context,
                  icon: Icons.business,
                  label: 'company'.tr,
                  value: profileController.company.value,
                  onTap: () => settingScreen.showCompanySelectionBottomSheet(context, profileController),
                  color: Colors.blue,
                ),
              ),
              settingScreen._buildDivider(context),
              Obx(
                    () => settingScreen._buildSettingItem(
                  context: context,
                  icon: Icons.location_on,
                  label: 'branch'.tr,
                  value: profileController.branch.value,
                      onTap: () => settingScreen.showBranchSelectionBottomSheet(context, profileController),
                  color: Colors.red,
                ),
              ),
              settingScreen._buildDivider(context),
              Obx(
                    () => settingScreen._buildSettingItem(
                  context: context,
                  icon: Icons.person_outline,
                  label: 'select_role'.tr,
                  value: profileController.role.value,
                      onTap: () => settingScreen.showRoleSelectionBottomSheet(context, profileController),
                  color: Colors.teal,
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

class _SupportSubScreen extends StatelessWidget {
  final SettingScreen settingScreen;
  const _SupportSubScreen({required this.settingScreen});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('support'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: context.theme.appBarTheme.backgroundColor,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: context.isDarkMode
                ? [
              context.theme.scaffoldBackgroundColor,
              Colors.black87,
            ]
                : [
              Colors.deepPurple.shade50.withValues(alpha: 0.3),
              Colors.white,
            ],
          ),
        ),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            settingScreen._buildCard(context, [
              settingScreen._buildSettingItem(
                context: context,
                icon: Icons.help_outline,
                label: 'help_center'.tr,
                onTap: () {},
                color: Colors.teal,
              ),
              settingScreen._buildDivider(context),
              settingScreen._buildSettingItem(
                context: context,
                icon: Icons.privacy_tip_outlined,
                label: 'privacy_policy'.tr,
                onTap: () {},
                color: Colors.indigo,
              ),
              settingScreen._buildDivider(context),
              settingScreen._buildSettingItem(
                context: context,
                icon: Icons.description_outlined,
                label: 'terms_service'.tr,
                onTap: () {},
                color: Colors.purple,
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

// ==================== SECURITY SUBSCREEN ====================
class _SecuritySubScreen extends StatelessWidget {
  final ProfileController profileController;
  final SettingScreen settingScreen;
  const _SecuritySubScreen({required this.profileController, required this.settingScreen});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('security'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: context.theme.appBarTheme.backgroundColor,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: context.isDarkMode
                ? [
              context.theme.scaffoldBackgroundColor,
              Colors.black87,
            ]
                : [
              Colors.deepPurple.shade50.withValues(alpha: 0.3),
              Colors.white,
            ],
          ),
        ),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            settingScreen._buildCard(context, [
              settingScreen._buildSettingItem(
                context: context,
                icon: Icons.vpn_key,
                label: 'reset_password'.tr,
                onTap: () => _showChangePasswordDialog(context),
                color: context.theme.colorScheme.primary,
              ),
              settingScreen._buildDivider(context),
              settingScreen._buildSettingItem(
                context: context,
                icon: Icons.lock_reset,
                label: 'change_mpin'.tr,
                onTap: () => _showChangeMpinDialog(context),
                color: context.theme.colorScheme.primary,
              ),
              settingScreen._buildDivider(context),
              settingScreen._buildSettingItem(
                context: context,
                icon: Icons.manage_accounts_outlined,
                label: 'saved_logins'.tr,
                onTap: () => _showClearSavedLoginsDialog(context),
                color: Colors.red,
              ),
            ]),
          ],
        ),
      ),
    );
  }

  // 1. Reset Password Dialog Flow
  void _showChangePasswordDialog(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final obscureOld = true.obs;
    final obscureNew = true.obs;
    final obscureConfirm = true.obs;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: cs.onSurface.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: context.theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.vpn_key, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Text('change_password'.tr,
                      style: context.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: cs.onSurface,
                      )),
                  const Spacer(),
                  IconButton(
                    icon: Icon(Icons.close, color: cs.onSurfaceVariant),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text('update_account_password'.tr,
                  style: context.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
              const SizedBox(height: 24),
              Obx(() => _buildPasswordField(
                context: context,
                controller: oldCtrl,
                label: 'current_password'.tr,
                obscure: obscureOld.value,
                onToggle: () => obscureOld.value = !obscureOld.value,
              )),
              const SizedBox(height: 16),
              Obx(() => _buildPasswordField(
                context: context,
                controller: newCtrl,
                label: 'new_password'.tr,
                obscure: obscureNew.value,
                onToggle: () => obscureNew.value = !obscureNew.value,
              )),
              const SizedBox(height: 16),
              Obx(() => _buildPasswordField(
                context: context,
                controller: confirmCtrl,
                label: 'confirm_new_password'.tr,
                obscure: obscureConfirm.value,
                onToggle: () => obscureConfirm.value = !obscureConfirm.value,
              )),
              const SizedBox(height: 28),
              Obx(() => SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: profileController.isChangingPassword.value
                      ? null
                      : () {
                    if (oldCtrl.text.isEmpty || newCtrl.text.isEmpty || confirmCtrl.text.isEmpty) {
                      Get.snackbar('label.error'.tr, 'all_fields_required'.tr,
                          backgroundColor: cs.error, colorText: cs.onError);
                      return;
                    }
                    if (newCtrl.text != confirmCtrl.text) {
                      Get.snackbar('label.error'.tr, 'new_passwords_do_not_match'.tr,
                          backgroundColor: cs.error, colorText: cs.onError);
                      return;
                    }
                    profileController.changePassword(
                      oldPassword: oldCtrl.text,
                      newPassword: newCtrl.text,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cs.primary,
                    foregroundColor: cs.onPrimary,
                    disabledBackgroundColor: cs.primary.withValues(alpha: 0.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: profileController.isChangingPassword.value
                      ? SizedBox(width: 22, height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2, color: cs.onPrimary))
                      : Text('update_password'.tr,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required BuildContext context,
    required TextEditingController controller,
    required String label,
    required bool obscure,
    required VoidCallback onToggle,
  }) {
    final cs = Theme.of(context).colorScheme;
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: context.textTheme.bodyLarge?.copyWith(color: cs.onSurface),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: cs.onSurfaceVariant),
        filled: true,
        fillColor: cs.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: cs.outlineVariant, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: cs.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        suffixIcon: IconButton(
          icon: Icon(obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              color: cs.onSurfaceVariant, size: 20),
          onPressed: onToggle,
        ),
      ),
    );
  }

  // 2. Change MPIN Dialog Flow
  void _showChangeMpinDialog(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: cs.onSurface.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: context.theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.lock_reset, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Text('change_mpin'.tr,
                      style: context.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: cs.onSurface,
                      )),
                  const Spacer(),
                  IconButton(
                    icon: Icon(Icons.close, color: cs.onSurfaceVariant),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text('enter_4_digit_mpin'.tr,
                  style: context.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
              const SizedBox(height: 24),
              _buildMpinField(context: context, controller: oldCtrl, label: 'current_mpin'.tr),
              const SizedBox(height: 16),
              _buildMpinField(context: context, controller: newCtrl, label: 'new_mpin'.tr),
              const SizedBox(height: 16),
              _buildMpinField(context: context, controller: confirmCtrl, label: 'confirm_new_mpin'.tr),
              const SizedBox(height: 28),
              Obx(() => SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: profileController.isChangingMpin.value
                      ? null
                      : () {
                    if (oldCtrl.text.isEmpty || newCtrl.text.isEmpty || confirmCtrl.text.isEmpty) {
                      Get.snackbar('label.error'.tr, 'all_fields_required'.tr,
                          backgroundColor: cs.error, colorText: cs.onError);
                      return;
                    }
                    if (newCtrl.text != confirmCtrl.text) {
                      Get.snackbar('label.error'.tr, 'new_mpins_do_not_match'.tr,
                          backgroundColor: cs.error, colorText: cs.onError);
                      return;
                    }
                    if (newCtrl.text.length != 4) {
                      Get.snackbar('label.error'.tr, 'mpin_must_be_4_digits'.tr,
                          backgroundColor: cs.error, colorText: cs.onError);
                      return;
                    }
                    profileController.changeMpin(
                      oldMpin: oldCtrl.text,
                      newMpin: newCtrl.text,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cs.primary,
                    foregroundColor: cs.onPrimary,
                    disabledBackgroundColor: cs.primary.withValues(alpha: 0.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: profileController.isChangingMpin.value
                      ? SizedBox(width: 22, height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2, color: cs.onPrimary))
                      : Text('update_mpin'.tr,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMpinField({
    required BuildContext context,
    required TextEditingController controller,
    required String label,
  }) {
    final cs = Theme.of(context).colorScheme;
    return TextField(
      controller: controller,
      obscureText: true,
      keyboardType: TextInputType.number,
      maxLength: 4,
      textAlign: TextAlign.center,
      style: context.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
        letterSpacing: 12,
        color: cs.onSurface,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: cs.onSurfaceVariant),
        counterText: '',
        filled: true,
        fillColor: cs.surfaceContainerHighest,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: cs.outlineVariant, width: 1)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: cs.primary, width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }

  // 3. Clear Saved Logins Flow
  void _showClearSavedLoginsDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: Text('clear_saved_logins'.tr),
        content: Text(
          'clear_saved_logins_desc'.tr,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('cancel'.tr),
          ),
          FilledButton(
            onPressed: () async {
              Get.back();
              await Get.find<SettingController>().clearSavedLogins();
              Get.snackbar(
                'saved_logins'.tr,
                'cleared_successfully'.tr,
                colorText: Colors.white,
                backgroundColor: Colors.green,
              );
            },
            child: Text('clear'.tr),
          ),
        ],
      ),
    );
  }
}
// ============================================================