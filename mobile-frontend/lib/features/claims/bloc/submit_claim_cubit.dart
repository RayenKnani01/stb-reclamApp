import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../repositories/claims_repository.dart';
import 'submit_claim_state.dart';

class SubmitClaimCubit extends Cubit<SubmitClaimState> {
  final ClaimsRepository _repo;

  SubmitClaimCubit(this._repo) : super(const SubmitClaimIdle());

  Future<void> predict({required String title, required String description}) async {
    final current = state;
    if (current is! SubmitClaimIdle) return;
    emit(current.copyWith(predicting: true, clearError: true));
    try {
      final result = await _repo.predictClaim(title: title, description: description);
      emit((state as SubmitClaimIdle).copyWith(
        prediction: AiPredictionResult.fromJson(result),
        predicting: false,
      ));
    } catch (_) {
      // Prediction is a nice-to-have; fail silently and let the user pick manually.
      if (state is SubmitClaimIdle) {
        emit((state as SubmitClaimIdle).copyWith(predicting: false));
      }
    }
  }

  Future<void> pickAndUploadFiles() async {
    final current = state;
    if (current is! SubmitClaimIdle) return;

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      allowMultiple: true,
      withData: false,
    );
    if (result == null || result.files.isEmpty) return;

    emit(current.copyWith(uploading: true, clearError: true));
    final uploaded = <PickedAttachment>[...current.attachments];
    try {
      for (final file in result.files) {
        if (file.path == null) continue;
        if (file.size > 10 * 1024 * 1024) {
          throw Exception('${file.name} dépasse la taille maximale de 10 Mo');
        }
        final response = await _repo.uploadAttachment(
          filePath: file.path!,
          filename: file.name,
        );
        uploaded.add(PickedAttachment.fromJson(response));
      }
      emit((state as SubmitClaimIdle).copyWith(attachments: uploaded, uploading: false));
    } catch (e) {
      emit((state as SubmitClaimIdle).copyWith(
        attachments: uploaded,
        uploading: false,
        error: e.toString(),
      ));
    }
  }

  void removeAttachment(PickedAttachment attachment) {
    final current = state;
    if (current is! SubmitClaimIdle) return;
    emit(current.copyWith(
      attachments: current.attachments.where((a) => a != attachment).toList(),
    ));
  }

  Future<void> submit({
    required String title,
    required String description,
  }) async {
    final current = state;
    if (current is! SubmitClaimIdle) return;

    emit(const SubmitClaimSubmitting());
    try {
      final claim = await _repo.createClaim(
        title: title,
        description: description,
        attachments: current.attachments.map((a) => a.toJson()).toList(),
      );
      emit(SubmitClaimSuccess(claim));
    } catch (e) {
      emit(SubmitClaimError(e.toString()));
    }
  }
}
