import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/di/injection.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../core/widgets/section_title.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/repositories/auth_repository.dart';
import '../bloc/profile_cubit.dart';
import '../bloc/profile_state.dart';

/// "Paramètres" — the single settings hub: profile identity, security,
/// notification preferences, language, and sign-out. Previously split as a
/// bare "Mon compte" screen; merged per product request so every app-level
/// setting lives in one place.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ProfileCubit>()..load(),
      child: const _ProfileContent(),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  const _ProfileContent();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocConsumer<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state is ProfileLoaded) {
          if (state.message != null) {
            AppSnackbar.show(context, _messageFor(t, state.message!), type: SnackType.success);
          }
          if (state.error != null) AppSnackbar.show(context, state.error!, type: SnackType.error);
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xFFF3F6FB),
          body: Column(
            children: [
              _ProfileHeader(profile: state is ProfileLoaded ? state.profile : null),
              Expanded(
                child: state is ProfileLoading
                    ? ListView(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                        children: const [
                          SkeletonBox(height: 180),
                          SizedBox(height: 24),
                          SkeletonBox(height: 160),
                          SizedBox(height: 24),
                          SkeletonBox(height: 140),
                        ],
                      )
                    : state is ProfileError
                        ? ErrorStateView(message: state.message, onRetry: () => context.read<ProfileCubit>().load())
                        : _ProfileBody(state: state as ProfileLoaded),
              ),
            ],
          ),
          bottomNavigationBar: const AppBottomNav(currentIndex: 3),
        );
      },
    );
  }

  String _messageFor(AppLocalizations t, ProfileMessage m) {
    switch (m) {
      case ProfileMessage.profileUpdated:
        return t.profileUpdatedMessage;
      case ProfileMessage.passwordChanged:
        return t.passwordChangedMessage;
      case ProfileMessage.preferencesSaved:
        return t.preferencesSavedMessage;
      case ProfileMessage.languageUpdated:
        return t.languageUpdatedMessage;
    }
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.profile});
  final Map<String, dynamic>? profile;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final fullName = profile?['fullName'] ?? '...';
    final initials = _initials(fullName);

    return Container(
      decoration: AppGradients.header(radius: 28, shadowBlur: 16),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, color: AppColors.white, size: 24),
                    onPressed: () => Navigator.canPop(context)
                        ? Navigator.pop(context)
                        : Navigator.pushReplacementNamed(context, AppRoutes.home),
                  ),
                  Expanded(
                    child: Text(t.settingsTitle, style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w800, fontSize: 20)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.95),
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 12, offset: const Offset(0, 4))],
                      ),
                      alignment: Alignment.center,
                      child: Text(initials, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900, fontSize: 26)),
                    ),
                    const SizedBox(height: 12),
                    Text(fullName, style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w800, fontSize: 18)),
                    const SizedBox(height: 2),
                    Text(profile?['email'] ?? '', style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    if (parts.isNotEmpty && parts[0].isNotEmpty) return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
    return 'U';
  }
}

class _ProfileBody extends StatefulWidget {
  const _ProfileBody({required this.state});
  final ProfileLoaded state;

  @override
  State<_ProfileBody> createState() => _ProfileBodyState();
}

