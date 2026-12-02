import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';

class ClaimsRepository {
  final ApiClient _apiClient;

  ClaimsRepository(this._apiClient);

  /// Get claims list with pagination and filters
  Future<Map<String, dynamic>> getClaims({
    int page = 1,
    int limit = 20,
    String? status,
    String? category,
    String? search,
    String sortBy = 'createdAt',
    String sortOrder = 'desc',
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
        'sortBy': sortBy,
        'sortOrder': sortOrder,
      };
      if (status != null) queryParams['status'] = status;
      if (category != null) queryParams['category'] = category;
      if (search != null && search.isNotEmpty) queryParams['search'] = search;

      // The backend list() returns {data: items, meta} which the transform interceptor
      // wraps as {success, data: items, meta}. ApiClient._unwrap() returns the whole
      // backend payload when it already has 'data' in it, so we get {data:[], meta:{}} back.
      // But if the transform interceptor lifted 'meta' to the top level, _unwrap returns
      // only the inner 'data' field (the items array). We handle both cases here.
      final response = await _apiClient.get('/claims', query: queryParams);
      if (response is List) {
        // _unwrap returned the items array directly
        return {'items': response, 'meta': <String, dynamic>{}};
      } else if (response is Map) {
        return {
          'items': response['data'] ?? response['items'] ?? [],
          'meta': (response['meta'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{},
        };
      }
      return {'items': [], 'meta': <String, dynamic>{}};
    } on DioException catch (e) {
      throw Exception(
          e.response?.data?['message'] ?? 'Erreur lors de la récupération des réclamations');
    }
  }

  /// Get claim by ID
  Future<Map<String, dynamic>> getClaimById(String id) async {
    try {
      final response = await _apiClient.get('/claims/$id');
      return response;
    } on DioException catch (e) {
      throw Exception(
          e.response?.data?['message'] ?? 'Réclamation introuvable');
    }
  }

  /// Create new claim — category and priority are always AI-determined server-side.
  Future<Map<String, dynamic>> createClaim({
    required String title,
    required String description,
    String? subCategory,
    List<Map<String, dynamic>>? attachments,
  }) async {
    try {
      final response = await _apiClient.post('/claims', body: {
        'title': title,
        'description': description,
        if (subCategory != null) 'subCategory': subCategory,
        if (attachments != null) 'attachments': attachments,
      });
      return response;
    } on DioException catch (e) {
      throw Exception(
          e.response?.data?['message'] ?? 'Erreur lors de la création de la réclamation');
    }
  }

  /// Upload a claim attachment (image or document); returns
  /// {filename, url, mimeType, sizeBytes} to attach to createClaim().
  Future<Map<String, dynamic>> uploadAttachment({
    required String filePath,
    required String filename,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath, filename: filename),
      });
      final response = await _apiClient.dio.post('/claims/upload', data: formData);
      final data = response.data;
      return (data is Map && data['success'] == true) ? data['data'] : data;
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Erreur lors de l\'envoi du fichier');
    }
  }

  /// Predict claim category using AI
  Future<Map<String, dynamic>> predictClaim({
    required String title,
    required String description,
  }) async {
    try {
      final response = await _apiClient.post('/claims/predict', body: {
        'title': title,
        'description': description,
      });
      return response;
    } on DioException catch (e) {
      throw Exception(
          e.response?.data?['message'] ?? 'Erreur lors de la prédiction');
    }
  }

  /// Rate a resolved claim
  Future<Map<String, dynamic>> rateClaim({
    required String claimId,
    required int rating,
    String? comment,
  }) async {
    try {
      final response = await _apiClient.patch('/claims/$claimId/rate', body: {
        'rating': rating,
        if (comment != null) 'comment': comment,
      });
      return response;
    } on DioException catch (e) {
      throw Exception(
          e.response?.data?['message'] ?? 'Erreur lors de l\'évaluation');
    }
  }

  /// Get workflow history for a claim
  Future<List<dynamic>> getWorkflowHistory(String claimId) async {
    try {
      final response = await _apiClient.get('/claims/$claimId/workflow');
      return response as List<dynamic>;
    } on DioException catch (e) {
      throw Exception(
          e.response?.data?['message'] ?? 'Erreur lors de la récupération de l\'historique');
    }
  }

  /// Update a pending claim. Category and priority are never sent — the backend
  /// always re-detects them via AI from the (possibly updated) title/description.
  Future<Map<String, dynamic>> updateClaim({
    required String claimId,
    String? title,
    String? description,
    String? subCategory,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (title != null) body['title'] = title;
      if (description != null) body['description'] = description;
      if (subCategory != null) body['subCategory'] = subCategory;

      final response = await _apiClient.put('/claims/$claimId', body: body);
      return response;
    } on DioException catch (e) {
      throw Exception(
          e.response?.data?['message'] ?? 'Erreur lors de la mise à jour');
    }
  }

  /// Delete a pending claim
  Future<void> deleteClaim(String claimId) async {
    try {
      await _apiClient.dio.delete('/claims/$claimId');
    } on DioException catch (e) {
      throw Exception(
          e.response?.data?['message'] ?? 'Erreur lors de la suppression');
    }
  }

  /// Get claims statistics (for dashboard)
  Future<Map<String, dynamic>> getClaimsStats() async {
    try {
      // Get all user claims and compute stats locally
      final response = await getClaims(limit: 100);
      final claims = response['items'] as List;

      final stats = {
        'total': claims.length,
        'pending': claims.where((c) => c['status'] == 'SOUMISE' || c['status'] == 'EN_ATTENTE').length,
        'inProgress': claims.where((c) => c['status'] == 'EN_COURS').length,
        'resolved': claims.where((c) => c['status'] == 'RESOLUE').length,
        'closed': claims.where((c) => c['status'] == 'CLOTUREE').length,
        'rejected': claims.where((c) => c['status'] == 'REJETEE').length,
      };

      return stats;
    } catch (e) {
      return {
        'total': 0,
        'pending': 0,
        'inProgress': 0,
        'resolved': 0,
        'closed': 0,
        'rejected': 0,
      };
    }
  }
}
