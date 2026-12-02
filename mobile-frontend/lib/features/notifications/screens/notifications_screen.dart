import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/di/injection.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../bloc/notifications_cubit.dart';
import '../bloc/notifications_state.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<NotificationsCubit>()..load(),
      child: const _NotificationsContent(),
    );
  }
}

class _NotificationsContent extends StatelessWidget {
  const _NotificationsContent();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocBuilder<NotificationsCubit, NotificationsState>(
      builder: (context, state) {
        final unreadCount = state is NotificationsLoaded ? state.unreadCount : 0;
        return Scaffold(
          backgroundColor: const Color(0xFFF3F6FB),
          body: Column(
            children: [
              _NotifHeader(unreadCount: unreadCount, onMarkAll: () => context.read<NotificationsCubit>().markAllAsRead()),
              Expanded(
                child: state is NotificationsLoading
                    ? const SkeletonList(padding: EdgeInsets.all(16), itemHeight: 88, count: 6)
                    : state is NotificationsError
                        ? ErrorStateView(message: state.message, onRetry: () => context.read<NotificationsCubit>().load())
                        : _buildList(context, t, (state as NotificationsLoaded).notifications),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildList(BuildContext context, AppLocalizations t, List<dynamic> notifications) {
    if (notifications.isEmpty) {
      return EmptyStateView(
        icon: Icons.notifications_off_outlined,
        title: t.noNotificationsTitle,
        message: t.noNotificationsMessage,
      );
    }

    final grouped = _groupBySection(notifications, t);
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => context.read<NotificationsCubit>().load(),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        itemCount: grouped.length,
        itemBuilder: (_, i) {
          final item = grouped[i];
          if (item is String) return _SectionHeader(label: item);
          final notif = item as Map<String, dynamic>;
          return FadeInUp(
            delay: Duration(milliseconds: 30 * i.clamp(0, 8)),
            child: Dismissible(
              key: ValueKey(notif['_id']),
              direction: DismissDirection.endToStart,
              onDismissed: (_) => context.read<NotificationsCubit>().delete(notif['_id']),
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(color: const Color(0xFFDC3545).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(18)),
                child: const Icon(Icons.delete_outline_rounded, color: Color(0xFFDC3545), size: 24),
              ),
              child: _NotifCard(
                notif: notif,
                onTap: () {
                  if (notif['isRead'] == false) {
                    context.read<NotificationsCubit>().markAsRead(notif['_id']);
                  }
                  final claimId = notif['claimId'];
                  if (claimId != null) {
                    Navigator.pushNamed(context, AppRoutes.claimDetail, arguments: claimId is Map ? claimId['_id'] : claimId);
                  }
                },
              ),
            ),
          );
        },
      ),
    );
  }

  List<Object> _groupBySection(List<dynamic> notifications, AppLocalizations t) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekAgo = today.subtract(const Duration(days: 7));

    String sectionFor(dynamic n) {
      final createdAt = n['createdAt'] != null ? DateTime.tryParse(n['createdAt'].toString()) : null;
      if (createdAt == null) return t.older;
      if (!createdAt.isBefore(today)) return t.today;
      if (!createdAt.isBefore(weekAgo)) return t.thisWeek;
      return t.older;
    }

    final items = <Object>[];
    String? currentSection;
    for (final n in notifications) {
      final section = sectionFor(n);
      if (section != currentSection) {
        items.add(section);
        currentSection = section;
      }
      items.add(n as Map<String, dynamic>);
    }
    return items;
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _NotifHeader extends StatelessWidget {
  const _NotifHeader({required this.unreadCount, required this.onMarkAll});
  final int unreadCount;
  final VoidCallback onMarkAll;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Container(
      decoration: AppGradients.header(radius: 28, shadowBlur: 16),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_rounded, color: AppColors.white, size: 24),
                onPressed: () => Navigator.canPop(context)
                    ? Navigator.pop(context)
                    : Navigator.pushReplacementNamed(context, AppRoutes.home),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.notificationsTitle, style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w800, fontSize: 22)),
                    if (unreadCount > 0) ...[
                      const SizedBox(height: 4),
                      Text(t.unreadCount(unreadCount), style: const TextStyle(color: Colors.white70, fontSize: 13)),
                    ],
                  ],
                ),
              ),
              if (unreadCount > 0)
                GestureDetector(
                  onTap: onMarkAll,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(color: AppColors.white.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(20)),
                    child: Row(
                      children: [
                        const Icon(Icons.done_all_rounded, color: AppColors.white, size: 16),
                        const SizedBox(width: 5),
                        Text(t.markAllRead, style: const TextStyle(color: AppColors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Section Header ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Row(
        children: [
          Container(width: 3, height: 16, decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.gray, letterSpacing: 0.3)),
        ],
      ),
    );
  }
}

// ── Notification Card ─────────────────────────────────────────────────────────

class _NotifCard extends StatelessWidget {
  const _NotifCard({required this.notif, required this.onTap});
  final Map<String, dynamic> notif;
  final VoidCallback onTap;

  (Color, IconData) _typeVisual(String type) {
    final upper = type.toUpperCase();
    if (upper.contains('RESOLU') || upper.contains('SUCCESS')) {
      return (const Color(0xFF28A745), Icons.check_circle_outline_rounded);
    }
    if (upper.contains('ESCALADE') || upper.contains('FAIL') || upper.contains('REJET')) {
      return (const Color(0xFFDC3545), Icons.error_outline_rounded);
    }
    if (upper.contains('REQUIS') || upper.contains('DELAI') || upper.contains('WARN')) {
      return (const Color(0xFFF59E0B), Icons.warning_amber_rounded);
    }
    return (const Color(0xFF3B82F6), Icons.info_outline_rounded);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode == 'fr' ? 'fr_FR' : 'en_US';
    final (color, icon) = _typeVisual(notif['type']?.toString() ?? '');
    final unread = notif['isRead'] == false;
    final createdAt = notif['createdAt'] != null ? DateTime.tryParse(notif['createdAt'].toString()) : null;
    final timeLabel = createdAt != null ? _formatTime(createdAt, t, locale) : '';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: unread ? AppColors.white : AppColors.white.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(18),
          border: Border(left: BorderSide(color: color, width: 4)),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 16, offset: const Offset(0, 6), spreadRadius: -4),
            BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 4, offset: const Offset(0, 1)),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notif['title'] ?? '',
                            style: TextStyle(fontWeight: unread ? FontWeight.w800 : FontWeight.w600, fontSize: 14, color: const Color(0xFF111827)),
                          ),
                        ),
                        if (unread) const Icon(Icons.circle, color: AppColors.accent, size: 8),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notif['body'] ?? '',
                      style: const TextStyle(color: AppColors.gray, fontSize: 13, height: 1.4),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(timeLabel, style: const TextStyle(color: AppColors.gray, fontSize: 11, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime date, AppLocalizations t, String locale) {
    final now = DateTime.now();
    final isToday = date.year == now.year && date.month == now.month && date.day == now.day;
    if (isToday) return DateFormat('HH:mm').format(date);
    final yesterday = now.subtract(const Duration(days: 1));
    final isYesterday = date.year == yesterday.year && date.month == yesterday.month && date.day == yesterday.day;
    if (isYesterday) return t.yesterdayAt(DateFormat('HH:mm').format(date));
    return DateFormat('dd MMM HH:mm', locale).format(date);
  }
}
