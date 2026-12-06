import 'package:get/get.dart';
import '../../features/auth/data/models/login_response.dart';
import '../utils/local_storage/storage_helper.dart';
import 'translations/en_us.dart';

class AppTranslations extends Translations {
  final String initialLangCode;
  final Map<String, String> initialCachedLabels;

  AppTranslations({
    this.initialLangCode = 'en',
    this.initialCachedLabels = const {},
  });

  /// Offline fallback list of languages when backend login languageData is not cached yet.
  static List<LanguageData> get defaultLanguages => [
    LanguageData(code: 'en', name: 'English', nativeName: 'English', isActive: true),
    LanguageData(code: 'hi', name: 'Hindi', nativeName: 'हिन्दी', isActive: true),
    LanguageData(code: 'gu', name: 'Gujarati', nativeName: 'ગુજરાતી', isActive: true),
    LanguageData(code: 'ta', name: 'Tamil', nativeName: 'தமிழ்', isActive: true),
    LanguageData(code: 'te', name: 'Telugu', nativeName: 'తెలుగు', isActive: true),
    LanguageData(code: 'ml', name: 'Malayalam', nativeName: 'മലയാളം', isActive: true),
    LanguageData(code: 'mr', name: 'Marathi', nativeName: 'मराठी', isActive: true),
    LanguageData(code: 'fr', name: 'French', nativeName: 'Français', isActive: true),
    LanguageData(code: 'de', name: 'German', nativeName: 'Deutsch', isActive: true),
    LanguageData(code: 'tl', name: 'Tagalog', nativeName: 'Wikang Tagalog', isActive: true),
    LanguageData(code: 'ms', name: 'Malay', nativeName: 'Bahasa Melayu', isActive: true),
    LanguageData(code: 'id', name: 'Indonesian', nativeName: 'Bahasa Indonesia', isActive: true),
    LanguageData(code: 'ar', name: 'Arabic', nativeName: 'العربية', isActive: true),
  ];

  /// Bridges legacy flat .tr keys whose names differ slightly from backend uiLabels dot-keys.
  static const Map<String, String> _legacyFlatKeyAliases = {
    'setting': 'navbar.setting',
    'profile': 'navbar.profile',
    'notification': 'navbar.notification',
    'financial_year': 'navbar.financialYear',
    'company': 'navbar.company',
    'branch': 'navbar.branch',
    'active_sessions': 'navbar.activeSessions',
    'no_active_sessions': 'navbar.noActiveSessions',
    'logout': 'dialogs.logout',
    'confirm': 'dialogs.confirm',
    'verify': 'verification.verify',
    'enter_code': 'verification.enterCode',
    'resend_code': 'verification.resendCode',
    'didnt_receive_code': 'verification.didntReceiveCode',
    'forgot_password': 'forgotPassword.title',
    'forgot_password_subtitle': 'forgotPassword.subtitle',
    'send_otp': 'auth.sendCode',
    'language': 'tabs.language',
    'refresh': 'common.refresh',
    'select_role': 'common.selectRole',
    'switch_role': 'common.switchRole',
    'dob': 'label.dob',
    'phone_number': 'label.mobileNumber',
    'email': 'label.email',
    'password': 'label.password',
    'support': 'label.customerSupport',
  };

  /// Normalizes any locale string (e.g. 'hi_IN' or 'HI') to its 2-letter code ('hi').
  static String normalizeCode(String? code) {
    if (code == null || code.trim().isEmpty) return 'en';
    return code.trim().split('_').first.split('-').first.toLowerCase();
  }

  /// Ensures a mutable translation map exists for [code] in GetX.
  static void loadLanguageIfNeeded(String code) {
    final shortCode = normalizeCode(code);
    if (!Get.translations.containsKey(shortCode)) {
      Get.addTranslations({
        shortCode: shortCode == 'en'
            ? Map<String, String>.from(enUs)
            : <String, String>{},
      });
    }
  }

