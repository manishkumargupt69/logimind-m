import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:io';
import '../../../core/models/user_data.dart';
import '../../../core/models/financial_year.dart';
import '../../../core/utils/local_storage/storage_helper.dart';
import '../../../core/utils/camera/camera_service.dart';
import '../../../core/widgets/media/custom_gallery.dart';
import '../../../core/utils/permissions/permission_handler.dart';
import '../../../core/utils/language_refresh_actions.dart';
import '../../../features/auth/data/models/login_response.dart';
import '../../../features/auth/data/repositories/auth_repository.dart';
import '../../../core/widgets/dialogs/common_dialog.dart';

import '../../menu/controllers/menu_controller.dart' as app_menu;

class ProfileController extends GetxController {
  final AuthRepository _authRepository = Get.find<AuthRepository>();

  final RxBool isChangingPassword = false.obs;
  final RxBool isChangingMpin = false.obs;

  final RxString language = 'English'.obs;
  final RxString financialYear = '...'.obs;
  final RxString company = '...'.obs;
  final RxString branch = 'N/A'.obs;
  final RxString role = '...'.obs;
  final RxString userName = '...'.obs;
  final RxString userEmail = '...'.obs;
  final Rx<File?> profileImage = Rx<File?>(null);
  final RxString defaultCompanyId = ''.obs;
  final RxBool isUpdatingDefaultCompany = false.obs;
  final RxString defaultBranchId = ''.obs;
  final RxString defaultRoleId = ''.obs;
  final RxBool isUpdatingDefaultBranch = false.obs;
  final RxBool isUpdatingDefaultRole = false.obs;
  final RxString userMobile = '...'.obs;
  final RxString userDob = '...'.obs;
  final RxString employeeCode = '...'.obs;
  final RxString designation = '...'.obs;
  final RxString username = '...'.obs;

  final RxList<FinancialYear> allFinancialYears = <FinancialYear>[].obs;
  final RxList<UserCompany> allCompanies = <UserCompany>[].obs;
  final RxList<UserBranch> availableBranches = <UserBranch>[].obs;
  final RxList<UserRole> availableRoles = <UserRole>[].obs;
  final RxList<LanguageData> availableLanguages = <LanguageData>[].obs;


  @override
  void onInit() {
    super.onInit();
    loadUserData();
  }

  Future<void> loadUserData() async {
    final langCode = await StorageHelper.getLanguage();
    final UserData? userData = await StorageHelper.getUserData();
    final selectedFY = await StorageHelper.getSelectedFinancialYear();
    final selectedCompany = await StorageHelper.getSelectedCompany();
    final selectedBranch = await StorageHelper.getSelectedBranch();
    final selectedRole = await StorageHelper.getSelectedRole();
    final profileImagePath = await StorageHelper.getProfileImage();


    // Load profile image
    if (profileImagePath != null) {
      final file = File(profileImagePath);
      if (await file.exists()) {
        profileImage.value = file;
      }
    }

    // Load all available options from userData
    allFinancialYears.value = await StorageHelper.getFinancialYears();
    availableLanguages.value = await StorageHelper.getLanguages();

    if (userData != null && userData.userCompany != null) {
      allCompanies.value = userData.userCompany!;

      // Find current selected company's branches and roles
      if (selectedCompany != null) {
        final currentCompany = allCompanies.firstWhereOrNull(
              (c) => c.company?.name == selectedCompany,
        );
        if (currentCompany != null) {
          availableBranches.value = currentCompany.userBranch ?? [];
          availableRoles.value = currentCompany.userRole ?? [];
        }
      }
    }

    if (availableLanguages.isNotEmpty) {
      final selectedLang = availableLanguages.firstWhereOrNull((l) =>
      l.code == langCode || l.code?.split('_')[0] == langCode);
      language.value = selectedLang?.name ?? langCode ?? 'English';
    } else {
      switch (langCode) {
        case 'hi': language.value = 'Hindi'; break;
        case 'gu': language.value = 'Gujarati'; break;
        case 'ta': language.value = 'Tamil'; break;
        case 'te': language.value = 'Telugu'; break;
        case 'ml': language.value = 'Malayalam'; break;
        case 'mr': language.value = 'Marathi'; break;
        case 'fr': language.value = 'French'; break;
        case 'de': language.value = 'German'; break;
        case 'tl': language.value = 'Tagalog'; break;
        case 'ms': language.value = 'Malay'; break;
        case 'id': language.value = 'Indonesian'; break;
        case 'ar': language.value = 'Arabic'; break;
        default: language.value = 'English';
      }
    }

    if (userData != null) {
      userName.value = userData.name ?? 'User';
      userEmail.value = userData.email ?? '';
      userMobile.value = userData.mobile ?? 'N/A';
      userDob.value = userData.dob ?? 'N/A';
      employeeCode.value = userData.employee?.employeeCode ?? 'N/A';
      designation.value = userData.employee?.designation?.codeValue ?? 'N/A';
      username.value = userData.userId ?? 'N/A';
    }
    company.value = selectedCompany ?? 'N/A';
    branch.value = selectedBranch ?? 'N/A';
    role.value = selectedRole ?? 'N/A';
    financialYear.value = selectedFY?.label ?? 'N/A';
    defaultCompanyId.value = userData?.defaultCompanyId ?? '';
    defaultBranchId.value = userData?.defaultBranchId ?? '';
    defaultRoleId.value = userData?.defaultRoleId ?? '';
  }

