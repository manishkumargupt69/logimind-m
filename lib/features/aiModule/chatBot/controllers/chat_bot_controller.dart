import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:transportation/core/utils/local_storage/storage_helper.dart';
import 'package:transportation/core/utils/snackbar_helper.dart';
import '../models/chat_session_model.dart';
import '../models/chat_session_detail_model.dart';
import '../models/chat_message_model.dart';
import '../models/chat_stream_event.dart';
import '../repositories/chat_bot_repository.dart';
import '../services/chat_speech_service.dart';
import '../services/chat_tts_service.dart';
import '../services/chat_media_service.dart';

class ChatBotController extends GetxController {
  final ChatBotRepository _repository;
  final ChatSpeechService _speechService;
  final ChatTtsService _ttsService;
  final ChatMediaService _mediaService;

  ChatBotController({
    ChatBotRepository? repository,
    ChatSpeechService? speechService,
    ChatTtsService? ttsService,
    ChatMediaService? mediaService,
  })  : _repository = repository ?? ChatBotRepository(),
        _speechService = speechService ?? ChatSpeechService(),
        _ttsService = ttsService ?? ChatTtsService(),
        _mediaService = mediaService ?? ChatMediaService();

  StreamSubscription<ChatStreamEvent>? _streamSubscription;

  final RxList<SessionItem> historyItems = <SessionItem>[].obs;
  final RxList<ChatMessageModel> messages = <ChatMessageModel>[].obs;
  final RxBool isLoadingHistory = false.obs;
  final RxBool isFetchingMoreHistory = false.obs;
  final RxBool hasMoreHistory = true.obs;
  int _historyPage = 1;
  final int _historyLimit = 20;

  final RxBool isSendingMessage = false.obs;
  final RxBool isThinking = false.obs;
  final RxString thinkingMessage = ''.obs;
  final RxBool isListening = false.obs;
  final RxBool isSpeaking = false.obs;
  final RxBool showAttachmentMenu = false.obs;
  final RxString selectedAttachmentName = ''.obs;
  final RxString speakingMessageId = ''.obs;
  final RxString currentChatId = ''.obs;
  final RxString userName = 'User'.obs;
  final RxnString lastFailedQuery = RxnString();

  final TextEditingController messageController = TextEditingController();
  final RxString messageText = ''.obs;
  final ScrollController scrollController = ScrollController();
  final ScrollController historyScrollController = ScrollController();

  final List<Map<String, String>> quickActions = [
    {
      "title": "Support Ticket Report",
      "query": "Generate a comprehensive support ticket summary report including: total ticket counts by status (Open, In Progress, Resolved, Closed) as a table, priority distribution (Critical, High, Medium, Low) as a bar chart, average resolution time by category, top 5 issue types by volume, and a monthly trend overview with actionable insights."
    },
    {
      "title": "LogiNetra Features",
      "query": "Summarize the key features of this LogiNetra transport management system"
    },
    {
      "title": "Create Booking",
      "query": "How do I create a new booking in the system? Walk me through the steps."
    }
  ];

  @override
  void onInit() {
    super.onInit();
    _loadUserInfo();
    _initTts();
    fetchHistory();
    _initHistoryScrollListener();
    messageController.addListener(() {
      messageText.value = messageController.text;
    });
  }

  void _initHistoryScrollListener() {
    historyScrollController.addListener(() {
      if (historyScrollController.position.pixels >=
              historyScrollController.position.maxScrollExtent - 200 &&
          !isFetchingMoreHistory.value &&
          hasMoreHistory.value &&
          !isLoadingHistory.value) {
        fetchHistory(isLoadMore: true);
      }
    });
  }

  void _initTts() {
    _ttsService.initTts(
      onStart: () {
        isSpeaking.value = true;
      },
      onComplete: () {
        isSpeaking.value = false;
        speakingMessageId.value = '';
      },
      onError: (msg) {
        isSpeaking.value = false;
        speakingMessageId.value = '';
      },
    );
  }

  Future<void> speak(String text, {String? messageId}) async {
    final targetId = messageId ?? text;
    if (isSpeaking.value && speakingMessageId.value == targetId) {
      await stopSpeaking();
    } else {
      if (isSpeaking.value) {
        await stopSpeaking();
      }
      speakingMessageId.value = targetId;
      isSpeaking.value = true;
      await _ttsService.speak(text);
    }
  }

  Future<void> stopSpeaking() async {
    await _ttsService.stop();
    isSpeaking.value = false;
    speakingMessageId.value = '';
  }

  void toggleListening() async {
    if (isListening.value) {
      await _speechService.stopListening();
      isListening.value = false;
    } else {
      bool available = await _speechService.startListening(
        onResult: (text, isFinal) {
          messageController.text = text;
          if (isFinal) {
            isListening.value = false;
          }
        },
        onStatusDone: () {
          isListening.value = false;
        },
        onError: (_) {
          isListening.value = false;
        },
      );

      if (available) {
        isListening.value = true;
      } else {
        SnackbarHelper.showError('Speech recognition not available', title: "Error");
      }
    }
  }