  /// Expands backend dot-keys to ALSO populate all matching legacy flat snake_case
  /// keys in enUs (both explicit aliases and automatic snake_case <-> camelCase matches).
  static Map<String, String> _withLegacyAliases(Map<String, String> backendLabels) {
    final Map<String, String> expanded = Map<String, String>.from(backendLabels);

    // 1. Explicit aliases where flat key name differs from backend key name
    _legacyFlatKeyAliases.forEach((flatKey, dotKey) {
      final backendVal = backendLabels[dotKey];
      if (backendVal != null && backendVal.trim().isNotEmpty) {
        expanded[flatKey] = backendVal.trim();
      }
    });

    // 2. Automatic snake_case <-> camelCase bridge for all flat keys in enUs.
    //    Prioritizes primary sections (navbar, label, buttons, verification, auth,
    //    dialogs, common, group, tabs) and non-ASCII translated strings over tooltips.
    const preferredPrefixes = [
      'navbar.',
      'label.',
      'buttons.',
      'verification.',
      'auth.',
      'forgotPassword.',
      'newPassword.',
      'dialogs.',
      'common.',
      'group.',
      'tabs.',
    ];
    final asciiOnly = RegExp(r'^[\x00-\x7F]+$');
    final Map<String, String> normalizedBackend = {};

    // Pass A: Primary sections first
    for (final prefix in preferredPrefixes) {
      backendLabels.forEach((dotKey, val) {
        if (!dotKey.startsWith(prefix)) return;
        final trimmed = val.trim();
        if (trimmed.isEmpty) return;
        final shortProp = dotKey.split('.').last.replaceAll('_', '').toLowerCase();
        final existing = normalizedBackend[shortProp];
        if (existing == null || (asciiOnly.hasMatch(existing) && !asciiOnly.hasMatch(trimmed))) {
          normalizedBackend[shortProp] = trimmed;
        }
      });
    }

    // Pass B: Remaining sections (placeholder, tooltips, etc.)
    backendLabels.forEach((dotKey, val) {
      final trimmed = val.trim();
      if (trimmed.isEmpty) return;
      final shortProp = dotKey.split('.').last.replaceAll('_', '').toLowerCase();
      final existing = normalizedBackend[shortProp];
      if (existing == null || (asciiOnly.hasMatch(existing) && !asciiOnly.hasMatch(trimmed))) {
        normalizedBackend[shortProp] = trimmed;
      }
    });

    for (final enKey in enUs.keys) {
      if (enKey.contains('.') || expanded.containsKey(enKey)) continue;
      final normalizedFlat = enKey.replaceAll('_', '').toLowerCase();
      final matchedVal = normalizedBackend[normalizedFlat];
      if (matchedVal != null) {
        expanded[enKey] = matchedVal;
      }
    }

    return expanded;
  }

  /// Merges flattened backend uiLabels into GetX for [code].
  /// Any key missing in [backendLabels] is left absent for non-English locales so
  /// GetX automatically falls back to 'en' (en_us.dart).
  static bool mergeBackendUiLabels(
    String code,
    Map<String, String> backendLabels,
  ) {
    if (backendLabels.isEmpty) return false;
    final shortCode = normalizeCode(code);
    loadLanguageIfNeeded(shortCode);

    final expanded = _withLegacyAliases(backendLabels);
    final existingMap = Get.translations[shortCode];
    final Map<String, String> toMerge = {};

    expanded.forEach((key, value) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return;
      if (existingMap == null || existingMap[key] != trimmed) {
        toMerge[key] = trimmed;
      }
    });

    if (toMerge.isEmpty) return false;

    if (shortCode == 'en') {
      final updated = Map<String, String>.from(existingMap ?? enUs)..addAll(toMerge);
      Get.translations['en'] = updated;
    } else {
      Get.translations[shortCode] = Map<String, String>.from(existingMap ?? {})
        ..addAll(toMerge);
    }
    return true;
  }

  /// Loads cached backend uiLabels for [code] from local storage (0ms UI reuse).
  static Future<bool> loadCachedUiLabels(String code) async {
    final shortCode = normalizeCode(code);
    final cached = await StorageHelper.getLocalizedUiLabels(shortCode);
    if (cached.isEmpty) return false;
    return mergeBackendUiLabels(shortCode, cached);
  }

  /// At startup, load mutable 'en' fallback + cached backend labels for the active language.
  @override
  Map<String, Map<String, String>> get keys {
    final active = normalizeCode(initialLangCode);
    final enMap = Map<String, String>.from(enUs);
    if (active == 'en') {
      if (initialCachedLabels.isNotEmpty) {
        enMap.addAll(_withLegacyAliases(initialCachedLabels));
      }
      return {'en': enMap};
    }
    return {
      'en': enMap,
      active: _withLegacyAliases(initialCachedLabels),
    };
  }
}
