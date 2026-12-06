import 'package:get/get.dart';
import 'dart:developer';
import '../../features/menu/controllers/menu_controller.dart';
import '../../features/auth/data/repositories/auth_repository.dart';
import '../localization/app_translations.dart';
import 'local_storage/storage_helper.dart';

/// This file contains the logic to refresh specific APIs when the language changes.
/// The user can mention/add APIs here that need to be re-called.
class LanguageRefreshActions {
  /// Recursively extracts {id: componentName} from the backend menu tree without
  /// modifying or replacing the mobile-filtered menuItems structure.
  static void _extractLocalizedMenuNames(
    List<dynamic> nodes,
    Map<String, String> target,
  ) {
    for (final node in nodes) {
      if (node is! Map) continue;
      final id = node['id']?.toString();
      final name = node['componentName']?.toString();
      if (id != null && id.isNotEmpty && name != null && name.trim().isNotEmpty) {
        target[id] = name.trim();
      }
      final children = node['children'];
      if (children is List && children.isNotEmpty) {
        _extractLocalizedMenuNames(children, target);
      }
    }
  }

  /// Recursively flattens nested backend uiLabels (e.g. {'label': {'ormNumber': 'ORM Number'}})
  /// into dot-notation keys ({'label.ormNumber': 'ORM Number'}).
  static void _flattenUiLabels(
    Map<dynamic, dynamic> raw,
    Map<String, String> target, [
    String prefix = '',
  ]) {
    raw.forEach((rawKey, value) {
      final key = rawKey.toString().trim();
      if (key.isEmpty) return;
      final fullKey = prefix.isEmpty ? key : '$prefix.$key';
      if (value is Map) {
        _flattenUiLabels(value, target, fullKey);
      } else if (value != null) {
        final strVal = value
            .toString()
            .trim()
            .replaceAllMapped(RegExp(r'\{([a-zA-Z0-9_]+)\}'), (m) => '@${m[1]}');
        if (strVal.isNotEmpty) {
          target[fullKey] = strVal;
        }
      }
    });
  }

  static Future<void> refresh(String langCode) async {
    final isLoggedIn = await StorageHelper.getLoginStatus();
    if (!isLoggedIn) {
      return;
    }

    final shortCode = AppTranslations.normalizeCode(langCode);
    log('LanguageRefreshActions: Refreshing APIs for new language: $shortCode');

    // 1. Immediately apply cached uiLabels & menu names for 0ms UI update
    await AppTranslations.loadCachedUiLabels(shortCode);

    if (Get.isRegistered<MenuController>()) {
      final menuController = Get.find<MenuController>();
      final cached = await StorageHelper.getLocalizedMenuNames(shortCode);
      if (cached.isNotEmpty) {
        menuController.localizedNames.assignAll(cached);
      } else if (shortCode == 'en') {
        menuController.localizedNames.clear();
      }
    }

    try {
      final authRepo = Get.isRegistered<AuthRepository>()
          ? Get.find<AuthRepository>()
          : Get.put(AuthRepository());
      final response = await authRepo.changeLanguage(shortCode);

      if (response is Map &&
          response['status'] == 'success' &&
          response['data'] is Map) {
        final data = response['data'] as Map;

        // 2. Sync dynamic backend menu labels by UUID id
        final menuData = data['menu'];
        if (menuData is List) {
          final Map<String, String> idToName = {};
          _extractLocalizedMenuNames(menuData, idToName);

          if (idToName.isNotEmpty) {
            await StorageHelper.saveLocalizedMenuNames(shortCode, idToName);

            if (Get.isRegistered<MenuController>()) {
              final menuController = Get.find<MenuController>();
              menuController.localizedNames.assignAll(idToName);
            }
            log('LanguageRefreshActions: Localized ${idToName.length} menu labels for $shortCode');
          }
        }

        // 3. Flatten, cache, and merge backend uiLabels into GetX translations
        final uiLabelsData = data['uiLabels'];
        if (uiLabelsData is Map) {
          final Map<String, String> flatLabels = {};
          _flattenUiLabels(uiLabelsData, flatLabels);

          if (flatLabels.isNotEmpty) {
            await StorageHelper.saveLocalizedUiLabels(shortCode, flatLabels);
            final changed = AppTranslations.mergeBackendUiLabels(
              shortCode,
              flatLabels,
            );
            if (changed && Get.locale?.languageCode == shortCode) {
              Get.forceAppUpdate();
            }
            log('LanguageRefreshActions: Merged ${flatLabels.length} backend uiLabels for $shortCode');
          }
        }
      }
    } catch (e) {
      log('LanguageRefreshActions: Error refreshing language data: $e');
    }
  }
}
