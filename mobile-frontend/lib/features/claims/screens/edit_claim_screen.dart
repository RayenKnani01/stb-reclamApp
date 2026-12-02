import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/di/injection.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/utils/claim_status.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../core/widgets/wizard_controls.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../repositories/claims_repository.dart';

/// Single-screen edit form for a pending claim's content (title, description,
/// category, priority). Reuses the same visual language as the creation
/// wizard's step 2 (category grid / priority selector) but without the AI
/// prediction or attachment steps, since editing only patches existing
/// content — see backend ClaimsService.updateClaim (PUT /claims/:id).
class EditClaimScreen extends StatefulWidget {
  const EditClaimScreen({super.key, required this.claim});

  final Map<String, dynamic> claim;

  @override
  State<EditClaimScreen> createState() => _EditClaimScreenState();
}

class _EditClaimScreenState extends State<EditClaimScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _titleCtrl = TextEditingController(text: widget.claim['title'] as String?);
  late final _descCtrl = TextEditingController(text: widget.claim['description'] as String?);
  bool _saving = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    try {
      final updated = await getIt<ClaimsRepository>().updateClaim(
        claimId: widget.claim['_id'] as String,
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
      );
      if (!mounted) return;
      Navigator.pop(context, updated);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppSnackbar.show(context, e.toString().replaceFirst('Exception: ', ''), type: SnackType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6FB),
      body: Column(
        children: [
          _buildHeader(context, t),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              child: Form(key: _formKey, child: _buildForm(t)),
            ),
          ),
          WizardBottomBar(
            showBack: false,
            onBack: () {},
            onNext: _save,
            nextLabel: t.save,
            loading: _saving,
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations t) {
    return Container(
      decoration: AppGradients.header(radius: 28, shadowBlur: 16),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 16, 24),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.close_rounded, color: AppColors.white, size: 22),
                onPressed: () => Navigator.pop(context),
              ),
              Expanded(
                child: Text(
                  t.editClaimTitle,
                  style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w800, fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildForm(AppLocalizations t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FadeInUp(
          child: Container(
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
                  child: const Icon(Icons.edit_note_rounded, color: AppColors.accent, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    t.editClaimNotice,
                    style: const TextStyle(color: AppColors.gray, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        FadeInUp(
          delay: const Duration(milliseconds: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
            ],
          ),
        ),
        const SizedBox(height: 16),
        FadeInUp(
          delay: const Duration(milliseconds: 80),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
          ),
        ),
        const SizedBox(height: 24),
        FadeInUp(
          delay: const Duration(milliseconds: 120),
          child: Text(t.stepTypePriority, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF111827))),
        ),
        const SizedBox(height: 12),
        FadeInUp(
          delay: const Duration(milliseconds: 140),
          child: Row(
            children: [
              Expanded(
                child: _DetectedChip(
                  icon: claimCategoryOptions(context)
                      .firstWhere((c) => c.code == widget.claim['category'], orElse: () => claimCategoryOptions(context).last)
                      .icon,
                  label: claimCategoryLabel(context, widget.claim['category'] as String?),
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _DetectedChip(
                  icon: claimPriorityInfo(context, widget.claim['priority'] as String?).icon,
                  label: claimPriorityInfo(context, widget.claim['priority'] as String?).label,
                  color: claimPriorityInfo(context, widget.claim['priority'] as String?).color,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FadeInUp(
          delay: const Duration(milliseconds: 160),
          child: Container(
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
        ),
      ],
    );
  }

  Widget _inputLabel(String text) =>
      Text(text, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF111827)));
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
