import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/widgets/drawer/drawer_main/flutter_zoom_drawer.dart';
import 'package:transportation/features/settings/setting_screen.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/api/dilog/logout_confermation.dart';
import '../controllers/profile_controller.dart';

class ProfileScreen extends GetView<ProfileController> {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      extendBodyBehindAppBar: true,

      body: Container(
        height: double.infinity,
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
              Colors.deepPurple.shade50.withValues(alpha: 0.85), // Rich lavender top
              Colors.deepPurple.shade50.withValues(alpha: 0.45), // Soft lavender bottom
            ],
          ),
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              _buildHeader(context),
              const SizedBox(height: 8),
              _buildProfileContent(context), // Main profile details card
              const SizedBox(height: 16),    // Breathing space
              _buildPreferencesSection(context), // NEW Preferences card
              const SizedBox(height: 24),
              _buildLogoutCard(context),     // The self-contained logout card
              SizedBox(
                height: (ModalRoute.of(context)?.canPop ?? false) ? 40 : 120,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Obx(() {
      bool isLoading = controller.userName.value == 'Loading...';
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 50, 16, 16),
        decoration: null, // Transparent header container background
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Top Navigation App Bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ModalRoute.of(context)?.canPop == true
                    ? IconButton(
                  icon: Icon(Icons.arrow_back, color: context.isDarkMode ? Colors.white : Colors.black87),
                  onPressed: () => Get.back(),
                )
                    : IconButton(
                  icon: Icon(Icons.menu, color: context.isDarkMode ? Colors.white : Colors.black87),
                  onPressed: () => ZoomDrawer.of(context)?.toggle(),
                ),
                Text(
                  'profile'.tr,
                  style: context.textTheme.titleLarge?.copyWith(
                    color: context.isDarkMode ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  tooltip: 'logout'.tr,
                  icon: Icon(
                    Icons.logout_rounded,
                    color: Colors.redAccent.withValues(alpha: 0.9),
                    size: 22,
                  ),
                  onPressed: () => showLogoutConfirmationDialog(context),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 2. Aligned Profile Info Card (Matches your target design image)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: context.isDarkMode ? Colors.white.withOpacity(0.04) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: context.isDarkMode ? Colors.white10 : Colors.black.withOpacity(0.06),
                    width: 0.8,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Avatar stack
                    Stack(
                      children: [
                        GestureDetector(
                          onTap: () => controller.pickImage(context),
                          child: Container(
                            padding: const EdgeInsets.all(2.5),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: context.isDarkMode ? Colors.white24 : Colors.black.withOpacity(0.08),
                                width: 1.0,
                              ),
                            ),
                            child: Obx(
                                  () => CircleAvatar(
                                radius: 32, // Compact size matching target design
                                backgroundColor: Colors.white,
                                backgroundImage: controller.profileImage.value != null
                                    ? FileImage(controller.profileImage.value!)
                                    : null,
                                child: controller.profileImage.value != null
                                    ? null
                                    : (isLoading
                                    ? CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                                )
                                    : Text(
                                  controller.userName.value.isNotEmpty
                                      ? controller.userName.value[0].toUpperCase()
                                      : 'U',
                                  style: context.textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                )),
                              ),
                            ),
                          ),
                        ),
                        // Edit icon overlay
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: () => controller.pickImage(context),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: context.isDarkMode ? Colors.grey[850] : Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.edit,
                                size: 10,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),

                    // Name & Designation
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (isLoading)
                            Container(
                              width: 120,
                              height: 18,
                              decoration: BoxDecoration(
                                color: context.isDarkMode ? Colors.white10 : Colors.black.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(9),
                              ),
                            )
                          else
                            Text(
                              controller.userName.value,
                              style: context.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: context.isDarkMode ? Colors.white : Colors.black87,
                                fontSize: 18,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          const SizedBox(height: 4),
                          Obx(() {
                            // Show the username, falling back to email if empty
                            final subtitleVal = controller.username.value.isNotEmpty && controller.username.value != '...'
                                ? controller.username.value
                                : (controller.userEmail.value.isNotEmpty && controller.userEmail.value != '...' ? controller.userEmail.value : 'User');
                            return Text(
                              subtitleVal,
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: context.isDarkMode ? Colors.white60 : Colors.black45,
                                fontSize: 13,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildProfileContent(BuildContext context) {
    final dividerColor = context.isDarkMode ? Colors.white10 : Colors.black.withOpacity(0.06);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0),
      child: Column(
        children: [
          _buildSectionHeader(context, 'personal_details'.tr),
          const SizedBox(height: 10),
          _buildCard(context, [
            // Row 1: Employee Code (Full width at the top)
            Obx(() => _buildProfileItem(
              context: context,
              icon: Icons.badge_outlined,
              label: 'label.employeeCode'.tr,
              value: controller.employeeCode.value,
              color: Colors.amber,
            )),
            Divider(height: 1, thickness: 0.8, color: dividerColor),

            // Row 2: Mobile & Date of Birth (Same line)
            Row(
              children: [
                Expanded(
                  child: Obx(() => _buildProfileItem(
                    context: context,
                    icon: Icons.phone_outlined,
                    label: 'label.mobile'.tr,
                    value: controller.userMobile.value,
                    color: Colors.green,
                  )),
                ),
                Container(
                  width: 0.8,
                  height: 55, // Column separator height
                  color: dividerColor,
                ),
                Expanded(
                  child: Obx(() => _buildProfileItem(
                    context: context,
                    icon: Icons.cake_outlined,
                    label: 'label.dob'.tr,
                    value: controller.userDob.value,
                    color: Colors.pink,
                  )),
                ),
              ],
            ),
            Divider(height: 1, thickness: 0.8, color: dividerColor),

            // Row 3: Designation (Full width)
            Obx(() => _buildProfileItem(
              context: context,
              icon: Icons.work_outline,
              label: 'label.designation'.tr,
              value: controller.designation.value,
              color: Colors.teal,
            )),
          ]),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
      child: Row(
        children: [
          Container(
            width: 3.5,
            height: 14,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title.toUpperCase(),
            style: context.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: context.isDarkMode
                  ? Colors.white70
                  : AppColors.primary.withOpacity(0.85),
              letterSpacing: 1.2,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // Premium details card widget with borders and soft shadow
  Widget _buildCard(BuildContext context, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0),
      decoration: BoxDecoration(
        color: context.isDarkMode ? Colors.white.withOpacity(0.04) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.isDarkMode ? Colors.white10 : Colors.black.withOpacity(0.06),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  // Profile Item styled as a compact, circular icon layout matching the reference grid
  Widget _buildProfileItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String value,
    VoidCallback? onTap,
    required Color color,
  }) {
    bool isLoading = value == 'Loading...';
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.08),
                  shape: BoxShape.circle, // Circular shape from your target UI design
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: context.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: context.isDarkMode ? Colors.white60 : AppColors.grey500,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 2),
                    if (isLoading)
                      Container(
                        width: 80,
                        height: 14,
                        decoration: BoxDecoration(
                          color: context.isDarkMode ? Colors.white10 : AppColors.grey100,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      )
                    else
                      Text(
                        value,
                        style: context.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: context.isDarkMode ? Colors.white : AppColors.grey900,
                          fontSize: 13,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreferencesSection(BuildContext context) {
    final dividerColor = context.isDarkMode ? Colors.white10 : Colors.black.withOpacity(0.06);
    const settingScreen = SettingScreen();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0),
      child: Column(
        children: [
          _buildSectionHeader(context, 'preferences'.tr),
          const SizedBox(height: 10),
          _buildCard(context, [
            // 1. Financial Year Selection
            Obx(() => _buildPreferenceItem(
              context: context,
              icon: Icons.calendar_today_outlined,
              label: 'financial_year'.tr,
              value: controller.financialYear.value,
              onTap: () => settingScreen.showSelectionBottomSheet(
                context: context,
                title: 'financial_year'.tr,
                options: controller.allFinancialYears
                    .map((e) => e.label ?? '')
                    .toList(),
                currentValue: controller.financialYear.value,
                onSelect: controller.onFinancialYearSelected,
              ),
              color: Colors.orange,
            )),
            Divider(height: 1, thickness: 0.8, color: dividerColor),

            // 2. Company Selection
            Obx(() => _buildPreferenceItem(
              context: context,
              icon: Icons.business_outlined,
              label: 'company'.tr,
              value: controller.company.value,
              onTap: () => settingScreen.showCompanySelectionBottomSheet(context, controller),
              color: Colors.blue,
            )),
            Divider(height: 1, thickness: 0.8, color: dividerColor),

            // 3. Branch Selection
            Obx(() => _buildPreferenceItem(
              context: context,
              icon: Icons.location_on_outlined,
              label: 'branch'.tr,
              value: controller.branch.value,
              onTap: () => settingScreen.showBranchSelectionBottomSheet(context, controller),
              color: Colors.red,
            )),
            Divider(height: 1, thickness: 0.8, color: dividerColor),

            // 4. Select Role Selection
            Obx(() => _buildPreferenceItem(
              context: context,
              icon: Icons.person_outline,
              label: 'select_role'.tr,
              value: controller.role.value,
              onTap: () => settingScreen.showRoleSelectionBottomSheet(context, controller),
              color: Colors.teal,
            )),
          ]),
        ],
      ),
    );
  }

  Widget _buildPreferenceItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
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
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: context.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: context.isDarkMode ? Colors.white70 : Colors.black87,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.45),
                child: Text(
                  value,
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: context.isDarkMode ? Colors.white38 : Colors.black38,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right,
                color: context.isDarkMode ? Colors.white24 : Colors.black26,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0), // Margins matching details card
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: context.isDarkMode
                ? Colors.red.withValues(alpha: 0.1)
                : const Color(0xFFFFEBEE), // Fills a light red/pink background
            foregroundColor: Colors.red, // Sets icon and text to red
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            side: BorderSide(
              color: Colors.red.withValues(alpha: 0.15),
              width: 0.8,
            ),
          ),
          onPressed: () => showLogoutConfirmationDialog(context),
          icon: const Icon(Icons.logout, size: 18),
          label: Text(
            'logout'.tr,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }
}