  Future<void> _loadUserInfo() async {
    final userData = await StorageHelper.getUserData();
    if (userData != null && userData.name != null) {
      userName.value = userData.name!.split(' ')[0];
    }
  }

  String get greeting {
    final hour = DateTime.now().hour;

    if (hour >= 5 && hour < 12) {
      return 'Good Morning';
    } else if (hour >= 12 && hour < 17) {
      return 'Good Afternoon';
    } else if (hour >= 17 && hour < 21) {
      return 'Good Evening';
    } else {
      return 'Good Night';
    }
  }

  Future<void> fetchHistory({bool isLoadMore = false}) async {
    try {
      if (isLoadMore) {
        if (!hasMoreHistory.value || isFetchingMoreHistory.value) return;
        isFetchingMoreHistory.value = true;
        _historyPage++;
      } else {
        isLoadingHistory.value = true;
        _historyPage = 1;
        hasMoreHistory.value = true;
      }

      final historyModel = await _repository.fetchHistory(
        page: _historyPage,
        limit: _historyLimit,
        sortBy: "updatedAt",
        sortOrder: "desc",
      );

      if (historyModel.status == 'success' && historyModel.data != null) {
        final newItems = historyModel.data!.data ?? [];

        if (isLoadMore) {
          historyItems.addAll(newItems);
        } else {
          historyItems.assignAll(newItems);
        }

        if (newItems.length < _historyLimit) {
          hasMoreHistory.value = false;
        }
      }
    } catch (e) {
      if (isLoadMore) _historyPage--;
      SnackbarHelper.showError('Failed to load history: $e', title: "Error");
    } finally {
      isLoadingHistory.value = false;
      isFetchingMoreHistory.value = false;
    }
  }

  void _appendBotChunk(String chunk) {
    if (messages.isNotEmpty && !messages.last.isUser) {
      final lastMsg = messages.last;
      messages[messages.length - 1] = lastMsg.copyWith(
        message: lastMsg.message + chunk,
      );
    } else {
      messages.add(ChatMessageModel(
        message: chunk,
        isUser: false,
        createdAt: DateTime.now(),
      ));
    }
    _scrollToBottom(isForce: false);
  }

  void clearAttachment() {
    selectedAttachmentName.value = '';
  }

  void _handleStreamError(String errorMsg, String query) {
    lastFailedQuery.value = query;
    if (messages.isNotEmpty && !messages.last.isUser) {
      final last = messages.last;
      if (!last.isInterrupted) {
        messages[messages.length - 1] = last.copyWith(
          message: '${last.message}\n\n⚠️ [Response interrupted]',
          isInterrupted: true,
        );
      }
    } else {
      messages.add(ChatMessageModel(
        message: '⚠️ [Response interrupted]',
        isUser: false,
        createdAt: DateTime.now(),
        isInterrupted: true,
      ));
    }
    SnackbarHelper.showError(
      errorMsg.isNotEmpty ? errorMsg : "Service is not available right now.",
      title: "Error",
    );
  }

  void retryLastMessage() {
    final query = lastFailedQuery.value;
    if (query != null && query.isNotEmpty) {
      if (messages.isNotEmpty && !messages.last.isUser && messages.last.isInterrupted) {
        messages.removeLast();
      }
      lastFailedQuery.value = null;
      sendMessage(query: query);
    }
  }

