import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../../l10n/generated/app_localizations.dart';

/// Single source of truth for claim status → label/color/icon.
/// Previously duplicated (and drifting — EN_ESCALADE was missing in some
/// places) across home_screen.dart and claims_list_screen.dart.
class ClaimStatusInfo {
  const ClaimStatusInfo(this.label, this.color, this.icon);
  final String label;
  final Color color;
  final IconData icon;
}

ClaimStatusInfo claimStatusInfo(BuildContext context, String? status) {
  final t = AppLocalizations.of(context)!;
  switch (status) {
    case 'SOUMISE':
    case 'EN_ATTENTE':
      return ClaimStatusInfo(t.statusPending, const Color(0xFFFF6B35), Icons.hourglass_empty_rounded);
    case 'EN_COURS':
      return ClaimStatusInfo(t.statusInProgress, AppColors.accent, Icons.autorenew_rounded);
    case 'EN_ESCALADE':
      return ClaimStatusInfo(t.statusEscalated, const Color(0xFFE74C3C), Icons.priority_high_rounded);
    case 'RESOLUE':
      return ClaimStatusInfo(t.statusResolved, const Color(0xFF28A745), Icons.check_circle_rounded);
    case 'CLOTUREE':
      return ClaimStatusInfo(t.statusClosed, AppColors.gray, Icons.archive_rounded);
    case 'REJETEE':
      return ClaimStatusInfo(t.statusRejected, const Color(0xFFDC3545), Icons.cancel_rounded);
    default:
      return ClaimStatusInfo(t.statusUnknown, AppColors.gray, Icons.help_outline_rounded);
  }
}

class ClaimPriorityInfo {
  const ClaimPriorityInfo(this.label, this.color, this.icon);
  final String label;
  final Color color;
  final IconData icon;
}

ClaimPriorityInfo claimPriorityInfo(BuildContext context, String? priority) {
  final t = AppLocalizations.of(context)!;
  switch (priority) {
    case 'HIGH':
      return ClaimPriorityInfo(t.priorityHighLabel, const Color(0xFFDC3545), Icons.arrow_upward_rounded);
    case 'LOW':
      return ClaimPriorityInfo(t.priorityLowLabel, const Color(0xFF28A745), Icons.arrow_downward_rounded);
    case 'MEDIUM':
    default:
      return ClaimPriorityInfo(t.priorityNormalLabel, AppColors.accent, Icons.remove_rounded);
  }
}

/// UI-facing categories offered in the submit-claim wizard, mapped to the
/// backend's VALID_CATEGORIES (ai.service.ts): VIREMENT, CARTE, CREDIT,
/// COMPTE, FRAUDE, AUTRE.
class ClaimCategoryOption {
  const ClaimCategoryOption(this.code, this.label, this.icon);
  final String code;
  final String label;
  final IconData icon;
}

List<ClaimCategoryOption> claimCategoryOptions(BuildContext context) {
  final t = AppLocalizations.of(context)!;
  return [
    ClaimCategoryOption('VIREMENT', t.categoryTransfer, Icons.swap_horiz_rounded),
    ClaimCategoryOption('CARTE', t.categoryCard, Icons.credit_card_rounded),
    ClaimCategoryOption('COMPTE', t.categoryAccount, Icons.account_balance_rounded),
    ClaimCategoryOption('CREDIT', t.categoryCredit, Icons.monetization_on_rounded),
    ClaimCategoryOption('FRAUDE', t.categoryFraud, Icons.gpp_bad_rounded),
    ClaimCategoryOption('AUTRE', t.categoryOther, Icons.more_horiz_rounded),
  ];
}

String claimCategoryLabel(BuildContext context, String? code) {
  final options = claimCategoryOptions(context);
  return options
      .firstWhere(
        (c) => c.code == code,
        orElse: () => options.last,
      )
      .label;
}
