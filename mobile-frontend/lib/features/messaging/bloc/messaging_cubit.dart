import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/socket_service.dart';
import '../repositories/messaging_repository.dart';
import 'messaging_state.dart';

class MessagingCubit extends Cubit<MessagingState> {
  final MessagingRepository _repo;
  final SocketService _socket;

  MessagingCubit(this._repo, this._socket) : super(const MessagingLoading()) {
    _socket.on('messaging:new', _onNew);
    _socket.on('messaging:read', _onRead);
    _socket.on('messaging:reaction', _onNew);
  }

  void _applyConversation(Map<String, dynamic> conversation, {bool sending = false}) {
    final rawMessages = (conversation['messages'] as List?) ?? [];
    final messages = rawMessages
        .map((m) => SupportMessage.fromJson(Map<String, dynamic>.from(m as Map)))
        .toList();
    final agent = conversation['assignedAgentId'];
    final agentName = agent is Map ? agent['fullName']?.toString() : null;
    emit(MessagingReady(messages: messages, sending: sending, agentName: agentName));
  }

  void _onNew(dynamic payload) {
    final conversation = (payload as Map)['conversation'];
    if (conversation is Map) {
      _applyConversation(Map<String, dynamic>.from(conversation));
    }
  }

  void _onRead(dynamic _) {
    // A lightweight refetch keeps read-receipt ticks accurate without
    // needing to reconcile partial state locally.
    loadConversation(silent: true);
  }

  Future<void> loadConversation({bool silent = false}) async {
    if (!silent) emit(const MessagingLoading());
    try {
      final conversation = await _repo.getConversation();
      _applyConversation(conversation);
    } catch (e) {
      if (!silent) emit(MessagingError(e.toString()));
    }
  }

  Future<void> send(String text) async {
    final current = state;
    if (current is! MessagingReady || text.trim().isEmpty) return;

    emit(current.copyWith(sending: true, clearError: true));
    try {
      final conversation = await _repo.sendMessage(text.trim());
      _applyConversation(conversation);
    } catch (e) {
      emit(current.copyWith(sending: false, error: e.toString()));
    }
  }

  Future<void> react(String messageId, String emoji) async {
    if (state is! MessagingReady) return;
    try {
      final conversation = await _repo.react(messageId, emoji);
      _applyConversation(conversation);
    } catch (_) {
      // Reactions are a nice-to-have; fail silently rather than disrupt the thread.
    }
  }

  @override
  Future<void> close() {
    _socket.off('messaging:new', _onNew);
    _socket.off('messaging:read', _onRead);
    _socket.off('messaging:reaction', _onNew);
    return super.close();
  }
}