  Future<void> sendMessage({String? query}) async {
    if (isSendingMessage.value) return;

    final text = query ?? messageController.text.trim();
    if (text.isEmpty && selectedAttachmentName.value.isEmpty) return;

    if (query == null) {
      messageController.clear();
    }

    String messageToSend = text;
    if (selectedAttachmentName.value.isNotEmpty) {
      messageToSend = text.isNotEmpty
          ? '$text\n[Attachment: ${selectedAttachmentName.value}]'
          : '[Attachment: ${selectedAttachmentName.value}]';
    }

    clearAttachment();

    messages.add(ChatMessageModel(
      message: messageToSend,
      isUser: true,
      createdAt: DateTime.now(),
    ));
    _scrollToBottom(isForce: true);

    try {
      isSendingMessage.value = true;
      isThinking.value = true;
      thinkingMessage.value = '';
      lastFailedQuery.value = null;

      await _streamSubscription?.cancel();

      final Completer<void> streamCompleter = Completer<void>();

      final stream = _repository.sendMessageStream(
        query: messageToSend,
        chatId: currentChatId.value.isEmpty ? null : currentChatId.value,
      );

      _streamSubscription = stream.listen(
        (event) {
          if (event is ChatThinkingEvent) {
            thinkingMessage.value = event.message;
          } else if (event is ChatChunkEvent) {
            isThinking.value = false;
            _appendBotChunk(event.chunk);
          } else if (event is ChatDoneEvent) {
            isThinking.value = false;
            if (event.answer != null && event.answer!.isNotEmpty) {
              if (messages.isNotEmpty && !messages.last.isUser) {
                messages[messages.length - 1] = messages.last.copyWith(message: event.answer!);
              } else {
                messages.add(ChatMessageModel(
                  message: event.answer!,
                  isUser: false,
                  createdAt: DateTime.now(),
                ));
              }
            }
            final wasNewSession = currentChatId.value.isEmpty;
            if (event.chatId != null && event.chatId!.isNotEmpty) {
              currentChatId.value = event.chatId!;
            }
            if (wasNewSession) {
              fetchHistory();
            }
          } else if (event is ChatErrorEvent) {
            isThinking.value = false;
            _handleStreamError(event.message, messageToSend);
          }
        },
        onError: (e) {
          isThinking.value = false;
          _handleStreamError('Failed to get response: $e', messageToSend);
          if (!streamCompleter.isCompleted) {
            streamCompleter.complete();
          }
        },
        onDone: () {
          if (!streamCompleter.isCompleted) {
            streamCompleter.complete();
          }
        },
        cancelOnError: true,
      );

      await streamCompleter.future;
    } catch (e) {
      isThinking.value = false;
      _handleStreamError('Failed to get response: $e', messageToSend);
    } finally {
      _streamSubscription = null;
      isSendingMessage.value = false;
      isThinking.value = false;
      thinkingMessage.value = '';
      _scrollToBottom(isForce: true);
    }
  }

  void cancelActiveStream() {
    _streamSubscription?.cancel();
    _streamSubscription = null;
    isSendingMessage.value = false;
    isThinking.value = false;
    thinkingMessage.value = '';
  }

  void startNewChat() {
    cancelActiveStream();
    stopSpeaking();
    _speechService.stopListening();
    isListening.value = false;
    messages.clear();
    currentChatId.value = '';
    showAttachmentMenu.value = false;
    lastFailedQuery.value = null;
    clearAttachment();
  }

  void toggleAttachmentMenu() {
    showAttachmentMenu.value = !showAttachmentMenu.value;
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final image = await _mediaService.pickImage(source);
      if (image != null) {
        selectedAttachmentName.value = image.name;
      }
    } catch (e) {
      SnackbarHelper.showError('Failed to pick image: $e', title: "Error");
    }
    showAttachmentMenu.value = false;
  }

  Future<void> pickFile() async {
    try {
      final file = await _mediaService.pickFile();
      if (file != null) {
        selectedAttachmentName.value = file.name;
      }
    } catch (e) {
      SnackbarHelper.showError('Failed to pick file: $e', title: "Error");
    }
    showAttachmentMenu.value = false;
  }

  Future<void> loadSession(SessionItem session) async {
    if (session.id == null) return;

    startNewChat();
    currentChatId.value = session.chatId ?? '';

    try {
      isSendingMessage.value = true;

      final ChatSessionDetailModel sessionDetail =
          await _repository.fetchSessionDetails(session.id!);
      final apiMessages = sessionDetail.data?.messages;

      if (apiMessages != null) {
        for (var msg in apiMessages) {
          if (msg.query != null && msg.query!.isNotEmpty) {
            messages.add(ChatMessageModel(
              message: msg.query!,
              isUser: true,
              createdAt: msg.createdAt != null
                  ? DateTime.tryParse(msg.createdAt!)?.toLocal()
                  : null,
            ));
          }
          if (msg.answer != null && msg.answer!.isNotEmpty) {
            messages.add(ChatMessageModel(
              message: msg.answer!,
              isUser: false,
              createdAt: msg.createdAt != null
                  ? DateTime.tryParse(msg.createdAt!)?.toLocal()
                  : null,
            ));
          }
        }
      }
    } catch (e) {
      SnackbarHelper.showError('Failed to load session details: $e', title: "Error");
    } finally {
      isSendingMessage.value = false;
      _scrollToBottom(isForce: true);
    }
  }

  Timer? _scrollDebounce;

  void _scrollToBottom({bool isForce = false}) {
    if (_scrollDebounce?.isActive ?? false) {
      if (!isForce) return;
      _scrollDebounce?.cancel();
    }

    _scrollDebounce = Timer(const Duration(milliseconds: 100), () {
      if (!scrollController.hasClients) return;

      final position = scrollController.position;
      final isNearBottom = position.extentAfter < 200;

      if (isForce || isNearBottom) {
        scrollController.animateTo(
          position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void onClose() {
    cancelActiveStream();
    _scrollDebounce?.cancel();
    messageController.dispose();
    scrollController.dispose();
    historyScrollController.dispose();
    _speechService.stopListening();
    _ttsService.stop();
    super.onClose();
  }
}
