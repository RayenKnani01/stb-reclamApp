import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';

class UsersRepository {
  final ApiClient _apiClient;

  UsersRepository(this._apiClient);

  /// Get current user profile
  Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await _apiClient.get('/users/me');
      return response;
    } on DioException catch (e) {
      throw Exception(
          e.response?.data?['message'] ?? 'Erreur lors de la récupération du profil');
    }
  }

  /// Update user profile (name, phone)
  Future<Map<String, dynamic>> updateProfile({
    String? fullName,
    String? phone,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (fullName != null) body['fullName'] = fullName;
      if (phone != null) body['phone'] = phone;

      final response = await _apiClient.dio.put('/users/me', data: body);
      return response.data['data'] ?? response.data;
    } on DioException catch (e) {
      throw Exception(
          e.response?.data?['message'] ?? 'Erreur lors de la mise à jour du profil');
    }
  }

  /// Change password
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _apiClient.dio.put('/users/me/password', data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      });
    } on DioException catch (e) {
      throw Exception(
          e.response?.data?['message'] ?? 'Erreur lors du changement de mot de passe');
    }
  }

  /// Update user preferences
  Future<Map<String, dynamic>> updatePreferences({
    bool? notifPush,
    bool? notifEmail,
    bool? notifSms,
    String? language,
    bool? darkMode,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (notifPush != null) body['notifPush'] = notifPush;
      if (notifEmail != null) body['notifEmail'] = notifEmail;
      if (notifSms != null) body['notifSms'] = notifSms;
      if (language != null) body['language'] = language;
      if (darkMode != null) body['darkMode'] = darkMode;

      final response = await _apiClient.dio.put('/users/me/preferences', data: body);
      return response.data['data'] ?? response.data;
    } on DioException catch (e) {
      throw Exception(
          e.response?.data?['message'] ?? 'Erreur lors de la mise à jour des préférences');
    }
  }

  /// Register FCM token for push notifications
  Future<void> registerFcmToken(String token) async {
    try {
      await _apiClient.dio.put('/users/fcm-token', data: {
        'fcmToken': token,
      });
    } on DioException catch (e) {
      throw Exception(
          e.response?.data?['message'] ?? 'Erreur lors de l\'enregistrement du token');
    }
  }
}
