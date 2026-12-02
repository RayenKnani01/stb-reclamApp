import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/di/injection.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/utils/claim_status.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../core/widgets/section_title.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../bloc/claim_detail_cubit.dart';
import '../bloc/claim_detail_state.dart';
import 'edit_claim_screen.dart';

class ClaimDetailScreen extends StatelessWidget {
  const ClaimDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final claimId = ModalRoute.of(context)?.settings.arguments as String? ?? '';

    return BlocProvider(
      create: (_) => getIt<ClaimDetailCubit>()..load(claimId),
      child: const _ClaimDetailContent(),
    );
  }
}

class _ClaimDetailContent extends StatelessWidget {
  const _ClaimDetailContent();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocConsumer<ClaimDetailCubit, ClaimDetailState>(
      listener: (context, state) {
        if (state is ClaimDetailLoaded && state.ratingSubmitted) {
          AppSnackbar.show(context, t.thanksForRating, type: SnackType.success);
        } else if (state is ClaimDetailDeleted) {
          Navigator.pop(context);
          AppSnackbar.show(context, t.claimDeleted, type: SnackType.success);
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xFFF3F6FB),
          body: Column(
            children: [
              _DetailHeader(state: state),
              Expanded(
                child: state is ClaimDetailLoading
                    ? ListView(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                        children: const [
                          SkeletonBox(height: 160),
                          SizedBox(height: 24),
                          SkeletonBox(height: 90),
                          SizedBox(height: 24),
                          SkeletonBox(height: 220),
                        ],
                      )
                    : state is ClaimDetailError
                        ? ErrorStateView(
                            message: state.message,
                            onRetry: () => context.read<ClaimDetailCubit>().refresh(),
                          )
                        : _buildContent(context, t, state as ClaimDetailLoaded),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, AppLocalizations t, ClaimDetailLoaded state) {
    final claim = state.claim;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        FadeInUp(child: _InfoCard(claim: claim)),
        const SizedBox(height: 24),
        SectionTitle(t.slaTracking),
        const SizedBox(height: 12),
        FadeInUp(delay: const Duration(milliseconds: 40), child: _SlaCard(claim: claim)),
        const SizedBox(height: 24),
        SectionTitle(t.workflow),
        const SizedBox(height: 12),
        FadeInUp(
          delay: const Duration(milliseconds: 80),
          child: _WorkflowStepper(claim: claim, workflow: state.workflow),
        ),
        const SizedBox(height: 24),
        SectionTitle(t.attachments),
        const SizedBox(height: 12),
        FadeInUp(delay: const Duration(milliseconds: 120), child: _AttachmentsCard(claim: claim)),
        if (['RESOLUE', 'CLOTUREE'].contains(claim['status'])) ...[
          const SizedBox(height: 24),
          SectionTitle(t.yourRating),
          const SizedBox(height: 12),
          FadeInUp(
            delay: const Duration(milliseconds: 160),
            child: _RatingCard(claim: claim, submitting: state.ratingSubmitting),
          ),
        ],
      ],
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _DetailHeader extends StatelessWidget {
  const _DetailHeader({required this.state});
  final ClaimDetailState state;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final claim = state is ClaimDetailLoaded ? (state as ClaimDetailLoaded).claim : null;
    final status = claim?['status'] as String?;
    final info = status != null ? claimStatusInfo(context, status) : null;
    final canEdit = status == 'SOUMISE' || status == 'EN_ATTENTE';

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
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.white, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  if (info != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: AppColors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
                      child: Row(
                        children: [
                          Icon(Icons.circle, color: info.color, size: 8),
                          const SizedBox(width: 6),
                          Text(info.label, style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w600, fontSize: 12)),
                        ],
                      ),
                    ),
                  if (canEdit && claim != null) ...[
                    const SizedBox(width: 4),
                    IconButton(
                      icon: const Icon(Icons.more_vert_rounded, color: AppColors.white, size: 22),
                      onPressed: () => _showActionSheet(context, t, claim),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      claim?['reference'] ?? '...',
                      style: const TextStyle(color: Colors.white60, fontSize: 12, letterSpacing: 1, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      claim?['title'] ?? '...',
                      style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w800, fontSize: 20, height: 1.3),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Info Card ─────────────────────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.claim});
  final Map<String, dynamic> claim;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode == 'fr' ? 'fr_FR' : 'en_US';
    final createdAt = claim['createdAt'] != null ? DateTime.parse(claim['createdAt']) : null;
    final priorityInfo = claimPriorityInfo(context, claim['priority']);
    return AppCard(
      child: Column(
        children: [
          _InfoRow(icon: Icons.tag_rounded, label: t.reference, value: claim['reference'] ?? 'N/A'),
          const _Divider(),
          _InfoRow(
            icon: Icons.calendar_today_rounded,
            label: t.submissionDate,
            value: createdAt != null ? DateFormat('dd MMMM yyyy', locale).format(createdAt) : 'N/A',
          ),
          const _Divider(),
          _InfoRow(icon: Icons.category_rounded, label: t.category, value: claimCategoryLabel(context, claim['category'])),
          const _Divider(),
          _InfoRow(icon: Icons.flag_rounded, label: t.priority, value: priorityInfo.label.toUpperCase(), valueColor: priorityInfo.color),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value, this.valueColor});
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(color: AppColors.lightBlue, borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: AppColors.accent, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: const TextStyle(color: AppColors.gray, fontSize: 13))),
          Text(value, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: valueColor ?? const Color(0xFF111827))),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();
  @override
  Widget build(BuildContext context) => const Divider(height: 1, color: Color(0xFFF0F0F0));
}

// ── SLA Card ──────────────────────────────────────────────────────────────────

class _SlaCard extends StatelessWidget {
  const _SlaCard({required this.claim});
  final Map<String, dynamic> claim;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode == 'fr' ? 'fr_FR' : 'en_US';
    final createdAt = claim['createdAt'] != null ? DateTime.parse(claim['createdAt']) : DateTime.now();
    final deadline = claim['slaDeadline'] != null ? DateTime.parse(claim['slaDeadline']) : null;
    final isClosed = ['RESOLUE', 'CLOTUREE', 'REJETEE'].contains(claim['status']);

    double progress = 0;
    String remainingLabel = '—';
    if (deadline != null) {
      final total = deadline.difference(createdAt).inSeconds;
      final elapsed = DateTime.now().difference(createdAt).inSeconds;
      progress = total > 0 ? (elapsed / total).clamp(0, 1).toDouble() : 1;
      final remaining = deadline.difference(DateTime.now());
      remainingLabel = isClosed
          ? t.completed
          : remaining.isNegative
              ? t.deadlinePassed
              : (remaining.inDays > 0 ? t.daysRemaining(remaining.inDays) : t.hoursRemaining(remaining.inHours));
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.timer_outlined, color: AppColors.accent, size: 20),
              const SizedBox(width: 8),
              Text(t.processingTime, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF111827))),
              const Spacer(),
              Text(
                remainingLabel,
                style: TextStyle(
                  color: (isClosed ? const Color(0xFF28A745) : const Color(0xFFFF6B35)).withValues(alpha: 0.9),
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: const Color(0xFFF0F4FF),
              valueColor: AlwaysStoppedAnimation<Color>(isClosed ? const Color(0xFF28A745) : AppColors.accent),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(DateFormat('dd MMM', locale).format(createdAt), style: const TextStyle(fontSize: 11, color: AppColors.gray)),
              Text('${(progress * 100).toInt()}%', style: const TextStyle(fontSize: 11, color: AppColors.accent, fontWeight: FontWeight.w700)),
              Text(deadline != null ? DateFormat('dd MMM', locale).format(deadline) : '—',
                  style: const TextStyle(fontSize: 11, color: AppColors.gray)),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Workflow Stepper ──────────────────────────────────────────────────────────

class _WorkflowStepper extends StatelessWidget {
  const _WorkflowStepper({required this.claim, required this.workflow});
  final Map<String, dynamic> claim;
  final List<dynamic> workflow;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode == 'fr' ? 'fr_FR' : 'en_US';
    final stages = [
      ('SOUMISE', t.statusPending, Icons.send_rounded),
      ('EN_COURS', t.statusInProgress, Icons.autorenew_rounded),
      ('RESOLUE', t.statusResolved, Icons.check_circle_rounded),
      ('CLOTUREE', t.statusClosed, Icons.lock_rounded),
    ];
    final currentStatus = claim['status'] as String? ?? 'SOUMISE';
    final currentIndex = stages.indexWhere((s) => s.$1 == currentStatus);
    final eventByStatus = {for (final e in workflow) e['toStatus'] as String?: e};

    String formatEventDate(dynamic event) {
      if (event == null || event['timestamp'] == null) return '—';
      final date = DateTime.tryParse(event['timestamp'].toString());
      return date != null ? DateFormat('dd MMM HH:mm', locale).format(date) : '—';
    }

    return AppCard(
      child: Column(
        children: [
          for (int i = 0; i < stages.length; i++)
            _StepRow(
              label: stages[i].$2,
              icon: stages[i].$3,
              done: currentIndex == -1 ? i == 0 : i <= currentIndex,
              date: formatEventDate(eventByStatus[stages[i].$1]),
              isLast: i == stages.length - 1,
            ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.label, required this.icon, required this.done, required this.date, required this.isLast});
  final String label;
  final IconData icon;
  final bool done;
  final String date;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final color = done ? AppColors.accent : const Color(0xFFD1D5DB);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: done ? AppColors.lightBlue : const Color(0xFFF3F4F6),
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 2),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              if (!isLast)
                Expanded(
                  child: Container(width: 2, color: done ? AppColors.accent.withValues(alpha: 0.3) : const Color(0xFFE5E7EB)),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 20, top: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(label,
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: done ? const Color(0xFF111827) : AppColors.gray)),
                  Text(date, style: const TextStyle(fontSize: 11, color: AppColors.gray)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Attachments ───────────────────────────────────────────────────────────────

class _AttachmentsCard extends StatelessWidget {
  const _AttachmentsCard({required this.claim});
  final Map<String, dynamic> claim;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final attachments = (claim['attachments'] as List?) ?? [];
    if (attachments.isEmpty) {
      return AppCard(
        child: Row(
          children: [
            const Icon(Icons.folder_off_outlined, color: AppColors.gray, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(t.noAttachments, style: const TextStyle(color: AppColors.gray, fontSize: 13))),
          ],
        ),
      );
    }
    return AppCard(
      child: Column(
        children: [
          for (int i = 0; i < attachments.length; i++) ...[
            _AttachmentTile(attachment: attachments[i]),
            if (i < attachments.length - 1) const Divider(height: 1, color: Color(0xFFF0F0F0)),
          ],
        ],
      ),
    );
  }
}

class _AttachmentTile extends StatelessWidget {
  const _AttachmentTile({required this.attachment});
  final dynamic attachment;

  @override
  Widget build(BuildContext context) {
    final name = attachment['filename'] ?? 'file';
    final sizeBytes = (attachment['sizeBytes'] as num?)?.toInt() ?? 0;
    final sizeLabel = sizeBytes > 1024 * 1024
        ? '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB'
        : '${(sizeBytes / 1024).toStringAsFixed(0)} KB';
    final host = getIt<ApiClient>().dio.options.baseUrl.replaceAll('/api', '');
    final url = attachment['url'] != null ? '$host${attachment['url']}' : null;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: AppColors.lightBlue, borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.attach_file_rounded, color: AppColors.accent, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                Text(sizeLabel, style: const TextStyle(color: AppColors.gray, fontSize: 11)),
              ],
            ),
          ),
          if (url != null)
            IconButton(
              icon: const Icon(Icons.open_in_new_rounded, color: AppColors.accent, size: 20),
              onPressed: () => AppSnackbar.show(context, url, type: SnackType.info),
            ),
        ],
      ),
    );
  }
}

