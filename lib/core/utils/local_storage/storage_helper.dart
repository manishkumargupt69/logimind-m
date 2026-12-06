import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/models/user_data.dart';
import '../../../../core/models/user_details.dart';
import '../../../../core/models/financial_year.dart';
import '../../../features/auth/data/models/login_response.dart';
import '../../../features/menu/models/menu_response.dart';

class StorageHelper {
  static const String _languageKey = 'selected_language';
  static const String _languagesKey = 'available_languages';
  static const String _themeModeKey = 'theme_mode';
  static const String userDataKey = 'userData';
  static const String financialYearKey = 'financialYear';
  static const String selectedFinancialYearKey = 'selectedFinancialYear';
  static const String selectedCompanyKey = 'selectedCompany';
  static const String selectedCompanyIdKey = 'selectedCompanyId';
  static const String selectedBranchKey = 'selectedBranch';
  static const String selectedBranchIdKey = 'selectedBranchId';
  static const String selectedRoleKey = 'selectedRole';
  static const String selectedRoleIdKey = 'selectedRoleId';
  static const String roleComponentKey = 'roleComponent';
  static const String isLoggedInKey = 'isLoggedIn';
  static const String _isIntroSeenKey = 'is_intro_seen';
  static const String userDetailsKey = 'userDetails';
  static const String biometricEnabledKey = 'biometric_enabled';
  static const String biometricPromptedKey = 'biometric_prompted';
  static const String pinSetCompletedKey = 'pin_set_completed';
  static const String dashboardCachePrefix = 'dashboard_cache_';
  static const String tokenKey = 'token';
  static const String tokenExpiryKey = 'token_exp';
  static const String _fcmTokenKey = 'fcm_token';
  static const String _savedLoginIdsKey = 'saved_login_ids';
  static const String _savedLoginPwPrefix = 'saved_login_pw_';
  static const String _primaryColorKey = 'primary_color';
  static const String _fontSizeKey = 'font_size_multiplier';
  static const String _drawerStyleKey = 'drawer_style';
  static const String _profileImageKey = 'profile_image_path';
  static const String _baseUrlKey = 'selected_base_url';
  static const String _localMpinKey = 'local_mpin_hash';
  static const String _defaultWeightUomKey = 'default_weight_uom';
  static const String _defaultVolumeUomKey = 'default_volume_uom';
  static const String _defaultDistanceUomKey = 'default_distance_uom';
  static const String _localizedMenuPrefix = 'localized_menu_names_';
  static const String _uiLabelsPrefix = 'localized_ui_labels_';
  static final FlutterSecureStorage _secure = const FlutterSecureStorage();

  // In-memory cache for 0ms synchronous/fast header access
  static String? _cachedLanguage;

  static String _credentialKey(String userId) {
    final normalized = userId.trim().toLowerCase();
    final digest = sha256.convert(utf8.encode(normalized)).toString();
    return '$_savedLoginPwPrefix$digest';
  }

