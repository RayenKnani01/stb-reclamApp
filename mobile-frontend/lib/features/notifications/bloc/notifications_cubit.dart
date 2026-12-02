import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/socket_service.dart';
import '../repositories/notifications_repository.dart';
import 'notifications_state.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  final NotificationsRepository _repo;
  final SocketService _socket;

  NotificationsCubit(this._repo, this._socket) : super(const NotificationsLoading()) {
    _socket.on('notification:new', _onNew);
    _socket.on('notification:read', _onRead);
    _socket.on('notification:read-all', _onReadAll);
    _socket.on('notification:deleted', _onDeleted);
    _socket.on('notification:deleted-all', _onDeletedAll);
  }

  void _onNew(dynamic payload) {
    final current = state;
    if (current is! NotificationsLoaded) return;
    final notification = Map<String, dynamic>.from(payload as Map);
    if (current.notifications.any((n) => n['_id'] == notification['_id'])) return;
    emit(NotificationsLoaded([notification, ...current.notifications]));
  }

  void _onRead(dynamic payload) {
    final current = state;
    if (current is! NotificationsLoaded) return;
    final id = (payload as Map)['id'];
    emit(NotificationsLoaded(
      current.notifications
          .map((n) => n['_id'] == id ? <String, dynamic>{...n, 'isRead': true} : n)
          .toList(),
    ));
  }

  void _onReadAll(dynamic _) {
    final current = state;
    if (current is! NotificationsLoaded) return;
    emit(NotificationsLoaded(
      current.notifications.map((n) => <String, dynamic>{...n, 'isRead': true}).toList(),
    ));
  }

  void _onDeleted(dynamic payload) {
    final current = state;
    if (current is! NotificationsLoaded) return;
    final id = (payload as Map)['id'];
    emit(NotificationsLoaded(current.notifications.where((n) => n['_id'] != id).toList()));
  }

  void _onDeletedAll(dynamic _) {
    final current = state;
    if (current is! NotificationsLoaded) return;
    emit(const NotificationsLoaded([]));
  }

  @override
  Future<void> close() {
    _socket.off('notification:new', _onNew);
    _socket.off('notification:read', _onRead);
    _socket.off('notification:read-all', _onReadAll);
    _socket.off('notification:deleted', _onDeleted);
    _socket.off('notification:deleted-all', _onDeletedAll);
    return super.close();
  }

  Future<void> load() async {
    emit(const NotificationsLoading());
    try {
      final notifications = await _repo.getNotifications();
      emit(NotificationsLoaded(notifications));
    } catch (e) {
      emit(NotificationsError(e.toString()));
    }
  }

  Future<void> markAsRead(String id) async {
    final current = state;
    if (current is! NotificationsLoaded) return;
    final updated = current.notifications
        .map((n) => n['_id'] == id ? <String, dynamic>{...n, 'isRead': true} : n)
        .toList();
    emit(NotificationsLoaded(updated));
    try {
      await _repo.markAsRead(id);
    } catch (_) {
      emit(current);
    }
  }

  Future<void> markAllAsRead() async {
    final current = state;
    if (current is! NotificationsLoaded) return;
    final updated = current.notifications.map((n) => <String, dynamic>{...n, 'isRead': true}).toList();
    emit(NotificationsLoaded(updated));
    try {
      await _repo.markAllAsRead();
    } catch (_) {
      emit(current);
    }
  }

  Future<void> delete(String id) async {
    final current = state;
    if (current is! NotificationsLoaded) return;
    final updated = current.notifications.where((n) => n['_id'] != id).toList();
    emit(NotificationsLoaded(updated));
    try {
      await _repo.deleteNotification(id);
    } catch (_) {
      emit(current);
    }
  }

  Future<void> deleteAll() async {
    final current = state;
    if (current is! NotificationsLoaded) return;
    emit(const NotificationsLoaded([]));
    try {
      await _repo.deleteAllNotifications();
    } catch (_) {
      emit(current);
    }
  }
}
