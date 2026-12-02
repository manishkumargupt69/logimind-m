abstract class ChatStreamEvent {}

class ChatThinkingEvent extends ChatStreamEvent {
  final String message;
  ChatThinkingEvent(this.message);
}

class ChatChunkEvent extends ChatStreamEvent {
  final String chunk;
  ChatChunkEvent(this.chunk);
}

class ChatDoneEvent extends ChatStreamEvent {
  final String? answer;
  final String? chatId;
  ChatDoneEvent({this.answer, this.chatId});
}

class ChatErrorEvent extends ChatStreamEvent {
  final String message;
  ChatErrorEvent(this.message);
}
