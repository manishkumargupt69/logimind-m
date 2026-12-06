import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:transportation/core/models/user_data.dart';
import '../../../core/utils/crypto/aes_crypto.dart';
import '../../../core/utils/crypto/app_secrets.dart';
import 'package:local_auth/local_auth.dart';
import '../../../routes/app_routes.dart';
import '../../../core/utils/local_storage/storage_helper.dart';
import '../data/repositories/auth_repository.dart';
import '../../../core/services/api/endpoints.dart';
import '../../../core/widgets/dialogs/common_dialog.dart';
import '../../../core/services/notification/push_notification_service.dart';
import '../../language_theme/controllers/language_theme_controller.dart';
import '../data/models/login_response.dart';

class AuthController extends GetxController {
  // Dependencies
  final AuthRepository _authRepository = Get.find<AuthRepository>();

  // State
  final RxBool isLogin = true.obs;
  final RxString loginMethod = 'email'.obs; // 'email', 'phone', 'mpin'
  final RxBool isPasswordVisible = false.obs;
  final RxBool isRememberMe = false.obs;
  final RxBool isLoading = false.obs;
  final RxBool unlockMode = false.obs;
  final RxList<String> rememberedLoginIds = <String>[].obs;
  final RxBool isLoadingRememberedLogins = false.obs;

  // Active Sessions / Session Limit State
  final RxBool isSessionLimitReached = false.obs;
  final RxString sessionActionToken = ''.obs;
  final RxList<ActiveSessionModel> activeSessions = <ActiveSessionModel>[].obs;
  final RxInt maxSessions = 5.obs;
  final RxBool isSlotAvailable = false.obs;
  final RxString loggingOutSessionId = ''.obs;
  String _lastLoginMethod = 'email';
  String _lastLoginPhoneMobile = '';
  String _lastLoginPhoneOtp = '';

  // Environment Selection
  final RxString selectedEnvironment = 'Dev'.obs;

  @override
  void onInit() {
    super.onInit();
    _loadEnvironment();
    _loadRememberedLogins();
    _initUnlockState();
  }

  Future<void> _initUnlockState() async {
    final args = Get.arguments ?? {};
    if (args is Map && args['unlock'] == true) {
      unlockMode.value = true;
      isLogin.value = true;
      loginMethod.value = 'mpin';
      _maybeAutoBiometricUnlock();
      return;
    }

    final isLoggedIn = await StorageHelper.getLoginStatus();
    if (isLoggedIn) {
      final token = await StorageHelper.getToken();
      final exp = await StorageHelper.getTokenExpiry();
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      if (token != null && token.isNotEmpty && exp != null && now < exp) {
        unlockMode.value = true;
        isLogin.value = true;
        loginMethod.value = 'mpin';
        _maybeAutoBiometricUnlock();
      } else {
        await StorageHelper.clearUserData();
      }
    }
  }

  void _loadEnvironment() {
    final currentUrl = Endpoints.baseUrl;
    final entry = Endpoints.environments.entries.firstWhere(
          (e) => e.value == currentUrl,
      orElse: () => const MapEntry('Dev', 'http://dev.loginetra.com/api'),
    );
    selectedEnvironment.value = entry.key;
  }

  Future<void> changeEnvironment(String name) async {
    if (Endpoints.environments.containsKey(name)) {
      final url = Endpoints.environments[name]!;
      Endpoints.baseUrl = url;
      selectedEnvironment.value = name;
      await StorageHelper.saveBaseUrl(url);
      Get.back();
      showCommonDialog(
        title: 'Environment Changed',
        message: 'Switched to $name environment',
        isError: false,
      );
    }
  }

  // Text Controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final phoneController = TextEditingController();
  final usernameController = TextEditingController();
  final dobController = TextEditingController();
  final mpinController = TextEditingController();

  // Focus Nodes
  final emailFocusNode = FocusNode();
  final passwordFocusNode = FocusNode();
  final phoneFocusNode = FocusNode();
  final mpinFocusNode = FocusNode();
  final usernameFocusNode = FocusNode();

