class ChatMessageModel {
  final String message;
  final bool isUser;
  final DateTime? createdAt;
  final bool isInterrupted;

  const ChatMessageModel({
    required this.message,
    required this.isUser,
    this.createdAt,
    this.isInterrupted = false,
  });

  ChatMessageModel copyWith({
    String? message,
    bool? isUser,
    DateTime? createdAt,
    bool? isInterrupted,
  }) {
    return ChatMessageModel(
      message: message ?? this.message,
      isUser: isUser ?? this.isUser,
      createdAt: createdAt ?? this.createdAt,
      isInterrupted: isInterrupted ?? this.isInterrupted,
    );
  }
}

class ChatStreamResponse {
  String? answer;
  String? sessionId;
  String? chatId;

  ChatStreamResponse({this.answer, this.sessionId, this.chatId});

  ChatStreamResponse.fromJson(Map<String, dynamic> json) {
    answer = json['answer']?.toString();
    sessionId = json['sessionId']?.toString();
    chatId = json['chatId']?.toString();
  }
}
