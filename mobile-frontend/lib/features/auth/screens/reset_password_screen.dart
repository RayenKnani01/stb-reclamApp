import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/di/injection.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final email = args?['email'] as String? ?? '';

    return BlocProvider(
      create: (_) => getIt<AuthBloc>(),
      child: _ResetPasswordContent(email: email),
    );
  }
}

class _ResetPasswordContent extends StatefulWidget {
  const _ResetPasswordContent({required this.email});
  final String email;

  @override
  State<_ResetPasswordContent> createState() => _ResetPasswordContentState();
}

class _ResetPasswordContentState extends State<_ResetPasswordContent> {
  final _formKey = GlobalKey<FormState>();
  final _otpCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _otpCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(ResetPasswordRequested(
          email: widget.email,
          otp: _otpCtrl.text.trim(),
          newPassword: _passwordCtrl.text,
        ));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthPasswordResetSuccess) {
          AppSnackbar.show(context, state.message, type: SnackType.success);
          Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
        } else if (state is AuthError) {
          AppSnackbar.show(context, state.message, type: SnackType.error);
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            Container(
              height: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: AppGradients.headerColors,
                  stops: AppGradients.headerStops,
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 24),
                        ),
                        Expanded(
                          child: Text(
                            t.newPasswordTitle,
                            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                      child: Container(
                        width: double.infinity,
                        color: AppColors.white,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(28, 40, 28, 28),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                FadeInUp(
                                  child: Text(
                                    t.codeSentToEmail(widget.email),
                                    style: const TextStyle(color: AppColors.gray, fontSize: 14),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                FadeInUp(
                                  delay: const Duration(milliseconds: 40),
                                  child: TextFormField(
                                    controller: _otpCtrl,
                                    keyboardType: TextInputType.number,
                                    maxLength: 6,
                                    decoration: InputDecoration(
                                      labelText: t.codeReceivedLabel,
                                      counterText: '',
                                    ),
                                    validator: (v) =>
                                        (v == null || v.length != 6) ? t.code6DigitsRequired : null,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                FadeInUp(
                                  delay: const Duration(milliseconds: 80),
                                  child: TextFormField(
                                    controller: _passwordCtrl,
                                    obscureText: _obscure,
                                    decoration: InputDecoration(
                                      labelText: t.newPasswordLabel,
                                      suffixIcon: IconButton(
                                        icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                                        onPressed: () => setState(() => _obscure = !_obscure),
                                      ),
                                    ),
                                    validator: (v) {
                                      if (v == null || v.length < 8) return t.passwordMinLength;
                                      if (!RegExp(r'(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9])').hasMatch(v)) {
                                        return t.passwordComplexity;
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(height: 12),
                                FadeInUp(
                                  delay: const Duration(milliseconds: 120),
                                  child: TextFormField(
                                    controller: _confirmCtrl,
                                    obscureText: _obscure,
                                    decoration: InputDecoration(labelText: t.confirmPasswordLabel),
                                    validator: (v) =>
                                        v != _passwordCtrl.text ? t.passwordMismatch : null,
                                  ),
                                ),
                                const SizedBox(height: 28),
                                FadeInUp(
                                  delay: const Duration(milliseconds: 160),
                                  child: BlocBuilder<AuthBloc, AuthState>(
                                    builder: (context, state) {
                                      final isLoading = state is AuthLoading;
                                      return Container(
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          gradient: AppGradients.primaryButton,
                                          borderRadius: BorderRadius.circular(16),
                                          boxShadow: AppGradients.buttonShadow(),
                                        ),
                                        child: ElevatedButton(
                                          onPressed: isLoading ? null : () => _submit(context),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.transparent,
                                            foregroundColor: AppColors.white,
                                            minimumSize: const Size.fromHeight(56),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                            elevation: 0,
                                            shadowColor: Colors.transparent,
                                          ),
                                          child: isLoading
                                              ? const SizedBox(
                                                  height: 24,
                                                  width: 24,
                                                  child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                                                )
                                              : Text(
                                                  t.resetButton,
                                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                                                ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
