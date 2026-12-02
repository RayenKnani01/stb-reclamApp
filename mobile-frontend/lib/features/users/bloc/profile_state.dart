import 'package:equatable/equatable.dart';

/// UI-agnostic markers for "what just succeeded" — the screen maps these to
/// localized text rather than the cubit holding literal strings, since the
/// cubit has no BuildContext to localize with.
enum ProfileMessage { profileUpdated, passwordChanged, preferencesSaved, languageUpdated }

abstract class ProfileState extends Equatable {
  const ProfileState();
  @override
  List<Object?> get props => [];
}

class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

class ProfileLoaded extends ProfileState {
  final Map<String, dynamic> profile;
  final bool saving;
  final ProfileMessage? message;
  final String? error;

  const ProfileLoaded({required this.profile, this.saving = false, this.message, this.error});

  ProfileLoaded copyWith({
    Map<String, dynamic>? profile,
    bool? saving,
    ProfileMessage? message,
    String? error,
    bool clearFeedback = false,
  }) {
    return ProfileLoaded(
      profile: profile ?? this.profile,
      saving: saving ?? this.saving,
      message: clearFeedback ? null : (message ?? this.message),
      error: clearFeedback ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [profile, saving, message, error];
}

class ProfileError extends ProfileState {
  final String message;
  const ProfileError(this.message);
  @override
  List<Object?> get props => [message];
}
