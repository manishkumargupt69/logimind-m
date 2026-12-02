import 'package:get/get.dart';
import '../profile/controllers/profile_controller.dart';
import '../menu/controllers/menu_controller.dart';
import '../aiModule/chatBot/controllers/chat_bot_controller.dart';
import '../gpsData/tracking/tracking_controller.dart';
import '../notification/controllers/notification_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileController>(() => ProfileController(), fenix: true);
    Get.lazyPut<MenuController>(() => MenuController(), fenix: true);
    Get.lazyPut<ChatBotController>(() => ChatBotController(), fenix: true);
    Get.lazyPut<TrackingController>(() => TrackingController(), fenix: true);
    Get.lazyPut<NotificationController>(() => NotificationController(), fenix: true);
  }
}
