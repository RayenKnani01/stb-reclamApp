import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/socket_service.dart';
import '../repositories/claims_repository.dart';
import 'claim_detail_state.dart';

class ClaimDetailCubit extends Cubit<ClaimDetailState> {
  final ClaimsRepository _repo;
  final SocketService _socket;
  String? _claimId;

  ClaimDetailCubit(this._repo, this._socket) : super(const ClaimDetailLoading()) {
    _socket.on('claim:updated', _onUpdated);
    _socket.on('claim:workflow', _onWorkflow);
    _socket.on('claim:deleted', _onDeleted);
  }

  void _onUpdated(dynamic payload) {
    final current = state;
    if (current is! ClaimDetailLoaded || _claimId == null) return;
    final claim = Map<String, dynamic>.from(payload as Map);
    if (claim['_id'] != _claimId) return;
    emit(current.copyWith(claim: claim));
  }

  void _onWorkflow(dynamic payload) {
    final current = state;
    if (current is! ClaimDetailLoaded || _claimId == null) return;
    final event = Map<String, dynamic>.from(payload as Map);
    if (event['claimId'] != _claimId) return;
    emit(current.copyWith(workflow: [...current.workflow, event]));
  }

  // Covers the claim being deleted from another screen/device while this one
  // is open (e.g. swiped away in the list screen in a split-screen setup).
  void _onDeleted(dynamic payload) {
    if (state is! ClaimDetailLoaded || _claimId == null) return;
    final id = (payload as Map)['id'];
    if (id != _claimId) return;
    emit(const ClaimDetailDeleted());
  }

  @override
  Future<void> close() {
    _socket.off('claim:updated', _onUpdated);
    _socket.off('claim:workflow', _onWorkflow);
    _socket.off('claim:deleted', _onDeleted);
    return super.close();
  }

  Future<void> load(String claimId) async {
    _claimId = claimId;
    emit(const ClaimDetailLoading());
    try {
      final results = await Future.wait([
        _repo.getClaimById(claimId),
        _repo.getWorkflowHistory(claimId),
      ]);
      emit(ClaimDetailLoaded(
        claim: results[0] as Map<String, dynamic>,
        workflow: results[1] as List<dynamic>,
      ));
    } catch (e) {
      emit(ClaimDetailError(e.toString()));
    }
  }

  Future<void> refresh() async {
    if (_claimId != null) await load(_claimId!);
  }

  Future<void> submitRating(int rating, {String? comment}) async {
    final current = state;
    if (current is! ClaimDetailLoaded || _claimId == null) return;

    emit(current.copyWith(ratingSubmitting: true));
    try {
      final updated = await _repo.rateClaim(
        claimId: _claimId!,
        rating: rating,
        comment: comment,
      );
      emit(current.copyWith(
        claim: updated,
        ratingSubmitting: false,
        ratingSubmitted: true,
      ));
    } catch (e) {
      emit(current.copyWith(ratingSubmitting: false));
      rethrow;
    }
  }

  Future<void> deleteClaim() async {
    final current = state;
    if (current is! ClaimDetailLoaded || _claimId == null) return;

    emit(current.copyWith(deleting: true));
    try {
      await _repo.deleteClaim(_claimId!);
      emit(const ClaimDetailDeleted());
    } catch (e) {
      emit(current.copyWith(deleting: false));
      rethrow;
    }
  }
}