  Future<void> onFinancialYearSelected(String value) async {
    final selected = allFinancialYears.firstWhereOrNull(
          (e) => e.label == value,
    );
    if (selected != null) {
      await StorageHelper.saveSelectedFinancialYear(selected);
      await loadUserData();

      // Refresh menu with new financial year
      final currentRoleId = await StorageHelper.getSelectedRoleId();
      if (currentRoleId != null && Get.isRegistered<app_menu.MenuController>()) {
        Get.find<app_menu.MenuController>().switchRole(currentRoleId);
      }
    }
  }

  Future<void> onCompanySelected(String value) async {
    final selected = allCompanies.firstWhereOrNull(
          (e) => e.company?.name == value,
    );
    if (selected != null) {
      await StorageHelper.saveSelectedCompany(value);
      // When company changes, we should also update available branches and roles
      if (selected.userBranch != null && selected.userBranch!.isNotEmpty) {
        final defaultBranchId = selected.defaultBranchId;
        final selectedBranchObj = selected.userBranch!.firstWhereOrNull(
              (b) => b.branchId == defaultBranchId,
        ) ?? selected.userBranch!.first;
        await StorageHelper.saveSelectedBranch(
          selectedBranchObj.branch?.branchName ?? 'N/A',
        );
        await StorageHelper.saveSelectedBranchId(
          selectedBranchObj.branchId ?? '',
        );
      }

      String? newRoleId;
      if (selected.userRole != null && selected.userRole!.isNotEmpty) {
        final defaultRoleId = selected.defaultRoleId;


        final selectedRoleObj = selected.userRole!.firstWhereOrNull(
              (r) => r.roleId == defaultRoleId,
        ) ?? selected.userRole!.first;
        await StorageHelper.saveSelectedRole(
          selectedRoleObj.role?.roleName ?? 'N/A',
        );
        if (selectedRoleObj.roleId != null) {
          newRoleId = selectedRoleObj.roleId;
          await StorageHelper.saveSelectedRoleId(newRoleId!);
        }
      }

      await loadUserData();

      // Refresh menu with new company/role context
      if (newRoleId != null && Get.isRegistered<app_menu.MenuController>()) {
        Get.find<app_menu.MenuController>().switchRole(newRoleId);
      }
    }
  }

  Future<void> onBranchSelected(String value) async {
    final selectedBranchObj = availableBranches.firstWhereOrNull(
          (b) => b.branch?.branchName == value,
    );
    if (selectedBranchObj != null) {
      await StorageHelper.saveSelectedBranch(value);
      await StorageHelper.saveSelectedBranchId(selectedBranchObj.branchId ?? '');
    } else {
      await StorageHelper.saveSelectedBranch(value);
    }
    await loadUserData();

    // Refresh menu with new branch context
    final currentRoleId = await StorageHelper.getSelectedRoleId();
    if (currentRoleId != null && Get.isRegistered<app_menu.MenuController>()) {
      Get.find<app_menu.MenuController>().switchRole(currentRoleId);
    }
  }

  Future<void> onRoleSelected(String value) async {
    final selectedRole = availableRoles.firstWhereOrNull(
          (r) => r.role?.roleName == value,
    );

    if (selectedRole != null) {
      await StorageHelper.saveSelectedRole(value);
      if (selectedRole.roleId != null) {
        await StorageHelper.saveSelectedRoleId(selectedRole.roleId!);
      }
      await loadUserData();

      // Trigger menu refresh
      if (selectedRole.roleId != null && Get.isRegistered<app_menu.MenuController>()) {
        Get.find<app_menu.MenuController>().switchRole(selectedRole.roleId!);
      }
    }
  }

