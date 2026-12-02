import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/socket_service.dart';
import '../repositories/chatbot_repository.dart';
import 'chatbot_state.dart';

class ChatbotCubit extends Cubit<ChatbotState> {
  final ChatbotRepository _repo;
  final SocketService _socket;
  String? _sessionId;
  String _streamBuffer = '';

  ChatbotCubit(this._repo, this._socket) : super(const ChatbotLoading()) {
    _socket.on('chatbot:chunk', _onChunk);
  }

  void _onChunk(dynamic payload) {
    final current = state;
    if (current is! ChatbotReady) return;
    final chunk = (payload as Map)['chunk']?.toString() ?? '';
    if (chunk.isEmpty) return;

    _streamBuffer += chunk;
    final messages = [...current.messages];
    final last = messages.isNotEmpty ? messages.last : null;
    final streamingMsg = ChatMessage(
      role: 'assistant',
      content: _streamBuffer,
      timestamp: (last?.isBot ?? false) && last!.streaming ? last.timestamp : DateTime.now(),
      streaming: true,
    );
    if (last != null && last.isBot && last.streaming) {
      messages[messages.length - 1] = streamingMsg;
    } else {
      messages.add(streamingMsg);
    }
    emit(current.copyWith(messages: messages));
  }

  Future<void> loadHistory() async {
    emit(const ChatbotLoading());
    try {
      final history = await _repo.getHistory();
      final messages = history.map((m) => ChatMessage.fromJson(Map<String, dynamic>.from(m as Map))).toList();
      emit(ChatbotReady(
        messages: messages.isEmpty
            ? [ChatMessage(role: 'assistant', content: _welcomeText, timestamp: DateTime.now())]
            : messages,
      ));
    } catch (e) {
      emit(ChatbotReady(
        messages: [ChatMessage(role: 'assistant', content: _welcomeText, timestamp: DateTime.now())],
        error: e.toString(),
      ));
    }
  }

  static const _welcomeText = 'Bonjour ! Je suis l\'assistant STB. Comment puis-je vous aider aujourd\'hui ? 😊';

  Future<void> send(String text) async {
    final current = state;
    if (current is! ChatbotReady || text.trim().isEmpty) return;

    _streamBuffer = '';
    final userMsg = ChatMessage(role: 'user', content: text.trim(), timestamp: DateTime.now());
    emit(current.copyWith(messages: [...current.messages, userMsg], sending: true, clearError: true));

    try {
      // Triggers the reply; `chatbot:chunk` events (handled above) render it
      // incrementally as Gemini streams tokens back over the socket. This
      // response is the source of truth for the final content, in case the
      // socket dropped a chunk or wasn't connected at all.
      final response = await _repo.sendMessage(text.trim(), sessionId: _sessionId);
      _sessionId = response['sessionId']?.toString() ?? _sessionId;
      final reply = ChatMessage(
        role: 'assistant',
        content: response['reply']?.toString() ?? '...',
        timestamp: DateTime.now(),
      );
      final latest = state;
      if (latest is ChatbotReady) {
        final messages = [...latest.messages];
        final last = messages.isNotEmpty ? messages.last : null;
        if (last != null && last.isBot && last.streaming) {
          messages[messages.length - 1] = reply;
        } else {
          messages.add(reply);
        }
        emit(latest.copyWith(messages: messages, sending: false));
      }
    } catch (e) {
      final latest = state;
      if (latest is ChatbotReady) {
        emit(latest.copyWith(sending: false, error: e.toString()));
      }
    } finally {
      _streamBuffer = '';
    }
  }

  Future<void> clearSession() async {
    await _repo.clearSession();
    _sessionId = null;
    emit(ChatbotReady(
      messages: [ChatMessage(role: 'assistant', content: _welcomeText, timestamp: DateTime.now())],
    ));
  }

  @override
  Future<void> close() {
    _socket.off('chatbot:chunk', _onChunk);
    return super.close();
  }
}
