import 'package:equatable/equatable.dart';

/// Fixed, Messenger-style reaction set — mirrors backend REACTION_EMOJIS.
const kReactionEmojis = ['👍', '❤️', '😆', '😮', '😢', '😡'];

class MessageReaction extends Equatable {
  final String emoji;
  final String userId;
  final String role; // 'CLIENT' | 'STAFF'

  const MessageReaction({required this.emoji, required this.userId, required this.role});

  factory MessageReaction.fromJson(Map<String, dynamic> json) {
    return MessageReaction(
      emoji: json['emoji']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      role: json['role']?.toString() ?? 'STAFF',
    );
  }

  @override
  List<Object?> get props => [emoji, userId, role];
}

class SupportMessage extends Equatable {
  final String id;
  final String senderRole; // 'CLIENT' | 'STAFF'
  final String content;
  final DateTime createdAt;
  final DateTime? readAt;
  final String? claimId;
  final String? claimReference;
  final List<MessageReaction> reactions;

  const SupportMessage({
    required this.id,
    required this.senderRole,
    required this.content,
    required this.createdAt,
    this.readAt,
    this.claimId,
    this.claimReference,
    this.reactions = const [],
  });

  bool get isMine => senderRole == 'CLIENT';
  bool get isRead => readAt != null;

  factory SupportMessage.fromJson(Map<String, dynamic> json) {
    return SupportMessage(
      id: json['_id']?.toString() ?? '',
      senderRole: json['senderRole']?.toString() ?? 'STAFF',
      content: json['content']?.toString() ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      readAt: json['readAt'] != null ? DateTime.tryParse(json['readAt'].toString()) : null,
      claimId: json['claimId']?.toString(),
      claimReference: json['claimReference']?.toString(),
      reactions: json['reactions'] is List
          ? (json['reactions'] as List)
              .map((r) => MessageReaction.fromJson(Map<String, dynamic>.from(r as Map)))
              .toList()
          : const [],
    );
  }

  @override
  List<Object?> get props =>
      [id, senderRole, content, createdAt, readAt, claimId, claimReference, reactions];
}

abstract class MessagingState extends Equatable {
  const MessagingState();
  @override
  List<Object?> get props => [];
}

class MessagingLoading extends MessagingState {
  const MessagingLoading();
}

class MessagingError extends MessagingState {
  final String message;
  const MessagingError(this.message);
  @override
  List<Object?> get props => [message];
}

class MessagingReady extends MessagingState {
  final List<SupportMessage> messages;
  final bool sending;
  final String? error;
  final String? agentName;

  const MessagingReady({
    required this.messages,
    this.sending = false,
    this.error,
    this.agentName,
  });

  MessagingReady copyWith({
    List<SupportMessage>? messages,
    bool? sending,
    String? error,
    bool clearError = false,
    String? agentName,
  }) {
    return MessagingReady(
      messages: messages ?? this.messages,
      sending: sending ?? this.sending,
      error: clearError ? null : (error ?? this.error),
      agentName: agentName ?? this.agentName,
    );
  }

  @override
  List<Object?> get props => [messages, sending, error, agentName];
}
