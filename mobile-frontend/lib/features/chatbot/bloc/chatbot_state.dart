import 'package:equatable/equatable.dart';

class ChatMessage extends Equatable {
  final String role; // 'user' | 'assistant'
  final String content;
  final DateTime timestamp;
  /// True while this assistant message is still being filled in by
  /// `chatbot:chunk` WebSocket events (i.e. Gemini's reply hasn't finished
  /// streaming yet).
  final bool streaming;

  const ChatMessage({
    required this.role,
    required this.content,
    required this.timestamp,
    this.streaming = false,
  });

  bool get isBot => role != 'user';

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      role: json['role'] ?? 'assistant',
      content: json['content'] ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [role, content, timestamp, streaming];
}

abstract class ChatbotState extends Equatable {
  const ChatbotState();
  @override
  List<Object?> get props => [];
}

class ChatbotLoading extends ChatbotState {
  const ChatbotLoading();
}

class ChatbotReady extends ChatbotState {
  final List<ChatMessage> messages;
  final bool sending;
  final String? error;

  const ChatbotReady({required this.messages, this.sending = false, this.error});

  ChatbotReady copyWith({List<ChatMessage>? messages, bool? sending, String? error, bool clearError = false}) {
    return ChatbotReady(
      messages: messages ?? this.messages,
      sending: sending ?? this.sending,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [messages, sending, error];
}
