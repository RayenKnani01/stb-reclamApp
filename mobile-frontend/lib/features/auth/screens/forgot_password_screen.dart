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

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthBloc>(),
      child: const _ForgotPasswordContent(),
    );
  }
}

class _ForgotPasswordContent extends StatefulWidget {
  const _ForgotPasswordContent();

  @override
  State<_ForgotPasswordContent> createState() => _ForgotPasswordContentState();
}

class _ForgotPasswordContentState extends State<_ForgotPasswordContent> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(ForgotPasswordRequested(_emailCtrl.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthForgotPasswordSent) {
          AppSnackbar.show(context, state.message, type: SnackType.success);
          Navigator.of(context).pushReplacementNamed(
            AppRoutes.resetPassword,
            arguments: {'email': state.email},
          );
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
                            t.forgotPasswordTitle,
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
                                  child: Container(
                                    width: 88,
                                    height: 88,
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(colors: [AppColors.accent, Color(0xFF0099FF)]),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.lock_reset_rounded, size: 44, color: Colors.white),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                FadeInUp(
                                  delay: const Duration(milliseconds: 40),
                                  child: Text(
                                    t.resetPasswordHeading,
                                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.dark),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                FadeInUp(
                                  delay: const Duration(milliseconds: 40),
                                  child: Text(
                                    t.resetPasswordDesc,
                                    style: const TextStyle(color: AppColors.gray, fontSize: 14, height: 1.4),
                                  ),
                                ),
                                const SizedBox(height: 28),
                                FadeInUp(
                                  delay: const Duration(milliseconds: 80),
                                  child: TextFormField(
                                    controller: _emailCtrl,
                                    keyboardType: TextInputType.emailAddress,
                                    decoration: InputDecoration(
                                      labelText: t.email,
                                      prefixIcon: Container(
                                        margin: const EdgeInsets.all(12),
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: AppColors.lightBlue,
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: const Icon(Icons.alternate_email, color: AppColors.accent, size: 18),
                                      ),
                                    ),
                                    validator: (v) {
                                      if (v == null || v.isEmpty) return t.emailRequired;
                                      if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v)) return t.emailInvalid;
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(height: 28),
                                FadeInUp(
                                  delay: const Duration(milliseconds: 120),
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
                                                  t.sendCode,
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