  // Methods
  void toggleMode() {
    isLogin.value = !isLogin.value;
    // Reset fields or state if needed
  }

  void setLoginMethod(String method) {
    loginMethod.value = method;
    if (method != 'mpin') {
      unlockMode.value = false;
    }
    // Request focus for the new method's input field after a slight delay to allow UI rebuild
    Future.delayed(const Duration(milliseconds: 100), () {
      if (method == 'email') {
        emailFocusNode.requestFocus();
      } else if (method == 'phone') {
        phoneFocusNode.requestFocus();
      } else if (method == 'mpin') {
        phoneFocusNode.requestFocus();
      }
    });
  }

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleRememberMe(bool? value) {
    isRememberMe.value = value ?? false;
  }

  Future<void> _loadRememberedLogins() async {
    if (isLoadingRememberedLogins.value) return;
    try {
      isLoadingRememberedLogins.value = true;
      final ids = await StorageHelper.getRememberedLoginIds();
      rememberedLoginIds.assignAll(ids);
    } catch (_) {
      rememberedLoginIds.clear();
    } finally {
      isLoadingRememberedLogins.value = false;
    }
  }

  bool _looksLikePhone(String v) {
    final s = v.trim();
    return RegExp(r'^[0-9]{6,}$').hasMatch(s);
  }

