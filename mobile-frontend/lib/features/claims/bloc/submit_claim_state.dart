import 'package:equatable/equatable.dart';

class AiPredictionResult extends Equatable {
  final String category;
  final String priority;
  final double confidence;

  const AiPredictionResult({
    required this.category,
    required this.priority,
    required this.confidence,
  });

  factory AiPredictionResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return AiPredictionResult(
      category: data['category'] ?? 'AUTRE',
      priority: data['suggestedPriority'] ?? data['priority'] ?? 'MEDIUM',
      confidence: (data['confidence'] as num?)?.toDouble() ?? 0,
    );
  }

  @override
  List<Object?> get props => [category, priority, confidence];
}

abstract class SubmitClaimState extends Equatable {
  const SubmitClaimState();
  @override
  List<Object?> get props => [];
}

class SubmitClaimIdle extends SubmitClaimState {
  final AiPredictionResult? prediction;
  final bool predicting;
  final List<PickedAttachment> attachments;
  final bool uploading;
  final String? error;

  const SubmitClaimIdle({
    this.prediction,
    this.predicting = false,
    this.attachments = const [],
    this.uploading = false,
    this.error,
  });

  SubmitClaimIdle copyWith({
    AiPredictionResult? prediction,
    bool? predicting,
    List<PickedAttachment>? attachments,
    bool? uploading,
    String? error,
    bool clearError = false,
  }) {
    return SubmitClaimIdle(
      prediction: prediction ?? this.prediction,
      predicting: predicting ?? this.predicting,
      attachments: attachments ?? this.attachments,
      uploading: uploading ?? this.uploading,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [prediction, predicting, attachments, uploading, error];
}

class SubmitClaimSubmitting extends SubmitClaimState {
  const SubmitClaimSubmitting();
}

class SubmitClaimSuccess extends SubmitClaimState {
  final Map<String, dynamic> claim;
  const SubmitClaimSuccess(this.claim);
  @override
  List<Object?> get props => [claim];
}

class SubmitClaimError extends SubmitClaimState {
  final String message;
  const SubmitClaimError(this.message);
  @override
  List<Object?> get props => [message];
}

/// A file the user picked, uploaded to the backend, and got an attachment
/// record back for (filename/url/mimeType/sizeBytes) — see claims_repository.uploadAttachment.
class PickedAttachment extends Equatable {
  final String filename;
  final String url;
  final String mimeType;
  final int sizeBytes;

  const PickedAttachment({
    required this.filename,
    required this.url,
    required this.mimeType,
    required this.sizeBytes,
  });

  factory PickedAttachment.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return PickedAttachment(
      filename: data['filename'] ?? '',
      url: data['url'] ?? '',
      mimeType: data['mimeType'] ?? '',
      sizeBytes: (data['sizeBytes'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'filename': filename,
        'url': url,
        'mimeType': mimeType,
        'sizeBytes': sizeBytes,
      };

  @override
  List<Object?> get props => [filename, url, mimeType, sizeBytes];
}
