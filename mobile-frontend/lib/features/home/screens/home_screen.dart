import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/di/injection.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/utils/claim_status.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../core/widgets/section_title.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../bloc/home_cubit.dart';
import '../bloc/home_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<HomeCubit>()..load(),
      child: const _HomeScreenContent(),
    );
  }
}

class _HomeScreenContent extends StatelessWidget {
  const _HomeScreenContent();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6FB),
      body: RefreshIndicator(
        onRefresh: () => context.read<HomeCubit>().load(),
        color: AppColors.primary,
        child: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            return Column(
              children: [
                _HomeHeader(user: state is HomeLoaded ? state.user : null, loading: state is HomeLoading),
                Expanded(
                  child: state is HomeLoading
                      ? _buildLoadingState()
                      : state is HomeError
                          ? ErrorStateView(message: state.message, onRetry: () => context.read<HomeCubit>().load())
                          : _buildContent(context, t, state as HomeLoaded),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
      floatingActionButton: _buildFab(context, t),
    );
  }

  Widget _buildLoadingState() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        Row(
          children: List.generate(
            3,
            (index) => Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: index < 2 ? 10 : 0),
                child: const SkeletonBox(height: 100),
              ),
            ),
          ),
        ),
        const SizedBox(height: 28),
        for (int i = 0; i < 3; i++)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: SkeletonBox(height: 80),
          ),
      ],
    );
  }

  Widget _buildContent(BuildContext context, AppLocalizations t, HomeLoaded state) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 24),
      children: [
        const SizedBox(height: 20),
        FadeInUp(child: _StatsSection(stats: state.stats)),
        const SizedBox(height: 28),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SectionTitle(
            t.recentClaims,
            trailing: TextButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.claimsList),
              child: Text(t.seeAll,
                  style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w600, fontSize: 13)),
            ),
          ),
        ),
        const SizedBox(height: 14),
        _RecentClaimsSection(claims: state.recentClaims, context: context),
      ],
    );
  }

  Widget _buildFab(BuildContext context, AppLocalizations t) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppGradients.primaryButton,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppGradients.buttonShadow(),
      ),
      child: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.submitClaim),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.white,
        elevation: 0,
        icon: const Icon(Icons.add_rounded, size: 24),
        label: Text(t.newClaimFab, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
      ),
    );
  }
}

// ── Header ──────────────────────────────────────────────────────────────────

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({this.user, required this.loading});
  final Map<String, dynamic>? user;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final fullName = user?['fullName'] ?? t.defaultUser;
    final initials = _getInitials(fullName);

    return Container(
      decoration: AppGradients.header(radius: 32, shadowBlur: 24),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 12, 28),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, AppRoutes.profile),
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Colors.white, Colors.white70]),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 12, offset: const Offset(0, 4)),
                    ],
                  ),
                  padding: const EdgeInsets.all(2),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.95),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      initials,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getGreeting(t),
                      style: TextStyle(color: AppColors.white.withValues(alpha: 0.85), fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 3),
                    loading
                        ? Container(
                            width: 150,
                            height: 20,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          )
                        : Text(
                            fullName,
                            style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w900, fontSize: 20, letterSpacing: 0.3),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                    const SizedBox(height: 3),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'STB',
                        style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1),
                      ),
                    ),
                  ],
                ),
              ),
              _SupportButton(context: context),
              const SizedBox(width: 10),
              _NotifBell(context: context),
            ],
          ),
        ),
      ),
    );
  }

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty) {
      return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return 'U';
  }

  String _getGreeting(AppLocalizations t) {
    final hour = DateTime.now().hour;
    if (hour < 12) return t.greetingMorning;
    if (hour < 18) return t.greetingAfternoon;
    return t.greetingEvening;
  }
}

class _SupportButton extends StatelessWidget {
  const _SupportButton({required this.context});
  final BuildContext context;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, AppRoutes.messaging),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1),
        ),
        alignment: Alignment.center,
        child: const Icon(Icons.headset_mic_outlined, color: AppColors.white, size: 24),
      ),
    );
  }
}

class _NotifBell extends StatelessWidget {
  const _NotifBell({required this.context});
  final BuildContext context;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, AppRoutes.notifications),
      child: Container(
        width: 48,
        height: 48,
        margin: const EdgeInsets.only(right: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Icon(Icons.notifications_outlined, color: AppColors.white, size: 24),
            Positioned(
              right: 10,
              top: 10,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6B35),
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: const Color(0xFFFF6B35).withValues(alpha: 0.5), blurRadius: 4)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Stats ────────────────────────────────────────────────────────────────────

class _StatsSection extends StatelessWidget {
  final Map<String, dynamic> stats;

  const _StatsSection({required this.stats});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _StatCard(label: t.pendingStat, value: '${stats['pending'] ?? 0}', color: const Color(0xFFFF6B35), icon: Icons.hourglass_empty_rounded),
          const SizedBox(width: 10),
          _StatCard(label: t.inProgressStat, value: '${stats['inProgress'] ?? 0}', color: AppColors.accent, icon: Icons.autorenew_rounded),
          const SizedBox(width: 10),
          _StatCard(label: t.resolvedStat, value: '${stats['resolved'] ?? 0}', color: const Color(0xFF28A745), icon: Icons.check_circle_outline_rounded),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, required this.color, required this.icon});

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [color.withValues(alpha: 0.15), color.withValues(alpha: 0.08)]),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 12),
            Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: color, height: 1, letterSpacing: -0.5)),
            const SizedBox(height: 5),
            Text(label, style: const TextStyle(fontSize: 11, color: AppColors.gray, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

// ── Recent Claims ────────────────────────────────────────────────────────────

class _RecentClaimsSection extends StatelessWidget {
  final List<dynamic> claims;
  final BuildContext context;

  const _RecentClaimsSection({required this.claims, required this.context});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (claims.isEmpty) {
      return EmptyStateView(
        icon: Icons.inbox_outlined,
        title: t.noClaimsTitle,
        message: t.noClaimsMessage,
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          for (int i = 0; i < claims.length; i++)
            FadeInUp(
              delay: Duration(milliseconds: 80 + i.clamp(0, 6) * 40),
              child: _RecentClaimCard(claims[i]),
            ),
        ],
      ),
    );
  }
}

class _RecentClaimCard extends StatelessWidget {
  final dynamic claim;
  const _RecentClaimCard(this.claim);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final status = claim['status'] ?? 'SOUMISE';
    final info = claimStatusInfo(context, status);

    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      borderRadius: 18,
      onTap: () => Navigator.pushNamed(context, AppRoutes.claimDetail, arguments: claim['_id']),
      child: Row(
        children: [
          StatusIconBox(status: status),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  claim['title'] ?? t.noTitle,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.dark),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    StatusChip(status: status, dense: true),
                    const SizedBox(width: 8),
                    Text(
                      claim['reference'] ?? '',
                      style: const TextStyle(fontSize: 11, color: AppColors.gray, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: info.color.withValues(alpha: 0.4)),
        ],
      ),
    );
  }
}
