import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/di/injection.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/utils/claim_status.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../core/widgets/wizard_controls.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../bloc/submit_claim_cubit.dart';
import '../bloc/submit_claim_state.dart';

class SubmitClaimScreen extends StatelessWidget {
  const SubmitClaimScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<SubmitClaimCubit>(),
      child: const _SubmitClaimContent(),
    );
  }
}

class _SubmitClaimContent extends StatefulWidget {
  const _SubmitClaimContent();

  @override
  State<_SubmitClaimContent> createState() => _SubmitClaimContentState();
}

class _SubmitClaimContentState extends State<_SubmitClaimContent> {
  int _step = 0; // 0, 1, 2
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _onNext(BuildContext context, AppLocalizations t) {
    final cubit = context.read<SubmitClaimCubit>();
    if (_step == 0) {
      if (!(_formKey.currentState?.validate() ?? false)) return;
      cubit.predict(title: _titleCtrl.text.trim(), description: _descCtrl.text.trim());
      setState(() => _step = 1);
    } else if (_step == 1) {
      setState(() => _step = 2);
    } else {
      cubit.submit(title: _titleCtrl.text.trim(), description: _descCtrl.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocListener<SubmitClaimCubit, SubmitClaimState>(
      listener: (context, state) {
        if (state is SubmitClaimSuccess) {
          _showSuccessDialog(context, t, state.claim);
        } else if (state is SubmitClaimError) {
          AppSnackbar.show(context, state.message, type: SnackType.error);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF3F6FB),
        body: Column(
          children: [
            _buildHeader(context, t),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                child: Form(key: _formKey, child: _buildStep(t)),
              ),
            ),
            _buildBottomBar(context, t),
          ],
        ),
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────

  Widget _buildHeader(BuildContext context, AppLocalizations t) {
    return Container(
      decoration: AppGradients.header(radius: 28, shadowBlur: 16),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: AppColors.white, size: 22),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Text(
                      t.newClaimTitle,
                      style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w800, fontSize: 18),
                    ),
                  ),
                  Text(t.stepOf(_step + 1), style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
                ],
              ),
              const SizedBox(height: 16),
              WizardStepIndicator(stepLabels: [t.stepDetails, t.stepTypePriority, t.stepFiles], currentStep: _step),
              const SizedBox(height: 4),
            ],
          ),
        ),
      ),
    );
  }

  // ── Steps ──────────────────────────────────────────────────────────────────

  Widget _buildStep(AppLocalizations t) {
    Widget content;
    switch (_step) {
      case 0:
        content = _buildStep1(t);
        break;
      case 1:
        content = _buildStep2(t);
        break;
      case 2:
        content = _buildStep3(t);
        break;
      default:
        content = const SizedBox.shrink();
    }
    return FadeInUp(key: ValueKey(_step), child: content);
  }

  Widget _buildStep1(AppLocalizations t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [AppColors.lightBlue, AppColors.accent.withValues(alpha: 0.05)]),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.accent.withValues(alpha: 0.3), width: 1),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.smart_toy_rounded, color: AppColors.accent, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.aiAssistant, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary, fontSize: 13)),
                    const SizedBox(height: 3),
                    Text(t.aiAssistantDesc, style: const TextStyle(color: AppColors.gray, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _inputLabel(t.claimTitleLabel),
        const SizedBox(height: 8),
        TextFormField(
          controller: _titleCtrl,
          style: const TextStyle(fontSize: 15),
          decoration: InputDecoration(
            hintText: t.claimTitleHint,
            prefixIcon: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(color: AppColors.lightBlue, borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.title_rounded, color: AppColors.accent, size: 18),
            ),
          ),
          validator: (v) => (v == null || v.isEmpty) ? t.titleRequired : null,
        ),
        const SizedBox(height: 16),
        _inputLabel(t.claimDescLabel),
        const SizedBox(height: 8),
        TextFormField(
          controller: _descCtrl,
          maxLines: 5,
          style: const TextStyle(fontSize: 15),
          decoration: InputDecoration(hintText: t.claimDescHint, alignLabelWithHint: true),
          validator: (v) => (v == null || v.length < 20) ? t.descMinLength : null,
        ),
      ],
    );
  }

  Widget _buildStep2(AppLocalizations t) {
    return BlocBuilder<SubmitClaimCubit, SubmitClaimState>(
      builder: (context, state) {
        final prediction = state is SubmitClaimIdle ? state.prediction : null;
        final predicting = state is SubmitClaimIdle ? state.predicting : false;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.stepTypePriority, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF111827))),
            const SizedBox(height: 12),
            if (predicting)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE5E7EB), width: 1.5),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accent)),
                    const SizedBox(width: 12),
                    Text(t.aiAnalyzing, style: const TextStyle(color: AppColors.gray, fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              )
            else if (prediction != null)
              FadeInUp(
                child: Row(
                  children: [
                    Expanded(
                      child: _DetectedChip(
                        icon: claimCategoryOptions(context)
                            .firstWhere((c) => c.code == prediction.category, orElse: () => claimCategoryOptions(context).last)
                            .icon,
                        label: claimCategoryLabel(context, prediction.category),
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _DetectedChip(
                        icon: claimPriorityInfo(context, prediction.priority).icon,
                        label: claimPriorityInfo(context, prediction.priority).label,
                        color: claimPriorityInfo(context, prediction.priority).color,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.lightBlue.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.accent.withValues(alpha: 0.25), width: 1),
              ),
              child: Row(
                children: [
                  const Icon(Icons.auto_awesome_rounded, color: AppColors.accent, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      t.priorityAutoDetected,
                      style: const TextStyle(color: AppColors.gray, fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStep3(AppLocalizations t) {
    return BlocBuilder<SubmitClaimCubit, SubmitClaimState>(
      builder: (context, state) {
        final idle = state is SubmitClaimIdle ? state : const SubmitClaimIdle();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.filesTitle, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF111827))),
            const SizedBox(height: 4),
            Text(t.filesDesc, style: const TextStyle(color: AppColors.gray, fontSize: 13)),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: idle.uploading ? null : () => context.read<SubmitClaimCubit>().pickAndUploadFiles(),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 32),
                decoration: BoxDecoration(
                  color: AppColors.lightBlue.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.accent.withValues(alpha: 0.4), width: 1.5),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(color: AppColors.lightBlue, shape: BoxShape.circle),
                      child: idle.uploading
                          ? const SizedBox(
                              width: 32, height: 32, child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.accent))
                          : const Icon(Icons.cloud_upload_outlined, color: AppColors.accent, size: 32),
                    ),
                    const SizedBox(height: 12),
                    Text(idle.uploading ? t.uploading : t.tapToAddFile,
                        style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text(t.fileTypesHint, style: const TextStyle(color: AppColors.gray, fontSize: 12)),
                  ],
                ),
              ),
            ),
            if (idle.attachments.isNotEmpty) ...[
              const SizedBox(height: 16),
              for (int i = 0; i < idle.attachments.length; i++) ...[
                FadeInUp(
                  delay: Duration(milliseconds: 30 * i.clamp(0, 8)),
                  child: _FileTile(
                    name: idle.attachments[i].filename,
                    onRemove: () => context.read<SubmitClaimCubit>().removeAttachment(idle.attachments[i]),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ],
        );
      },
    );
  }

  // ── Bottom bar ─────────────────────────────────────────────────────────────

  Widget _buildBottomBar(BuildContext context, AppLocalizations t) {
    return BlocBuilder<SubmitClaimCubit, SubmitClaimState>(
      builder: (context, state) {
        final submitting = state is SubmitClaimSubmitting;
        return WizardBottomBar(
          showBack: _step > 0,
          onBack: () => setState(() => _step--),
          onNext: () => _onNext(context, t),
          nextLabel: _step == 2 ? t.submitClaimAction : t.next,
          loading: submitting,
        );
      },
    );
  }

  void _showSuccessDialog(BuildContext context, AppLocalizations t, Map<String, dynamic> claim) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(color: Color(0xFFDCFCE7), shape: BoxShape.circle),
              child: const Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A), size: 48),
            ),
            const SizedBox(height: 20),
            Text(t.claimSubmittedTitle, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              t.claimSubmittedMessage(claim['reference'] ?? ''),
              style: const TextStyle(color: AppColors.gray, fontSize: 13, height: 1.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pushReplacementNamed(context, AppRoutes.claimDetail, arguments: claim['_id']);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(t.viewMyClaim, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _inputLabel(String text) =>
      Text(text, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF111827)));
}

// ── File tile ─────────────────────────────────────────────────────────────────

class _FileTile extends StatelessWidget {
  const _FileTile({required this.name, required this.onRemove});
  final String name;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: AppColors.lightBlue, borderRadius: BorderRadius.circular(6)),
            child: const Icon(Icons.insert_drive_file_rounded, color: AppColors.accent, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13), overflow: TextOverflow.ellipsis)),
          GestureDetector(onTap: onRemove, child: const Icon(Icons.close_rounded, color: AppColors.gray, size: 18)),
        ],
      ),
    );
  }
}

// ── AI-detected category/priority chip (read-only) ──────────────────────────

class _DetectedChip extends StatelessWidget {
  const _DetectedChip({required this.icon, required this.label, required this.color});
  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: color),
          ),
        ],
      ),
    );
  }
}
