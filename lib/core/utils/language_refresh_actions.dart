import 'package:get/get.dart';
import 'dart:developer';
import '../../features/menu/controllers/menu_controller.dart';
import '../../features/auth/data/repositories/auth_repository.dart';
import '../../features/menu/models/menu_response.dart';
import 'local_storage/storage_helper.dart';

/// This file contains the logic to refresh specific APIs when the language changes.
/// The user can mention/add APIs here that need to be re-called.
class LanguageRefreshActions {
  static Future<void> refresh(String langCode) async {
    log('LanguageRefreshActions: Refreshing APIs for new language: $langCode');
    
    // Refresh Menu using changeLanguage API response
    if (Get.isRegistered<MenuController>()) {
      try {
        final authRepo = Get.put(AuthRepository());
        final response = await authRepo.changeLanguage(langCode);
        
        if (response['status'] == 'success' && response['data'] != null) {
          final menuData = response['data']['menu'];
          if (menuData != null) {
            final List<MenuComponent> menuItems = (menuData as List)
                .map((e) => MenuComponent.fromJson(e))
                .toList();
            
            // Sort items by orderNo
            menuItems.sort((a, b) => (a.orderNo ?? 0).compareTo(b.orderNo ?? 0));
            
            await StorageHelper.saveRoleComponent(menuItems); // Save to local storage

            final menuController = Get.find<MenuController>();
            menuController.menuItems.assignAll(menuItems);
            log('LanguageRefreshActions: Menu updated successfully from changeLanguage API');
          }
        }
      } catch (e) {
        log('LanguageRefreshActions: Error refreshing menu: $e');
      }
    }
  }
}
