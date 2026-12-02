import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';

class MessagingRepository {
  final ApiClient _apiClient;
  MessagingRepository(this._apiClient);

  /// Fetch (or lazily create) the client's single support conversation.
  Future<Map<String, dynamic>> getConversation() async {
    try {
      final response = await _apiClient.get('/messaging/conversation');
      return Map<String, dynamic>.from(response as Map);
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Erreur lors du chargement de la conversation');
    }
  }

  Future<Map<String, dynamic>> sendMessage(String content) async {
    try {
      final response = await _apiClient.post('/messaging/conversation/messages', body: {
        'content': content,
      });
      return Map<String, dynamic>.from(response as Map);
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Erreur lors de l\'envoi du message');
    }
  }

  /// Toggles the current user's reaction on a message: same emoji again removes it.
  Future<Map<String, dynamic>> react(String messageId, String emoji) async {
    try {
      final response = await _apiClient.post('/messaging/conversation/messages/$messageId/react', body: {
        'emoji': emoji,
      });
      return Map<String, dynamic>.from(response as Map);
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Erreur lors de la réaction');
    }
  }
}
