import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';

class ChatbotRepository {
  final ApiClient _apiClient;
  ChatbotRepository(this._apiClient);

  /// Send a message and get the bot reply
  Future<Map<String, dynamic>> sendMessage(String message,
      {String? sessionId}) async {
    try {
      final response = await _apiClient.post('/chatbot/message', body: {
        'message': message,
        if (sessionId != null) 'sessionId': sessionId,
      });
      if (response is Map) return Map<String, dynamic>.from(response);
      return {'reply': response?.toString() ?? ''};
    } on DioException catch (e) {
      throw Exception(
          e.response?.data?['message'] ?? 'Erreur lors de l\'envoi du message');
    }
  }

  /// Get last 50 messages for current session
  Future<List<dynamic>> getHistory() async {
    try {
      final response = await _apiClient.get('/chatbot/history');
      if (response is List) return response;
      if (response is Map) {
        final inner = response['messages'] ?? response['data'];
        if (inner is List) return inner;
      }
      return [];
    } on DioException catch (e) {
      throw Exception(
          e.response?.data?['message'] ?? 'Erreur lors du chargement');
    }
  }

  /// Clear chat session
  Future<void> clearSession() async {
    try {
      await _apiClient.dio.delete('/chatbot/session');
    } on DioException catch (_) {
      // Silently ignore
    }
  }
}