  Future<void> setDefaultCompany(UserCompany selectedCompany) async {
    try {
      final UserData? userData = await StorageHelper.getUserData();
      if (userData == null || userData.id == null) {
        showCommonDialog(
          title: 'Error',
          message: 'User session not found. Please log in again.',
          isError: true,
        );
        return;
      }

      isUpdatingDefaultCompany.value = true;

      final response = await _authRepository.updateUserDefaultSettings(
        userId: userData.id!,
        defaultCompanyId: selectedCompany.companyId ?? '',
        defaultCompanyName: selectedCompany.company?.name ?? '',
        defaultRoleId: selectedCompany.defaultRoleId,
        defaultRoleName: selectedCompany.defaultRoleName,
        defaultBranchId: selectedCompany.defaultBranchId,
        defaultBranchName: selectedCompany.defaultBranchName,
      );
      if (response['status'] == 'success') {
        // 1. Update state dynamically in UI
        defaultCompanyId.value = selectedCompany.companyId ?? '';

        // 2. Persist updated values in local storage cache
        final updatedUserData = userData.copyWith(
          defaultCompanyId: selectedCompany.companyId,
          defaultCompanyName: selectedCompany.company?.name,
          defaultRoleId: selectedCompany.defaultRoleId,
          defaultRoleName: selectedCompany.defaultRoleName,
          defaultBranchId: selectedCompany.defaultBranchId,
          defaultBranchName: selectedCompany.defaultBranchName,
        );
        await StorageHelper.saveUserData(updatedUserData);

        Get.snackbar(
          'Success',
          'Default company updated successfully',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        showCommonDialog(
          title: 'Error',
          message: response['message'] ?? 'Failed to update default company',
          isError: true,
        );
      }
    } catch (e) {
      showCommonDialog(
        title: 'Error',
        message: e.toString().replaceAll('Exception:', '').trim(),
        isError: true,
      );
    } finally {
      isUpdatingDefaultCompany.value = false;
    }
  }

  Future<void> setDefaultBranch(UserBranch selectedBranch) async {
    try {
      final UserData? userData = await StorageHelper.getUserData();
      if (userData == null || userData.id == null) {
        showCommonDialog(
          title: 'Error',
          message: 'User session not found. Please log in again.',
          isError: true,
        );
        return;
      }

      isUpdatingDefaultBranch.value = true;

      // Debug log before the API call
      debugPrint('==================================================');
      debugPrint('setDefaultBranch: Initiating default branch change...');
      debugPrint('User ID: ${userData.id}');
      debugPrint('New Default Branch Name: ${selectedBranch.branch?.branchName}');
      debugPrint('New Default Branch ID: ${selectedBranch.branchId}');
      debugPrint('==================================================');

      // Only pass defaultBranchId and defaultBranchName (omit company and role)
      final response = await _authRepository.updateUserDefaultSettings(
        userId: userData.id!,
        defaultBranchId: selectedBranch.branchId ?? '',
        defaultBranchName: selectedBranch.branch?.branchName ?? '',
      );

      // Debug log for the API response
      debugPrint('==================================================');
      debugPrint('setDefaultBranch API Response:');

      final responseString = response.toString();
      final RegExp chunkPattern = RegExp('.{1,800}'); // Splits the response into 800-character chunks
      chunkPattern.allMatches(responseString).forEach((match) {
        debugPrint(match.group(0));
      });

      debugPrint('==================================================');

      if (response['status'] == 'success') {
        defaultBranchId.value = selectedBranch.branchId ?? '';

        final updatedUserData = userData.copyWith(
          defaultBranchId: selectedBranch.branchId,
          defaultBranchName: selectedBranch.branch?.branchName,
        );
        await StorageHelper.saveUserData(updatedUserData);

        Get.snackbar(
          'Success',
          'Default branch updated successfully',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        showCommonDialog(
          title: 'Error',
          message: response['message'] ?? 'Failed to update default branch',
          isError: true,
        );
      }
    } catch (e) {
      showCommonDialog(
        title: 'Error',
        message: e.toString().replaceAll('Exception:', '').trim(),
        isError: true,
      );
    } finally {
      isUpdatingDefaultBranch.value = false;
    }
  }

  Future<void> setDefaultRole(UserRole selectedRole) async {
    try {
      final UserData? userData = await StorageHelper.getUserData();
      if (userData == null || userData.id == null) {
        showCommonDialog(
          title: 'Error',
          message: 'User session not found. Please log in again.',
          isError: true,
        );
        return;
      }

      isUpdatingDefaultRole.value = true;

      final response = await _authRepository.updateUserDefaultSettings(
        userId: userData.id!,
        defaultCompanyId: userData.defaultCompanyId ?? '',
        defaultCompanyName: userData.defaultCompanyName ?? '',
        defaultRoleId: selectedRole.roleId ?? '',
        defaultRoleName: selectedRole.role?.roleName ?? '',
        defaultBranchId: userData.defaultBranchId,
        defaultBranchName: userData.defaultBranchName,
      );

      if (response['status'] == 'success') {
        defaultRoleId.value = selectedRole.roleId ?? '';

        final updatedUserData = userData.copyWith(
          defaultRoleId: selectedRole.roleId,
          defaultRoleName: selectedRole.role?.roleName,
        );
        await StorageHelper.saveUserData(updatedUserData);

        Get.snackbar(
          'Success',
          'Default role updated successfully',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        showCommonDialog(
          title: 'Error',
          message: response['message'] ?? 'Failed to update default role',
          isError: true,
        );
      }
    } catch (e) {
      showCommonDialog(
        title: 'Error',
        message: e.toString().replaceAll('Exception:', '').trim(),
        isError: true,
      );
    } finally {
      isUpdatingDefaultRole.value = false;
    }
  }

  Future<void> changeLanguage(String code) async {
    // Save short language code
    String shortCode = code.split('_')[0];

    await StorageHelper.saveLanguage(shortCode);

    var locale = Locale(shortCode);
    Get.updateLocale(locale);

    // Call the API refresh logic
    await LanguageRefreshActions.refresh(shortCode);

    await loadUserData();
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      isChangingPassword.value = true;
      final response = await _authRepository.changePassword(
        oldPassword: oldPassword,
        newPassword: newPassword,
      );
      if (response['status'] == 'success') {
        Get.back(); // close dialog
        showCommonDialog(
          title: 'Success',
          message: response['message'] ?? 'Password changed successfully',
          isError: false,
        );
      } else {
        showCommonDialog(
          title: 'Error',
          message: response['message'] ?? 'Failed to change password',
          isError: true,
        );
      }
    } catch (e) {
      showCommonDialog(
        title: 'Error',
        message: e.toString().replaceAll('Exception:', '').trim(),
        isError: true,
      );
    } finally {
      isChangingPassword.value = false;
    }
  }

  Future<void> changeMpin({
    required String oldMpin,
    required String newMpin,
  }) async {
    try {
      isChangingMpin.value = true;
      final response = await _authRepository.changeMpin(
        oldMpin: oldMpin,
        newMpin: newMpin,
      );
      if (response['status'] == 'success') {
        Get.back(); // close dialog
        showCommonDialog(
          title: 'Success',
          message: response['message'] ?? 'MPIN changed successfully',
          isError: false,
        );
      } else {
        showCommonDialog(
          title: 'Error',
          message: response['message'] ?? 'Failed to change MPIN',
          isError: true,
        );
      }
    } catch (e) {
      showCommonDialog(
        title: 'Error',
        message: e.toString().replaceAll('Exception:', '').trim(),
        isError: true,
      );
    } finally {
      isChangingMpin.value = false;
    }
  }

  Future<void> pickImage(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Change Profile Picture',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildImageSourceOption(
                  context,
                  Icons.camera_alt,
                  'Camera',
                      () async {
                    Navigator.pop(context);
                    if (await AppPermissionHandler()
                        .requestCameraPermission()) {
                      if (context.mounted) {
                        final file = await CameraService.openCustomCamera(
                          context,
                        );
                        if (file != null) {
                          profileImage.value = file;
                          await StorageHelper.saveProfileImage(file.path);
                          if (Get.isRegistered<app_menu.MenuController>()) {
                            Get.find<app_menu.MenuController>().loadProfileImage();
                          }
                        }
                      }
                    }
                  },
                ),
                _buildImageSourceOption(
                  context,
                  Icons.photo_library,
                  'Gallery',
                      () async {
                    Navigator.pop(context);
                    if (await AppPermissionHandler()
                        .requestGalleryPermission()) {
                      if (context.mounted) {
                        final file = await Navigator.push<File>(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CustomGalleryPage(),
                          ),
                        );
                        if (file != null) {
                          profileImage.value = file;
                          await StorageHelper.saveProfileImage(file.path);
                          if (Get.isRegistered<app_menu.MenuController>()) {
                            Get.find<app_menu.MenuController>().loadProfileImage();
                          }
                        }
                      }
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }



  Widget _buildImageSourceOption(
      BuildContext context,
      IconData icon,
      String label,
      VoidCallback onTap,
      ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.withOpacity(0.3)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: Theme.of(context).primaryColor),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
