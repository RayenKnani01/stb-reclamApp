import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';

class NotificationsRepository {
  final ApiClient _apiClient;

  NotificationsRepository(this._apiClient);

  /// Get all notifications for current user
  Future<List<dynamic>> getNotifications() async {
    try {
      final response = await _apiClient.get('/notifications');
      return response as List<dynamic>;
    } on DioException catch (e) {
      throw Exception(
          e.response?.data?['message'] ?? 'Erreur lors de la récupération des notifications');
    }
  }

  /// Mark a single notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      await _apiClient.patch('/notifications/$notificationId/read');
    } on DioException catch (e) {
      throw Exception(
          e.response?.data?['message'] ?? 'Erreur lors de la mise à jour');
    }
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    try {
      await _apiClient.post('/notifications/read-all');
    } on DioException catch (e) {
      throw Exception(
          e.response?.data?['message'] ?? 'Erreur lors de la mise à jour');
    }
  }

  /// Delete a single notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _apiClient.dio.delete('/notifications/$notificationId');
    } on DioException catch (e) {
      throw Exception(
          e.response?.data?['message'] ?? 'Erreur lors de la suppression');
    }
  }

  /// Delete all notifications
  Future<void> deleteAllNotifications() async {
    try {
      await _apiClient.dio.delete('/notifications');
    } on DioException catch (e) {
      throw Exception(
          e.response?.data?['message'] ?? 'Erreur lors de la suppression');
    }
  }

  /// Get unread notification count
  Future<int> getUnreadCount() async {
    try {
      final notifications = await getNotifications();
      return notifications.where((n) => n['isRead'] == false).length;
    } catch (e) {
      return 0;
    }
  }
}
