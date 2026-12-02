import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../theme/app_gradients.dart';
import '../../l10n/generated/app_localizations.dart';

/// Animated progress-bar + step-label row, pinned inside a gradient header.
/// Replaces the two independent implementations in register_screen.dart and
/// submit_claim_screen.dart.
class WizardStepIndicator extends StatelessWidget {
  const WizardStepIndicator({
    super.key,
    required this.stepLabels,
    required this.currentStep,
  });

  final List<String> stepLabels;
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: List.generate(stepLabels.length, (i) {
          final done = i < currentStep;
          final active = i == currentStep;
          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        height: 4,
                        decoration: BoxDecoration(
                          color: done || active
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        stepLabels[i],
                        style: TextStyle(
                          fontSize: 10,
                          color: active ? Colors.white : Colors.white.withValues(alpha: 0.55),
                          fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                if (i < stepLabels.length - 1) const SizedBox(width: 6),
              ],
            ),
          );
        }),
      ),
    );
  }
}

/// Bottom "Retour / Suivant" bar shared by every multi-step wizard.
class WizardBottomBar extends StatelessWidget {
  const WizardBottomBar({
    super.key,
    required this.showBack,
    required this.onBack,
    required this.onNext,
    required this.nextLabel,
    this.loading = false,
  });

  final bool showBack;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final String nextLabel;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          if (showBack)
            Expanded(
              flex: 2,
              child: OutlinedButton(
                onPressed: loading ? null : onBack,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary, width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(AppLocalizations.of(context)!.previous, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          if (showBack) const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Container(
              decoration: BoxDecoration(
                gradient: AppGradients.primaryButton,
                borderRadius: BorderRadius.circular(14),
                boxShadow: AppGradients.buttonShadow(),
              ),
              child: ElevatedButton(
                onPressed: loading ? null : onNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                      )
                    : Text(nextLabel, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
