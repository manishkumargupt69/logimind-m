import 'package:get/get.dart';
import '../../../routes/app_routes.dart';
import '../../../core/utils/local_storage/storage_helper.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    _navigateToNext();
  }

  void _navigateToNext() async {
    await Future.delayed(const Duration(seconds: 3));

    final isIntroSeen = await StorageHelper.isIntroSeen();
    if (!isIntroSeen) {
      Get.offNamed(AppRoutes.languageTheme);
    } else {
      final isLoggedIn = await StorageHelper.getLoginStatus();
      if (isLoggedIn) {
        final token = await StorageHelper.getToken();
        final exp = await StorageHelper.getTokenExpiry();
        final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
        if (token == null || token.isEmpty || exp == null || now >= exp) {
          await StorageHelper.clearUserData();
          Get.offNamed(AppRoutes.auth);
          return;
        }
        Get.offNamed(AppRoutes.auth, arguments: {'unlock': true});
      } else {
        Get.offNamed(AppRoutes.auth);
      }
    }
  }
}
