import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/locale/locale_controller.dart';
import '../repositories/users_repository.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final UsersRepository _repo;
  final LocaleController _locale;

  ProfileCubit(this._repo, this._locale) : super(const ProfileLoading());

  Future<void> load() async {
    emit(const ProfileLoading());
    try {
      final profile = await _repo.getProfile();
      emit(ProfileLoaded(profile: profile));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> updateProfile({String? fullName, String? phone}) async {
    final current = state;
    if (current is! ProfileLoaded) return;
    emit(current.copyWith(saving: true, clearFeedback: true));
    try {
      final updated = await _repo.updateProfile(fullName: fullName, phone: phone);
      emit(ProfileLoaded(profile: updated, message: ProfileMessage.profileUpdated));
    } catch (e) {
      emit(current.copyWith(saving: false, error: e.toString()));
    }
  }

  Future<void> changePassword({required String currentPassword, required String newPassword}) async {
    final current = state;
    if (current is! ProfileLoaded) return;
    emit(current.copyWith(saving: true, clearFeedback: true));
    try {
      await _repo.changePassword(currentPassword: currentPassword, newPassword: newPassword);
      emit(current.copyWith(saving: false, message: ProfileMessage.passwordChanged));
    } catch (e) {
      emit(current.copyWith(saving: false, error: e.toString()));
    }
  }

  Future<void> updatePreferences({
    bool? notifPush,
    bool? notifEmail,
    bool? notifSms,
  }) async {
    final current = state;
    if (current is! ProfileLoaded) return;
    emit(current.copyWith(saving: true, clearFeedback: true));
    try {
      final updated = await _repo.updatePreferences(
        notifPush: notifPush,
        notifEmail: notifEmail,
        notifSms: notifSms,
      );
      emit(ProfileLoaded(profile: updated, message: ProfileMessage.preferencesSaved));
    } catch (e) {
      emit(current.copyWith(saving: false, error: e.toString()));
    }
  }

  /// Updates the app's live UI language and mirrors the choice to the
  /// backend so it follows the user across devices.
  Future<void> updateLanguage(String languageCode) async {
    final current = state;
    if (current is! ProfileLoaded) return;
    emit(current.copyWith(saving: true, clearFeedback: true));
    try {
      final updated = await _repo.updatePreferences(language: languageCode);
      await _locale.setLocale(languageCode);
      emit(ProfileLoaded(profile: updated, message: ProfileMessage.languageUpdated));
    } catch (e) {
      emit(current.copyWith(saving: false, error: e.toString()));
    }
  }
}
