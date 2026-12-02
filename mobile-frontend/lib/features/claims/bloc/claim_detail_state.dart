import 'package:equatable/equatable.dart';

abstract class ClaimDetailState extends Equatable {
  const ClaimDetailState();
  @override
  List<Object?> get props => [];
}

class ClaimDetailLoading extends ClaimDetailState {
  const ClaimDetailLoading();
}

class ClaimDetailLoaded extends ClaimDetailState {
  final Map<String, dynamic> claim;
  final List<dynamic> workflow;
  final bool ratingSubmitting;
  final bool ratingSubmitted;
  final bool deleting;

  const ClaimDetailLoaded({
    required this.claim,
    required this.workflow,
    this.ratingSubmitting = false,
    this.ratingSubmitted = false,
    this.deleting = false,
  });

  ClaimDetailLoaded copyWith({
    Map<String, dynamic>? claim,
    List<dynamic>? workflow,
    bool? ratingSubmitting,
    bool? ratingSubmitted,
    bool? deleting,
  }) {
    return ClaimDetailLoaded(
      claim: claim ?? this.claim,
      workflow: workflow ?? this.workflow,
      ratingSubmitting: ratingSubmitting ?? this.ratingSubmitting,
      ratingSubmitted: ratingSubmitted ?? this.ratingSubmitted,
      deleting: deleting ?? this.deleting,
    );
  }

  @override
  List<Object?> get props => [claim, workflow, ratingSubmitting, ratingSubmitted, deleting];
}

class ClaimDetailError extends ClaimDetailState {
  final String message;
  const ClaimDetailError(this.message);
  @override
  List<Object?> get props => [message];
}

/// Terminal state after a successful delete — the screen listens for this to
/// pop back and show a confirmation snackbar.
class ClaimDetailDeleted extends ClaimDetailState {
  const ClaimDetailDeleted();
}
