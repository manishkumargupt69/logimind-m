import 'package:get/get.dart';
import '../services/location/location_service.dart';
import '../services/api/api_service.dart';
import '../services/uom/uom_service.dart';
import '../../features/auth/data/repositories/auth_repository.dart';
import '../../features/settings/setting_controller.dart';
import '../../features/language_theme/controllers/language_theme_controller.dart';
import '../../features/profile/controllers/profile_controller.dart';
import '../../features/notification/controllers/notification_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(LocationService(), permanent: true);
    Get.put(ApiService(), permanent: true);
    Get.put(AuthRepository(), permanent: true);
    Get.put(UomService(), permanent: true);
    Get.put(SettingController(), permanent: true);
    Get.put(LanguageThemeController(), permanent: true);
    Get.lazyPut<ProfileController>(() => ProfileController(), fenix: true);
    Get.lazyPut<NotificationController>(() => NotificationController(), fenix: true);
  }
}
