import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import '../models/chat_session_detail_model.dart';
import '../models/chat_session_model.dart';
import '../models/chat_stream_event.dart';

/// StreamTransformer that converts raw line-separated SSE string lines into [ChatStreamEvent]s.
class SseStreamTransformer extends StreamTransformerBase<String, ChatStreamEvent> {
  const SseStreamTransformer();

  @override
  Stream<ChatStreamEvent> bind(Stream<String> stream) {
    String? currentEvent;

    return stream.transform(const LineSplitter()).transform(
      StreamTransformer<String, ChatStreamEvent>.fromHandlers(
        handleData: (line, sink) {
          final trimmed = line.trim();
          if (trimmed.isEmpty) {
            currentEvent = null;
            return;
          }

          if (trimmed.startsWith('event:')) {
            currentEvent = trimmed.substring(6).trim();
          } else if (trimmed.startsWith('data:')) {
            final dataStr = trimmed.substring(5).trim();
            if (dataStr.isEmpty) return;

            try {
              final data = jsonDecode(dataStr);
              if (data is! Map<String, dynamic>) return;

              if (currentEvent == 'thinking') {
                final msg = data['message']?.toString() ?? 'Thinking...';
                sink.add(ChatThinkingEvent(msg));
              } else if (currentEvent == 'error') {
                final msg = data['message']?.toString() ??
                    'Service is not available right now.';
                sink.add(ChatErrorEvent(msg));
              } else if (currentEvent == 'chunk') {
                final chunk = data['chunk']?.toString() ?? '';
                if (chunk.isNotEmpty) {
                  sink.add(ChatChunkEvent(chunk));
                }
              } else if (currentEvent == 'done') {
                final answer = data['answer']?.toString();
                final newChatId = data['chatId']?.toString();
                sink.add(ChatDoneEvent(answer: answer, chatId: newChatId));
              }
            } catch (e) {
              debugPrint("SseStreamTransformer: Error decoding SSE data: $e");
            }
          }
        },
      ),
    );
  }
}

class ChatBotRepository {
  final ApiService _api;

  ChatBotRepository({ApiService? apiService})
      : _api = apiService ?? Get.find<ApiService>();

  /// Sends a query to AI Chat Stream endpoint and transforms the raw SSE HTTP response
  /// into a strongly-typed stream of [ChatStreamEvent]s using [SseStreamTransformer].
  Stream<ChatStreamEvent> sendMessageStream({
    required String query,
    String? chatId,
  }) async* {
    final payload = {
      "query": query,
      if (chatId != null && chatId.isNotEmpty) "chatId": chatId,
    };

    try {
      final streamedResponse = await _api.postStreaming(
        Endpoints.chatStream(),
        payload,
      );

      if (streamedResponse.statusCode != 200) {
        yield ChatErrorEvent('HTTP ${streamedResponse.statusCode} Error');
        return;
      }

      yield* streamedResponse.stream
          .transform(utf8.decoder)
          .transform(const SseStreamTransformer());
    } catch (e) {
      debugPrint("ChatBotRepository: Stream error: $e");
      yield ChatErrorEvent(e.toString().replaceAll('Exception:', '').trim());
    }
  }

  /// Fetches paginated recent chat session history.
  Future<ChatSessionModel> fetchHistory({
    required int page,
    required int limit,
    String sortBy = 'updatedAt',
    String sortOrder = 'desc',
  }) async {
    final payload = {
      "page": page,
      "limit": limit,
      "sortBy": sortBy,
      "sortOrder": sortOrder,
    };

    final response = await _api.postJson(Endpoints.chatBotHistory(), payload);
    return ChatSessionModel.fromJson(Map<String, dynamic>.from(response as Map));
  }

  /// Fetches details for a specific chat session by ID.
  Future<ChatSessionDetailModel> fetchSessionDetails(String sessionId) async {
    final payload = {
      "include": {"messages": true}
    };

    final response = await _api.postJson(
      Endpoints.chatBotDetails(sessionId),
      payload,
    );

    if (response is Map) {
      return ChatSessionDetailModel.fromJson(Map<String, dynamic>.from(response));
    }
    return ChatSessionDetailModel(status: 'error', message: 'Failed to fetch session details');
  }
}
