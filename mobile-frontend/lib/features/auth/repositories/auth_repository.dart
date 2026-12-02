import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';

class AuthRepository {
  final ApiClient _apiClient;

  AuthRepository(this._apiClient);

  /// Register a new user and get pendingId for OTP verification
  Future<Map<String, dynamic>> register({
    required String cin,
    required String numCompte,
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final response = await _apiClient.post('/auth/register', body: {
        'cin': cin,
        'numCompte': numCompte,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'password': password,
      });
      return {
        'success': true,
        'pendingId': response['pendingId'],
        'message': 'Vérifiez votre email pour activer votre compte.',
      };
    } on DioException catch (e) {
      final errorData = e.response?.data;
      throw Exception(errorData?['message'] ?? 'Erreur lors de l\'inscription');
    }
  }

  /// Login with email and password
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiClient.post('/auth/login', body: {
        'email': email,
        'password': password,
      });

      // Save tokens
      await _apiClient.saveTokens(
        response['accessToken'],
        response['refreshToken'],
      );

      return {
        'success': true,
        'user': response['user'],
      };
    } on DioException catch (e) {
      final errorData = e.response?.data;
      final message = errorData?['message'] ?? 'Erreur de connexion';
      final errorCode = errorData?['error'];
      throw AuthException(message: message, errorCode: errorCode);
    }
  }

  /// Verify OTP code after registration
  Future<Map<String, dynamic>> verifyOtp({
    required String pendingId,
    required String otp,
  }) async {
    try {
      final response = await _apiClient.post('/auth/verify-otp', body: {
        'pendingId': pendingId,
        'otp': otp,
      });
      return {
        'success': true,
        'message': response['message'] ?? 'Compte vérifié avec succès',
      };
    } on DioException catch (e) {
      final errorData = e.response?.data;
      throw Exception(errorData?['message'] ?? 'Code OTP invalide');
    }
  }

  /// Resend OTP code
  Future<String> resendOtp(String pendingId) async {
    try {
      final response = await _apiClient.post('/auth/resend-otp', body: {
        'pendingId': pendingId,
      });
      return response['message'] ?? 'Code renvoyé par email';
    } on DioException catch (e) {
      final errorData = e.response?.data;
      throw Exception(errorData?['message'] ?? 'Erreur lors du renvoi du code');
    }
  }

  /// Request a password reset code by email
  Future<String> forgotPassword(String email) async {
    try {
      final response = await _apiClient.post('/auth/forgot-password', body: {
        'email': email,
      });
      return response['message'] ?? 'Code envoyé par email';
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Erreur lors de la demande');
    }
  }

  /// Reset password using the code received by email
  Future<String> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    try {
      final response = await _apiClient.post('/auth/reset-password', body: {
        'email': email,
        'otp': otp,
        'newPassword': newPassword,
      });
      return response['message'] ?? 'Mot de passe réinitialisé';
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Code incorrect ou expiré');
    }
  }

  /// Logout user
  Future<void> logout() async {
    try {
      await _apiClient.post('/auth/logout');
      await _apiClient.clearTokens();
    } catch (e) {
      // Even if API call fails, clear local tokens
      await _apiClient.clearTokens();
    }
  }

  /// Check if user is authenticated (has valid token)
  Future<bool> isAuthenticated() async {
    try {
      final response = await _apiClient.get('/users/me');
      return response != null;
    } catch (e) {
      return false;
    }
  }

  /// Get current user profile
  Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      final response = await _apiClient.get('/users/me');
      return response;
    } on DioException catch (_) {
      throw Exception('Erreur lors de la récupération du profil');
    }
  }
}

class AuthException implements Exception {
  final String message;
  final String? errorCode;

  AuthException({required this.message, this.errorCode});

  @override
  String toString() => message;
}