  Future<void> openRememberedLoginPicker(BuildContext context) async {
    if (isLoadingRememberedLogins.value) return;
    if (rememberedLoginIds.isEmpty) return;

    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        final scheme = theme.colorScheme;
        return SafeArea(
          top: false,
          child: Container(
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Select User ID',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.only(bottom: 12),
                    itemCount: rememberedLoginIds.length,
                    separatorBuilder: (_, __) => Divider(
                      height: 1,
                      color: scheme.outlineVariant.withValues(alpha: 0.4),
                    ),
                    itemBuilder: (_, index) {
                      final id = rememberedLoginIds[index];
                      return ListTile(
                        title: Text(id),
                        leading: Icon(
                          _looksLikePhone(id)
                              ? Icons.phone_android_outlined
                              : Icons.person_outline,
                        ),
                        onTap: () => Navigator.of(ctx).pop(id),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selected == null || selected.trim().isEmpty) return;
    final pw = await StorageHelper.getRememberedPassword(selected) ?? '';

    if (loginMethod.value == 'email') {
      emailController.text = selected.trim();
      passwordController.text = pw;
      Future.delayed(const Duration(milliseconds: 80), () {
        passwordFocusNode.requestFocus();
      });
      return;
    }

    if (_looksLikePhone(selected)) {
      phoneController.text = selected.trim();
      passwordController.text = pw;
      return;
    }

    loginMethod.value = 'email';
    emailController.text = selected.trim();
    passwordController.text = pw;
    Future.delayed(const Duration(milliseconds: 120), () {
      passwordFocusNode.requestFocus();
    });
  }

  Future<void> selectDate(BuildContext context) async {
    final DateTime today = DateTime.now();
    final DateTime lastDate = DateTime(today.year, today.month, today.day);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(today.year - 18, today.month, today.day),
      firstDate: DateTime(1900),
      lastDate: lastDate, // Future dates disabled
    );

    if (picked != null) {
      dobController.text =
      "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
    }
  }

  void onAuthAction() {
    if (unlockMode.value && loginMethod.value == 'mpin') {
      _unlock();
    } else if (isLogin.value) {
      _login();
    } else {
      Get.toNamed(AppRoutes.signup);
    }
  }

  int? _jwtExpSeconds(String token) {
    try {
      final parts = token.split('.');
      if (parts.length < 2) return null;
      final payload = parts[1];
      final normalized = base64.normalize(
        payload.replaceAll('-', '+').replaceAll('_', '/'),
      );
      final decoded = utf8.decode(base64.decode(normalized));
      final json = jsonDecode(decoded);
      if (json is! Map) return null;
      final exp = json['exp'];
      if (exp is int) return exp;
      if (exp is String) return int.tryParse(exp);
      if (exp is num) return exp.toInt();
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveTokenAndExpiry(String token) async {
    await StorageHelper.saveToken(token);
    final exp = _jwtExpSeconds(token);
    if (exp != null) {
      await StorageHelper.saveTokenExpiry(exp);
    }
  }

  Future<void> _saveLanguagesAndSync(List<LanguageData>? languages) async {
    if (languages == null || languages.isEmpty) return;
    await StorageHelper.saveLanguages(languages);
    if (Get.isRegistered<LanguageThemeController>()) {
      await Get.find<LanguageThemeController>().reloadLanguages();
    }
  }

  Future<void> _maybePromptBiometricEnable() async {
    final alreadyPrompted = await StorageHelper.getBiometricPrompted();
    if (alreadyPrompted) return;

    final enabled = await Get.to<bool>(() => const _BiometricEnableScreen());
    await StorageHelper.saveBiometricPrompted(true);
    await StorageHelper.saveBiometricEnabled(enabled == true);
  }

  Future<void> _maybeAutoBiometricUnlock() async {
    try {
      final enabled = await StorageHelper.getBiometricEnabled();
      if (!enabled) return;
      final auth = LocalAuthentication();
      final canCheck = await auth.canCheckBiometrics;
      final supported = canCheck || await auth.isDeviceSupported();
      if (!supported) return;
      final didAuthenticate = await auth.authenticate(
        localizedReason: 'Unlock to continue',
        biometricOnly: true,
      );
      if (didAuthenticate) {
        Get.offAllNamed(AppRoutes.dashboard);
      }
    } catch (_) {}
  }

  Future<bool> _routeForMpinSetupIfNeeded({
    required bool fromMpinLogin,
    required String? mobile,
    required bool? hasMpin,
  }) async {
    if (fromMpinLogin) return false;
    if (hasMpin == false) {
      await StorageHelper.clearPinSetCompleted();
      Get.offNamed(
        AppRoutes.newMpin,
        arguments: {
          'mobile': (mobile ?? '').trim(),
          'fromLogin': true,
          'isFirstMpinSetup': true,
        },
      );
      return true;
    }
    return false;
  }

  Future<void> _saveDefaultCompanyBranchRole(UserData userData) async {
    if (userData.userCompany != null && userData.userCompany!.isNotEmpty) {
      // Find default company or fallback to first
      final defaultCompanyId = userData.defaultCompanyId;
      final selectedCompanyObj = userData.userCompany!.firstWhereOrNull(
            (c) => c.companyId == defaultCompanyId,
      ) ??
          userData.userCompany!.first;

      // Save Company
      if (selectedCompanyObj.company != null) {
        await StorageHelper.saveSelectedCompany(
          selectedCompanyObj.company!.name ?? '',
        );
        await StorageHelper.saveSelectedCompanyId(
          selectedCompanyObj.companyId ?? '',
        );
      }

      // Save Branch (Respect defaults)
      if (selectedCompanyObj.userBranch != null &&
          selectedCompanyObj.userBranch!.isNotEmpty) {
        final defaultBranchId = userData.defaultBranchId ?? selectedCompanyObj.defaultBranchId;
        final selectedBranchObj = selectedCompanyObj.userBranch!.firstWhereOrNull(
              (b) => b.branchId == defaultBranchId,
        ) ??
            selectedCompanyObj.userBranch!.first;

        await StorageHelper.saveSelectedBranch(
          selectedBranchObj.branch?.branchName ?? '',
        );
        await StorageHelper.saveSelectedBranchId(
          selectedBranchObj.branchId ?? '',
        );
      }

      // Save Role (Respect defaults)
      if (selectedCompanyObj.userRole != null &&
          selectedCompanyObj.userRole!.isNotEmpty) {
        final defaultRoleId = userData.defaultRoleId ?? selectedCompanyObj.defaultRoleId;
        final selectedRoleObj = selectedCompanyObj.userRole!.firstWhereOrNull(
              (r) => r.roleId == defaultRoleId,
        ) ??
            selectedCompanyObj.userRole!.first;

        await StorageHelper.saveSelectedRole(
          selectedRoleObj.role?.roleName ?? '',
        );
        await StorageHelper.saveSelectedRoleId(selectedRoleObj.roleId ?? '');
      }
    }
  }

  Future<void> loginWithPhone(String mobile, String otp) async {
    try {
      isLoading.value = true;
      final response = await _authRepository.login(
        mobile,
        null,
        loginOtp: otp,
        detail: true,
      );

      if (response.isSessionLimitReached) {
        handleSessionLimitReached(response, method: 'phone', mobile: mobile, otp: otp);
        return;
      }

      if (response.status == 'success' && response.data != null && response.data!.token != null) {
        final data = response.data!;
        if (data.token != null) {
          await _saveTokenAndExpiry(data.token!);
        }
        if (data.userData != null) {
          await StorageHelper.saveUserData(data.userData!);
          await _saveDefaultCompanyBranchRole(data.userData!); // Updated to use helper
        }
        if (data.languageData != null && data.languageData!.isNotEmpty) {
        await _saveLanguagesAndSync(data.languageData);
        }

        if (data.roleComponent != null) {
          await StorageHelper.saveRoleComponent(data.roleComponent!);
        }

        if (data.financialYear != null && data.financialYear!.isNotEmpty) {
          await StorageHelper.saveFinancialYears(data.financialYear!);
          // Automatically select the first financial year as default
          await StorageHelper.saveSelectedFinancialYear(
            data.financialYear!.first,
          );
        }

        if (data.languageData != null && data.languageData!.isNotEmpty) {
        await _saveLanguagesAndSync(data.languageData);
        }

        await StorageHelper.saveLoginStatus(true);
        await PushNotificationService.instance.syncFcmTokenToBackend();
        final navigated = await _routeForMpinSetupIfNeeded(
          fromMpinLogin: false,
          mobile: data.userData?.mobile ?? mobile,
          hasMpin: data.userData?.hasMpin,
        );
        if (navigated) return;

        FocusManager.instance.primaryFocus?.unfocus();
        await _maybePromptBiometricEnable();
        Get.offAllNamed(AppRoutes.dashboard);
      } else if (response.isSessionLimitReached) {
        handleSessionLimitReached(response, method: 'phone', mobile: mobile, otp: otp);
      } else {
        showCommonDialog(
          title: 'Error',
          message: response.message ?? 'Login failed',
          isError: true,
        );
      }
    } catch (e) {
      print('Login error: $e');
      showCommonDialog(title: 'Error', message: e.toString(), isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _login() async {
    // Implement login logic based on loginMethod
    print('Login with ${loginMethod.value}');

    if (loginMethod.value == 'phone') {
      final mobile = phoneController.text;
      if (mobile.isEmpty) {
        showCommonDialog(
          title: 'Error',
          message: 'Please enter mobile number',
          isError: true,
        );
        return;
      }
      // Send OTP first
      try {
        isLoading.value = true;
        final response = await _authRepository.sendOtp(
          mobile,
          'LOGIN',
          isLogin: true,
        );
        debugPrint("OTP Response: ${jsonEncode(response)}");
        isLoading.value = false;
        debugPrint('OTP Response: ${jsonEncode(response)}');

        if (response['status'] == 'success') {
          showCommonDialog(
            title: 'Success',
            message: response['message'] ?? 'Otp Generated successfully',
            onConfirm: () {
              Get.toNamed(
                AppRoutes.verification,
                arguments: {'mobile': mobile, 'type': 'login'},
              );
            },
            isError: false,
          );
        } else {
          showCommonDialog(
            title: 'Error',
            message: response['message'] ?? 'User not found',
            isError: true,
          );
        }
      } catch (e) {
        isLoading.value = false;
        showCommonDialog(
          title: 'Error',
          message: 'Failed to send OTP: $e',
          isError: true,
        );
      }
      return;
    }

    if (loginMethod.value == 'mpin') {
      if (phoneController.text.isEmpty || mpinController.text.isEmpty) {
        showCommonDialog(
          title: 'Error',
          message: 'Please enter mobile number and MPIN',
          isError: true,
        );
        return;
      }

      try {
        isLoading.value = true;
        final response = await _authRepository.login(
          phoneController.text,
          null,
          mpin: mpinController.text,
          detail: true,
        );

        if (response.isSessionLimitReached) {
          handleSessionLimitReached(response, method: 'mpin');
          return;
        }

        if (response.status == 'success' && response.data != null && response.data!.token != null) {
          final data = response.data!;
          if (data.token != null) {
            await _saveTokenAndExpiry(data.token!);
          }
          if (data.userData != null) {
            await StorageHelper.saveUserData(data.userData!);

            // Save default selections from userData
            await _saveDefaultCompanyBranchRole(data.userData!);
          }
          if (data.languageData != null && data.languageData!.isNotEmpty) {
          await _saveLanguagesAndSync(data.languageData);
          }

          if (data.financialYear != null && data.financialYear!.isNotEmpty) {
            await StorageHelper.saveFinancialYears(data.financialYear!);
            // Automatically select the first financial year as default
            await StorageHelper.saveSelectedFinancialYear(
              data.financialYear!.first,
            );
          }

          if (data.roleComponent != null) {
            await StorageHelper.saveRoleComponent(data.roleComponent!);
          }

          await StorageHelper.saveLoginStatus(true);
          await PushNotificationService.instance.syncFcmTokenToBackend();
          final navigated = await _routeForMpinSetupIfNeeded(
            fromMpinLogin: true,
            mobile: data.userData?.mobile ?? phoneController.text.trim(),
            hasMpin: data.userData?.hasMpin,
          );
          if (navigated) return;
          await _maybePromptBiometricEnable();
          Get.offAllNamed(AppRoutes.dashboard);
        } else {
          showCommonDialog(
            title: 'Error',
            message: response.message ?? 'Please correct m-pin',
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
        isLoading.value = false;
      }
      return;
    }

    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      showCommonDialog(
        title: 'Error',
        message: 'Please enter email and password',
        isError: true,
      );
      return;
    }

    try {
      isLoading.value = true;
      final response = await _authRepository.login(
        emailController.text.trim(),
        passwordController.text,
        detail: true,
      );

      if (response.isSessionLimitReached) {
        handleSessionLimitReached(response, method: 'email');
        return;
      }

      if (response.status == 'success' && response.data != null && response.data!.token != null) {
        final data = response.data!;
        if (data.token != null) {
          await _saveTokenAndExpiry(data.token!);
        }
        if (data.userData != null) {
          await StorageHelper.saveUserData(data.userData!);
          await _saveDefaultCompanyBranchRole(data.userData!); // Updated to use helper
        }
        if (data.financialYear != null && data.financialYear!.isNotEmpty) {
          await StorageHelper.saveFinancialYears(data.financialYear!);
          // Automatically select the first financial year as default
          await StorageHelper.saveSelectedFinancialYear(
            data.financialYear!.first,
          );
        }

        if (data.roleComponent != null) {
          await StorageHelper.saveRoleComponent(data.roleComponent!);
        }

        if (data.languageData != null && data.languageData!.isNotEmpty) {
        await _saveLanguagesAndSync(data.languageData);
        }
        if (isRememberMe.value) {
          await StorageHelper.saveRememberedLogin(
            userId: emailController.text.trim(),
            password: passwordController.text,
          );
          await _loadRememberedLogins();
        }
        await StorageHelper.saveLoginStatus(true);
        await PushNotificationService.instance.syncFcmTokenToBackend();
        final navigated = await _routeForMpinSetupIfNeeded(
          fromMpinLogin: false,
          mobile: data.userData?.mobile ?? emailController.text.trim(),
          hasMpin: data.userData?.hasMpin,
        );
        if (navigated) return;

        FocusManager.instance.primaryFocus?.unfocus();
        await _maybePromptBiometricEnable();
        Get.offAllNamed(AppRoutes.dashboard);
      } else if (response.isSessionLimitReached) {
        handleSessionLimitReached(response, method: 'email');
      } else {
        showCommonDialog(
          title: 'Error',
          message: response.message ?? 'Login failed',
          isError: true,
        );
      }
    } catch (e) {
      print('Login error: $e');
      showCommonDialog(title: 'Error', message: e.toString(), isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _unlock() async {
    try {
      final mpin = mpinController.text.trim();
      if (mpin.isEmpty || mpin.length != 4) {
        showCommonDialog(
          title: 'Error',
          message: 'Please enter a valid 4-digit MPIN',
          isError: true,
        );
        return;
      }
      final userData = await StorageHelper.getUserData();
      final mobile = userData?.mobile ?? '';
      if (mobile.isEmpty) {
        showCommonDialog(
          title: 'Error',
          message: 'Mobile number not found. Please login again.',
          isError: true,
        );
        await StorageHelper.clearUserData();
        Get.offAllNamed(AppRoutes.auth);
        return;
      }

      isLoading.value = true;
      final response = await _authRepository.login(
        mobile,
        null,
        mpin: mpin,
        detail: true,
      );

      if (response.isSessionLimitReached) {
        handleSessionLimitReached(response, method: 'mpin');
        return;
      }

      if (response.status == 'success' && response.data != null && response.data!.token != null) {
        final data = response.data!;
        if (data.token != null) {
          await _saveTokenAndExpiry(data.token!);
        }
        if (data.userData != null) {
          await StorageHelper.saveUserData(data.userData!);
        }
        if (data.financialYear != null && data.financialYear!.isNotEmpty) {
          await StorageHelper.saveFinancialYears(data.financialYear!);
          await StorageHelper.saveSelectedFinancialYear(
            data.financialYear!.first,
          );
        }
        if (data.roleComponent != null) {
          await StorageHelper.saveRoleComponent(data.roleComponent!);
        }
        if (data.languageData != null && data.languageData!.isNotEmpty) {
        await _saveLanguagesAndSync(data.languageData);
        }
        await StorageHelper.saveLoginStatus(true);
        Get.offAllNamed(AppRoutes.dashboard);
      } else if (response.isSessionLimitReached) {
        handleSessionLimitReached(response, method: 'mpin');
      } else {
        showCommonDialog(
          title: 'Error',
          message: response.message ?? 'Invalid MPIN',
          isError: true,
        );
      }
    } catch (e) {
      showCommonDialog(title: 'Error', message: e.toString(), isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  void handleSessionLimitReached(
    LoginResponse response, {
    required String method,
    String? mobile,
    String? otp,
  }) {
    _lastLoginMethod = method;
    if (mobile != null) _lastLoginPhoneMobile = mobile;
    if (otp != null) _lastLoginPhoneOtp = otp;

    sessionActionToken.value = response.sessionActionToken ?? '';
    final sessions = response.activeSessions ?? [];
    activeSessions.assignAll(sessions);

    final limit = response.maxSessions ?? (sessions.length > 5 ? sessions.length : 5);
    maxSessions.value = limit;
    isSlotAvailable.value = activeSessions.length < maxSessions.value;
    isSessionLimitReached.value = true;
  }

  void clearSessionLimit() {
    isSessionLimitReached.value = false;
    sessionActionToken.value = '';
    activeSessions.clear();
    isSlotAvailable.value = false;
    loggingOutSessionId.value = '';
  }

  void toggleActiveSessionsPreview() {
    if (isSessionLimitReached.value) {
      clearSessionLimit();
      return;
    }

    sessionActionToken.value =
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VySWQiOiI4MjNhODdlMS01NGYwLTRjNDEtYWExNy02MjYxOGZiODBiNDYiLCJhY3Rpb24iOiJTRVNTSU9OX0FDVElPTiIsImlhdCI6MTc5Mjc0NTEwMywiZXhwIjoxNzkyNzQ2MDAzfQ.-skFvojXhaa1hs7vGykjLd2rJ-rb-Uv4a7HbCXUp_xs';

    activeSessions.assignAll([
      ActiveSessionModel(
        id: 'f86e131f-6771-4698-881c-5e7cd0a5a447',
        platform: 'MOBILE',
        device: 'MOBILE',
        loginSource: 'MOBILE',
        ipAddress: '14.96.96.111',
        lastActivityAt: '2026-10-23 14:14:53',
      ),
      ActiveSessionModel(
        id: '417c2667-76b1-4050-9072-02ccf3c45f4b',
        platform: 'MOBILE',
        device: 'MOBILE',
        loginSource: 'MOBILE',
        ipAddress: '14.96.96.111',
        lastActivityAt: '2026-10-23 13:42:56',
      ),
      ActiveSessionModel(
        id: '62f1101c-2efc-4e77-b81d-c807153757fb',
        platform: 'MOBILE',
        device: 'MOBILE',
        loginSource: 'MOBILE',
        ipAddress: '14.96.96.111',
        lastActivityAt: '2026-10-23 13:42:41',
      ),
      ActiveSessionModel(
        id: 'd4965a66-5595-456d-8898-a0dd71a92828',
        platform: 'MOBILE',
        device: 'MOBILE',
        loginSource: 'MOBILE',
        ipAddress: '14.96.96.111',
        lastActivityAt: '2026-10-23 11:54:58',
      ),
      ActiveSessionModel(
        id: 'da7aefb2-c0b8-4a82-9fde-3aa1749a133f',
        platform: 'MOBILE',
        device: 'MOBILE',
        loginSource: 'MOBILE',
        ipAddress: '14.96.96.111',
        lastActivityAt: '2026-10-23 11:51:43',
      ),
    ]);

    maxSessions.value = 5;
    isSlotAvailable.value = false;
    isSessionLimitReached.value = true;
  }

  Future<void> logoutActiveSession(ActiveSessionModel session) async {
    if (loggingOutSessionId.value.isNotEmpty) return;
    if (session.id.isEmpty) return;

    try {
      loggingOutSessionId.value = session.id;
      final response = await _authRepository.logoutSessionByToken(
        sessionId: session.id,
        sessionActionToken: sessionActionToken.value,
      );

      final msg = (response is Map ? response['message'] : null)?.toString() ??
          'Session logged out successfully';

      activeSessions.removeWhere((s) => s.id == session.id);

      if (activeSessions.length < maxSessions.value) {
        isSlotAvailable.value = true;
      }

      Get.snackbar(
        'Success',
        msg,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF10243C),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      debugPrint('Error logging out session: ');
      Get.snackbar(
        'Error',
        'Failed to logout session. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    } finally {
      loggingOutSessionId.value = '';
    }
  }

  Future<void> proceedToSignIn() async {
    if (!isSlotAvailable.value) {
      Get.snackbar(
        'Action Required',
        'Please logout from an active session before proceeding.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFD97706),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
      return;
    }

    clearSessionLimit();

    switch (_lastLoginMethod) {
      case 'phone':
        if (_lastLoginPhoneMobile.isNotEmpty && _lastLoginPhoneOtp.isNotEmpty) {
          await loginWithPhone(_lastLoginPhoneMobile, _lastLoginPhoneOtp);
        }
        break;
      case 'mpin':
        await _unlock();
        break;
      case 'email':
      default:
        await _login();
        break;
    }
  }

  void _register() {
    // Implement registration logic
    print('Registering user');
    // Navigate to verification or home
    Get.toNamed(AppRoutes.verification);
  }

  void testEncryptDecrypt() {
    final password = passwordController.text;
    if (password.isEmpty) {
      showCommonDialog(
        title: 'Error',
        message: 'Enter a password first',
        isError: true,
      );
      return;
    }
    try {
      final keyBytes = AppSecrets.secretKeyBytes;
      final payload = AesCrypto.encryptCbcPkcs7(
        plaintext: password,
        keyBytes: keyBytes,
      );
      final decrypted = AesCrypto.decryptCbcPkcs7(
        cipherTextBase64: payload.cipherTextBase64,
        ivBase64: payload.ivBase64,
        keyBytes: keyBytes,
      );
      Get.dialog(
        AlertDialog(
          title: const Text('Encryption Test'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Original:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SelectableText(password),
                const SizedBox(height: 12),
                const Text(
                  'Encrypted (cipher):',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SelectableText(payload.cipherTextBase64),
                const SizedBox(height: 8),
                const Text(
                  'IV:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SelectableText(payload.ivBase64),
                const SizedBox(height: 12),
                const Text(
                  'Decrypted:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SelectableText(decrypted),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      decrypted == password ? Icons.check_circle : Icons.error,
                      color: decrypted == password ? Colors.green : Colors.red,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      decrypted == password
                          ? 'Match — encryption OK'
                          : 'MISMATCH!',
                      style: TextStyle(
                        color: decrypted == password
                            ? Colors.green
                            : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Get.back(), child: const Text('Close')),
          ],
        ),
      );
    } catch (e) {
      showCommonDialog(
        title: 'Encryption Error',
        message: e.toString(),
        isError: true,
      );
    }
  }

  void onGoogleSignIn() {
    print('Google Sign In');
  }

  void onAppleSignUp() {
    print('Apple Sign In');
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    phoneController.dispose();
    usernameController.dispose();
    dobController.dispose();
    mpinController.dispose();
    emailFocusNode.dispose();
    passwordFocusNode.dispose();
    phoneFocusNode.dispose();
    mpinFocusNode.dispose();
    usernameFocusNode.dispose();
    super.onClose();
  }
}

class _BiometricEnableScreen extends StatefulWidget {
  const _BiometricEnableScreen();

  @override
  State<_BiometricEnableScreen> createState() => _BiometricEnableScreenState();
}

class _BiometricEnableScreenState extends State<_BiometricEnableScreen> {
  bool _loading = false;
  bool _checking = true;
  bool _supported = false;

  @override
  void initState() {
    super.initState();
    _checkSupport();
  }

  Future<void> _checkSupport() async {
    try {
      final auth = LocalAuthentication();
      final canCheck = await auth.canCheckBiometrics;
      final supported = canCheck || await auth.isDeviceSupported();
      if (!mounted) return;
      setState(() {
        _supported = supported;
        _checking = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _supported = false;
        _checking = false;
      });
    }
  }

  Future<void> _enable() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final auth = LocalAuthentication();
      final didAuthenticate = await auth.authenticate(
        localizedReason: 'authenticate_to_enable_biometric'.tr,
        biometricOnly: true,
      );
      if (!mounted) return;
      if (didAuthenticate) {
        Get.back(result: true);
      } else {
        setState(() => _loading = false);
        Get.snackbar(
          'biometric'.tr,
          'authentication_failed'.tr,
          colorText: Colors.white,
          backgroundColor: Colors.red,
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      Get.snackbar(
        'biometric'.tr,
        'authentication_failed'.tr,
        colorText: Colors.white,
        backgroundColor: Colors.red,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              Icon(Icons.fingerprint, size: 72, color: colorScheme.primary),
              const SizedBox(height: 20),
              Text(
                'enable_biometric_login'.tr,
                textAlign: TextAlign.center,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _checking
                    ? 'checking_biometric_availability'.tr
                    : _supported
                    ? 'enable_biometric_desc'.tr
                    : 'biometric_not_available'.tr,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _loading
                          ? null
                          : () => Get.back(result: false),
                      child: Text('skip'.tr),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: (_loading || _checking || !_supported)
                          ? null
                          : _enable,
                      child: _loading
                          ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                          : Text('enable'.tr),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
