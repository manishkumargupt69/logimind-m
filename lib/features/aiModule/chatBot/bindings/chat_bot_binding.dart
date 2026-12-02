import 'package:get/get.dart';
import 'package:transportation/features/aiModule/chatBot/controllers/chat_bot_controller.dart';
import 'package:transportation/features/aiModule/chatBot/repositories/chat_bot_repository.dart';
import 'package:transportation/features/aiModule/chatBot/services/chat_media_service.dart';
import 'package:transportation/features/aiModule/chatBot/services/chat_speech_service.dart';
import 'package:transportation/features/aiModule/chatBot/services/chat_tts_service.dart';

class ChatBotBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ChatBotRepository>(() => ChatBotRepository());
    Get.lazyPut<ChatSpeechService>(() => ChatSpeechService());
    Get.lazyPut<ChatTtsService>(() => ChatTtsService());
    Get.lazyPut<ChatMediaService>(() => ChatMediaService());

    Get.lazyPut<ChatBotController>(
      () => ChatBotController(
        repository: Get.find<ChatBotRepository>(),
        speechService: Get.find<ChatSpeechService>(),
        ttsService: Get.find<ChatTtsService>(),
        mediaService: Get.find<ChatMediaService>(),
      ),
    );
  }
}