  // Save base URL
  static Future<void> saveBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_baseUrlKey, url);
  }

  // Get base URL
  static Future<String?> getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_baseUrlKey);
  }

  // Save language code (normalized to 2-letter code and cached in memory)
  static Future<void> saveLanguage(String languageCode) async {
    final normalized = languageCode.trim().split('_').first.split('-').first.toLowerCase();
    _cachedLanguage = normalized;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, normalized);
  }

  // Save available languages
  static Future<void> saveLanguages(List<LanguageData> languages) async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedData = jsonEncode(languages.map((e) => e.toJson()).toList());
    await prefs.setString(_languagesKey, encodedData);
  }

  // Get available languages
  static Future<List<LanguageData>> getLanguages() async {
    final prefs = await SharedPreferences.getInstance();
    final String? encodedData = prefs.getString(_languagesKey);
    if (encodedData != null) {
      final List<dynamic> decodedData = jsonDecode(encodedData);
      return decodedData.map((e) => LanguageData.fromJson(e)).toList();
    }
    return [];
  }

  // Get saved language code (0ms from in-memory cache after first read)
  static Future<String?> getLanguage() async {
    if (_cachedLanguage != null) return _cachedLanguage;
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_languageKey);
    if (saved != null && saved.trim().isNotEmpty) {
      _cachedLanguage = saved.trim().split('_').first.split('-').first.toLowerCase();
    }
    return _cachedLanguage;
  }

  // Save theme mode: 'system' | 'light' | 'dark'
  static Future<void> saveThemeMode(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, mode);
  }

  // Get theme mode
  static Future<String?> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_themeModeKey);
  }

  // Save user data model
  static Future<void> saveUserData(UserData userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(userDataKey, jsonEncode(userData.toJson()));
  }

  // Get user data model
  static Future<UserData?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final userDataString = prefs.getString(userDataKey);
    if (userDataString != null) {
      return UserData.fromJson(jsonDecode(userDataString));
    }
    return null;
  }

  // Save financial years
  static Future<void> saveFinancialYears(List<FinancialYear> years) async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedData = jsonEncode(years.map((e) => e.toJson()).toList());
    await prefs.setString(financialYearKey, encodedData);
  }

  // Get financial years
  static Future<List<FinancialYear>> getFinancialYears() async {
    final prefs = await SharedPreferences.getInstance();
    final String? encodedData = prefs.getString(financialYearKey);
    if (encodedData != null) {
      final List<dynamic> decodedData = jsonDecode(encodedData);
      return decodedData.map((e) => FinancialYear.fromJson(e)).toList();
    }
    return [];
  }

  // Save selected financial year
  static Future<void> saveSelectedFinancialYear(FinancialYear year) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(selectedFinancialYearKey, jsonEncode(year.toJson()));
  }

  // Get selected financial year
  static Future<FinancialYear?> getSelectedFinancialYear() async {
    final prefs = await SharedPreferences.getInstance();
    final String? encodedData = prefs.getString(selectedFinancialYearKey);
    if (encodedData != null) {
      return FinancialYear.fromJson(jsonDecode(encodedData));
    }
    return null;
  }

  // Save selected company name
  static Future<void> saveSelectedCompany(String companyName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(selectedCompanyKey, companyName);
  }

  // Get selected company name
  static Future<String?> getSelectedCompany() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(selectedCompanyKey);
  }

  static Future<void> saveSelectedCompanyId(String companyId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(selectedCompanyIdKey, companyId);
  }

  static Future<String?> getSelectedCompanyId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(selectedCompanyIdKey);
  }

  // Save selected branch name
  static Future<void> saveSelectedBranch(String branchName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(selectedBranchKey, branchName);
  }

  // Get selected branch name
  static Future<String?> getSelectedBranch() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(selectedBranchKey);
  }

  static Future<void> saveSelectedBranchId(String branchId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(selectedBranchIdKey, branchId);
  }

  static Future<String?> getSelectedBranchId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(selectedBranchIdKey);
  }

  // Save selected role name
  static Future<void> saveSelectedRole(String roleName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(selectedRoleKey, roleName);
  }

  // Get selected role name
  static Future<String?> getSelectedRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(selectedRoleKey);
  }

  static Future<void> saveSelectedRoleId(String roleId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(selectedRoleIdKey, roleId);
  }

  static Future<String?> getSelectedRoleId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(selectedRoleIdKey);
  }

  // Save login status
  static Future<void> saveLoginStatus(bool isLoggedIn) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(isLoggedInKey, isLoggedIn);
  }

  // Get login status
  static Future<bool> getLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(isLoggedInKey) ?? false;
  }

  // Save token
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(tokenKey, token);
  }

  // Get token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenKey);
  }

  static Future<void> saveFcmToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_fcmTokenKey, token);
  }

  static Future<String?> getFcmToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_fcmTokenKey);
  }

  static Future<void> saveTokenExpiry(int expSeconds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(tokenExpiryKey, expSeconds);
  }

  static Future<int?> getTokenExpiry() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(tokenExpiryKey);
  }

  // Clear all user data (for logout)
  static Future<void> clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(userDataKey);
    await prefs.remove(userDetailsKey);
    await prefs.remove(tokenKey);
    await prefs.remove(tokenExpiryKey);
    await prefs.remove(financialYearKey);
    await prefs.remove(selectedFinancialYearKey);
    await prefs.remove(selectedCompanyKey);
    await prefs.remove(selectedBranchKey);
    await prefs.remove(selectedRoleKey);
    await prefs.remove(selectedRoleIdKey);
    await prefs.remove(_drawerStyleKey);
    await prefs.setBool(isLoggedInKey, false);
    await _secure.delete(key: _localMpinKey);
  }

  static Future<void> clearAllLocalData() async {
    _cachedLanguage = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await _secure.deleteAll();
  }

  static Future<List<String>> getRememberedLoginIds() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_savedLoginIdsKey) ?? <String>[];
    return list.where((e) => e.trim().isNotEmpty).toList();
  }

  static Future<void> saveRememberedLogin({
    required String userId,
    required String password,
  }) async {
    final id = userId.trim();
    if (id.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getStringList(_savedLoginIdsKey) ?? <String>[];
    final next = <String>[id, ...current.where((e) => e.trim() != id)];
    await prefs.setStringList(_savedLoginIdsKey, next);
    await _secure.write(key: _credentialKey(id), value: password);
  }

  static Future<String?> getRememberedPassword(String userId) async {
    final id = userId.trim();
    if (id.isEmpty) return null;
    return _secure.read(key: _credentialKey(id));
  }

  static Future<void> deleteRememberedLogin(String userId) async {
    final id = userId.trim();
    if (id.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getStringList(_savedLoginIdsKey) ?? <String>[];
    await prefs.setStringList(
      _savedLoginIdsKey,
      current.where((e) => e.trim() != id).toList(),
    );
    await _secure.delete(key: _credentialKey(id));
  }

  static Future<void> clearRememberedLogins() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_savedLoginIdsKey) ?? <String>[];
    for (final id in ids) {
      final v = id.trim();
      if (v.isEmpty) continue;
      await _secure.delete(key: _credentialKey(v));
    }
    await prefs.remove(_savedLoginIdsKey);
  }

  // Save intro seen status
  static Future<void> saveIntroSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isIntroSeenKey, true);
  }

  // Check if intro is seen
  static Future<bool> isIntroSeen() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isIntroSeenKey) ?? false;
  }

  static Future<void> saveUserDetails(UserDetails details) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(userDetailsKey, jsonEncode(details.toJson()));
  }

  static Future<UserDetails?> getUserDetails() async {
    final prefs = await SharedPreferences.getInstance();
    final s = prefs.getString(userDetailsKey);
    if (s == null) return null;
    return UserDetails.fromJson(jsonDecode(s));
  }

  static Future<void> saveBiometricEnabled(bool v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(biometricEnabledKey, v);
  }

  static Future<bool> getBiometricEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(biometricEnabledKey) ?? false;
  }

  static Future<void> saveBiometricPrompted(bool v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(biometricPromptedKey, v);
  }

  static Future<bool> getBiometricPrompted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(biometricPromptedKey) ?? false;
  }

  static Future<void> markPinSetCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(pinSetCompletedKey, true);
  }

  static Future<bool> wasPinSetJustCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(pinSetCompletedKey) ?? false;
  }

  static Future<void> clearPinSetCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(pinSetCompletedKey, false);
  }

  static Future<void> saveLocalMpin(String mpin) async {
    final bytes = utf8.encode(mpin);
    final digest = sha256.convert(bytes).toString();
    await _secure.write(key: _localMpinKey, value: digest);
  }

  static Future<bool> hasLocalMpin() async {
    final v = await _secure.read(key: _localMpinKey);
    return v != null && v.isNotEmpty;
  }

  static Future<bool> verifyLocalMpin(String mpin) async {
    final saved = await _secure.read(key: _localMpinKey);
    if (saved == null || saved.isEmpty) return false;
    final bytes = utf8.encode(mpin);
    final digest = sha256.convert(bytes).toString();
    return digest == saved;
  }

  static Future<void> saveDashboardCache(String lang, List<Map<String, dynamic>> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$dashboardCachePrefix$lang', jsonEncode(list));
  }

  static Future<List<Map<String, dynamic>>> getDashboardCache(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    final s = prefs.getString('$dashboardCachePrefix$lang');
    if (s == null || s.isEmpty) return [];
    final raw = jsonDecode(s) as List;
    return raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  // Font Size methods
  static Future<void> saveFontSize(double multiplier) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_fontSizeKey, multiplier);
  }

  static Future<double> getFontSize() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_fontSizeKey) ?? 1.0;
  }

  // Drawer style methods
  static Future<void> saveDrawerStyle(String style) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_drawerStyleKey, style);
  }

  static Future<String?> getDrawerStyle() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_drawerStyleKey);
  }

  // Primary Color methods
  static Future<void> savePrimaryColor(int colorValue) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_primaryColorKey, colorValue);
  }

  static Future<int?> getPrimaryColor() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_primaryColorKey);
  }

  // Save profile image path
  static Future<void> saveProfileImage(String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileImageKey, path);
  }

  // Get profile image path
  static Future<String?> getProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_profileImageKey);
  }

  // Save role component (Menu Items)
  static Future<void> saveRoleComponent(List<MenuComponent> menuItems) async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedData = jsonEncode(menuItems.map((e) => e.toJson()).toList());
    await prefs.setString(roleComponentKey, encodedData);
  }

  // Get role component (Menu Items)
  static Future<List<MenuComponent>> getRoleComponent() async {
    final prefs = await SharedPreferences.getInstance();
    final String? encodedData = prefs.getString(roleComponentKey);
    if (encodedData != null) {
      final List<dynamic> decodedData = jsonDecode(encodedData);
      return decodedData.map((e) => MenuComponent.fromJson(e)).toList();
    }
    return [];
  }

  // Save default weight UOM code
  static Future<void> saveDefaultWeightUom(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_defaultWeightUomKey, code);
  }

  // Get default weight UOM code
  static Future<String?> getDefaultWeightUom() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_defaultWeightUomKey);
  }

  // Save default volume UOM code
  static Future<void> saveDefaultVolumeUom(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_defaultVolumeUomKey, code);
  }

  // Get default volume UOM code
  static Future<String?> getDefaultVolumeUom() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_defaultVolumeUomKey);
  }

  // Save default distance UOM code
  static Future<void> saveDefaultDistanceUom(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_defaultDistanceUomKey, code);
  }

  // Get default distance UOM code
  static Future<String?> getDefaultDistanceUom() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_defaultDistanceUomKey);
  }

  // Save localized menu display names ({menuId: translatedComponentName}) per language
  static Future<void> saveLocalizedMenuNames(
    String langCode,
    Map<String, String> names,
  ) async {
    final normalized =
        langCode.trim().split('_').first.split('-').first.toLowerCase();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_localizedMenuPrefix$normalized', jsonEncode(names));
  }

  // Get cached localized menu display names for a language
  static Future<Map<String, String>> getLocalizedMenuNames(
    String langCode,
  ) async {
    final normalized =
        langCode.trim().split('_').first.split('-').first.toLowerCase();
    final prefs = await SharedPreferences.getInstance();
    final encoded = prefs.getString('$_localizedMenuPrefix$normalized');
    if (encoded == null || encoded.isEmpty) return {};
    try {
      final decoded = jsonDecode(encoded);
      if (decoded is Map) {
        return decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
      }
    } catch (_) {}
    return {};
  }

  // Save flattened backend uiLabels ({'section.key': 'translatedValue'}) per language
  static Future<void> saveLocalizedUiLabels(
    String langCode,
    Map<String, String> labels,
  ) async {
    final normalized =
        langCode.trim().split('_').first.split('-').first.toLowerCase();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_uiLabelsPrefix$normalized', jsonEncode(labels));
  }

  // Get cached flattened backend uiLabels for a language
  static Future<Map<String, String>> getLocalizedUiLabels(
    String langCode,
  ) async {
    final normalized =
        langCode.trim().split('_').first.split('-').first.toLowerCase();
    final prefs = await SharedPreferences.getInstance();
    final encoded = prefs.getString('$_uiLabelsPrefix$normalized');
    if (encoded == null || encoded.isEmpty) return {};
    try {
      final decoded = jsonDecode(encoded);
      if (decoded is Map) {
        return decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
      }
    } catch (_) {}
    return {};
  }
}