class _ProfileBodyState extends State<_ProfileBody> {
  late final _fullNameCtrl = TextEditingController(text: widget.state.profile['fullName'] ?? '');
  late final _phoneCtrl = TextEditingController(text: widget.state.profile['phone'] ?? '');
  final _currentPasswordCtrl = TextEditingController();
  final _newPasswordCtrl = TextEditingController();
  bool _obscureCurrent = true;
  bool _obscureNew = true;

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _phoneCtrl.dispose();
    _currentPasswordCtrl.dispose();
    _newPasswordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final profile = widget.state.profile;
    final preferences = (profile['preferences'] as Map?) ?? {};
    final currentLanguage = preferences['language'] as String? ?? Localizations.localeOf(context).languageCode;
    final saving = widget.state.saving;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
      children: [
        FadeInUp(child: SectionTitle(t.personalInfo)),
        const SizedBox(height: 12),
        FadeInUp(
          child: AppCard(
            child: Column(
              children: [
                TextField(
                  controller: _fullNameCtrl,
                  decoration: InputDecoration(labelText: t.fullName, prefixIcon: const Icon(Icons.person_outline_rounded)),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(labelText: t.phoneLabel, prefixIcon: const Icon(Icons.phone_outlined)),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: saving
                        ? null
                        : () => context.read<ProfileCubit>().updateProfile(
                              fullName: _fullNameCtrl.text.trim(),
                              phone: _phoneCtrl.text.trim(),
                            ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(t.save, style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        FadeInUp(delay: const Duration(milliseconds: 40), child: SectionTitle(t.security)),
        const SizedBox(height: 12),
        FadeInUp(
          delay: const Duration(milliseconds: 40),
          child: AppCard(
            child: Column(
              children: [
                TextField(
                  controller: _currentPasswordCtrl,
                  obscureText: _obscureCurrent,
                  decoration: InputDecoration(
                    labelText: t.currentPassword,
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(_obscureCurrent ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                      onPressed: () => setState(() => _obscureCurrent = !_obscureCurrent),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _newPasswordCtrl,
                  obscureText: _obscureNew,
                  decoration: InputDecoration(
                    labelText: t.newPasswordLabel,
                    prefixIcon: const Icon(Icons.lock_reset_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(_obscureNew ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                      onPressed: () => setState(() => _obscureNew = !_obscureNew),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: saving || _currentPasswordCtrl.text.isEmpty || _newPasswordCtrl.text.length < 8
                        ? null
                        : () {
                            context.read<ProfileCubit>().changePassword(
                                  currentPassword: _currentPasswordCtrl.text,
                                  newPassword: _newPasswordCtrl.text,
                                );
                            _currentPasswordCtrl.clear();
                            _newPasswordCtrl.clear();
                          },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(t.changePasswordButton, style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        FadeInUp(delay: const Duration(milliseconds: 80), child: SectionTitle(t.notificationPrefs)),
        const SizedBox(height: 12),
        FadeInUp(
          delay: const Duration(milliseconds: 80),
          child: AppCard(
            child: Column(
              children: [
                _PreferenceSwitch(
                  icon: Icons.notifications_active_outlined,
                  label: t.pushNotifications,
                  value: preferences['notifPush'] ?? true,
                  onChanged: (v) => context.read<ProfileCubit>().updatePreferences(notifPush: v),
                ),
                const Divider(height: 24, color: Color(0xFFF0F0F0)),
                _PreferenceSwitch(
                  icon: Icons.email_outlined,
                  label: t.emailNotifications,
                  value: preferences['notifEmail'] ?? true,
                  onChanged: (v) => context.read<ProfileCubit>().updatePreferences(notifEmail: v),
                ),
                const Divider(height: 24, color: Color(0xFFF0F0F0)),
                _PreferenceSwitch(
                  icon: Icons.sms_outlined,
                  label: t.smsNotifications,
                  value: preferences['notifSms'] ?? false,
                  onChanged: (v) => context.read<ProfileCubit>().updatePreferences(notifSms: v),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        FadeInUp(delay: const Duration(milliseconds: 120), child: SectionTitle(t.languageSection)),
        const SizedBox(height: 12),
        FadeInUp(
          delay: const Duration(milliseconds: 120),
          child: AppCard(
            child: Column(
              children: [
                _LanguageOption(
                  flag: '🇫🇷',
                  label: t.languageFrench,
                  selected: currentLanguage == 'fr',
                  onTap: saving ? null : () => context.read<ProfileCubit>().updateLanguage('fr'),
                ),
                const Divider(height: 24, color: Color(0xFFF0F0F0)),
                _LanguageOption(
                  flag: '🇬🇧',
                  label: t.languageEnglish,
                  selected: currentLanguage == 'en',
                  onTap: saving ? null : () => context.read<ProfileCubit>().updateLanguage('en'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        FadeInUp(
          delay: const Duration(milliseconds: 160),
          child: SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _confirmLogout(context, t),
              icon: const Icon(Icons.logout_rounded),
              label: Text(t.logout, style: const TextStyle(fontWeight: FontWeight.w700)),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFDC3545),
                side: const BorderSide(color: Color(0xFFDC3545), width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _confirmLogout(BuildContext context, AppLocalizations t) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(t.logoutConfirmTitle, style: const TextStyle(fontWeight: FontWeight.w800)),
        content: Text(t.logoutConfirmMessage, style: const TextStyle(color: AppColors.gray)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(t.cancel, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await getIt<AuthRepository>().logout();
              if (context.mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
              }
            },
            child: Text(t.logout, style: const TextStyle(color: Color(0xFFDC3545), fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class _PreferenceSwitch extends StatelessWidget {
  const _PreferenceSwitch({required this.icon, required this.label, required this.value, required this.onChanged});
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: AppColors.lightBlue, borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: AppColors.accent, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.dark))),
        Switch(value: value, activeThumbColor: AppColors.primary, onChanged: onChanged),
      ],
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({required this.flag, required this.label, required this.selected, required this.onTap});
  final String flag;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Row(
          children: [
            Text(flag, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 14),
            Expanded(child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.dark))),
            if (selected) const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 20),
          ],
        ),
      ),
    );
  }
}