// ── Rating ────────────────────────────────────────────────────────────────────

class _RatingCard extends StatefulWidget {
  const _RatingCard({required this.claim, required this.submitting});
  final Map<String, dynamic> claim;
  final bool submitting;

  @override
  State<_RatingCard> createState() => _RatingCardState();
}

class _RatingCardState extends State<_RatingCard> {
  late int _rating = (widget.claim['rating'] as num?)?.toInt() ?? 0;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final alreadyRated = widget.claim['rating'] != null;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            alreadyRated ? t.yourRating : t.rateResolution,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF111827)),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              final filled = i < _rating;
              return GestureDetector(
                onTap: alreadyRated ? null : () => setState(() => _rating = i + 1),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(
                    filled ? Icons.star_rounded : Icons.star_border_rounded,
                    color: filled ? const Color(0xFFF59E0B) : const Color(0xFFD1D5DB),
                    size: 36,
                  ),
                ),
              );
            }),
          ),
          if (_rating > 0 && !alreadyRated) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: widget.submitting ? null : () => context.read<ClaimDetailCubit>().submitRating(_rating),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: widget.submitting
                    ? const SizedBox(
                        width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                    : Text(t.submitRatingAction, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Edit / delete actions ────────────────────────────────────────────────────

void _showActionSheet(BuildContext context, AppLocalizations t, Map<String, dynamic> claim) {
  final cubit = context.read<ClaimDetailCubit>();
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: const Color(0xFFE5E7EB), borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(height: 20),
          _ActionTile(
            icon: Icons.edit_rounded,
            iconColor: AppColors.accent,
            label: t.editClaimAction,
            onTap: () async {
              Navigator.pop(sheetContext);
              final updated = await Navigator.push<Map<String, dynamic>>(
                context,
                MaterialPageRoute(builder: (_) => EditClaimScreen(claim: claim)),
              );
              if (updated != null) cubit.refresh();
            },
          ),
          const SizedBox(height: 4),
          _ActionTile(
            icon: Icons.delete_outline_rounded,
            iconColor: AppColors.error,
            labelColor: AppColors.error,
            label: t.deleteClaimAction,
            onTap: () {
              Navigator.pop(sheetContext);
              _showDeleteConfirmDialog(context, t, cubit);
            },
          ),
        ],
      ),
    ),
  );
}

void _showDeleteConfirmDialog(BuildContext context, AppLocalizations t, ClaimDetailCubit cubit) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(color: Color(0xFFFDE8E8), shape: BoxShape.circle),
            child: const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 48),
          ),
          const SizedBox(height: 20),
          Text(t.deleteConfirmTitle,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18), textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            t.deleteConfirmMessage,
            style: const TextStyle(color: AppColors.gray, fontSize: 13, height: 1.5),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary, width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(t.cancel, style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(dialogContext);
                    try {
                      await cubit.deleteClaim();
                    } catch (e) {
                      if (context.mounted) {
                        AppSnackbar.show(context, e.toString().replaceFirst('Exception: ', ''), type: SnackType.error);
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(t.delete, style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.icon, required this.iconColor, required this.label, required this.onTap, this.labelColor});
  final IconData icon;
  final Color iconColor;
  final String label;
  final Color? labelColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: iconColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 14),
              Text(label, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: labelColor ?? const Color(0xFF111827))),
            ],
          ),
        ),
      ),
    );
  }
}
