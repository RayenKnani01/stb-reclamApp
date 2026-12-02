import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/di/injection.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/utils/claim_status.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../bloc/claims_list_cubit.dart';
import '../bloc/claims_list_state.dart';

class ClaimsListScreen extends StatelessWidget {
  const ClaimsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ClaimsListCubit>()..load(),
      child: const _ClaimsListContent(),
    );
  }
}

class _ClaimsListContentState extends State<_ClaimsListContent> {
  final _searchCtrl = TextEditingController();
  final _scrollController = ScrollController();
  int _selectedFilterIndex = 0;
  Timer? _debounce;

  List<Map<String, Object?>> _filterConfigs(AppLocalizations t) => [
        {'label': t.filterAll, 'status': null, 'color': AppColors.primary, 'icon': Icons.list_alt_rounded},
        {'label': t.statusPending, 'status': 'SOUMISE', 'color': const Color(0xFFFF6B35), 'icon': Icons.hourglass_empty_rounded},
        {'label': t.statusInProgress, 'status': 'EN_COURS', 'color': AppColors.accent, 'icon': Icons.autorenew_rounded},
        {'label': t.statusResolved, 'status': 'RESOLUE', 'color': const Color(0xFF28A745), 'icon': Icons.check_circle_rounded},
        {'label': t.statusClosed, 'status': 'CLOTUREE', 'color': AppColors.gray, 'icon': Icons.archive_rounded},
      ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent * 0.8) {
      context.read<ClaimsListCubit>().loadMore();
    }
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      context.read<ClaimsListCubit>().setSearch(query);
    });
  }

  void _onFilterChanged(int index, AppLocalizations t) {
    setState(() => _selectedFilterIndex = index);
    context.read<ClaimsListCubit>().setFilter(_filterConfigs(t)[index]['status'] as String?);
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
            child: BlocBuilder<ClaimsListCubit, ClaimsListState>(
              builder: (context, state) {
                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () => context.read<ClaimsListCubit>().refresh(),
                  child: state is ClaimsListLoading
                      ? const SkeletonList()
                      : state is ClaimsListError
                          ? ErrorStateView(
                              message: state.message,
                              onRetry: () => context.read<ClaimsListCubit>().refresh(),
                            )
                          : (state as ClaimsListLoaded).claims.isEmpty
                              ? _buildEmptyState(t)
                              : _buildClaimsList(state),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
      floatingActionButton: _buildFab(context),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations t) {
    final filterConfigs = _filterConfigs(t);
    return Container(
      decoration: AppGradients.header(),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, color: AppColors.white, size: 24),
                    onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.home),
                  ),
                  Expanded(
                    child: Text(
                      t.myClaimsTitle,
                      style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w900, fontSize: 22, letterSpacing: -0.5),
                    ),
                  ),
                  BlocBuilder<ClaimsListCubit, ClaimsListState>(
                    builder: (context, state) {
                      final count = state is ClaimsListLoaded ? state.claims.length : 0;
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1),
                        ),
                        child: Text('$count', style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800)),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 12, offset: const Offset(0, 4))],
                ),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: _onSearchChanged,
                  style: const TextStyle(fontSize: 15, color: AppColors.dark),
                  decoration: InputDecoration(
                    hintText: t.searchHint,
                    hintStyle: TextStyle(color: AppColors.gray.withValues(alpha: 0.6), fontSize: 14),
                    prefixIcon: Container(
                      margin: const EdgeInsets.all(12),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [AppColors.accent, Color(0xFF0099FF)]),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.search_rounded, color: Colors.white, size: 20),
                    ),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, color: AppColors.gray, size: 20),
                            onPressed: () {
                              _searchCtrl.clear();
                              context.read<ClaimsListCubit>().setSearch('');
                              setState(() {});
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: filterConfigs.length,
                itemBuilder: (context, index) => _FilterChip(
                  label: filterConfigs[index]['label'] as String,
                  icon: filterConfigs[index]['icon'] as IconData,
                  color: filterConfigs[index]['color'] as Color,
                  isSelected: _selectedFilterIndex == index,
                  onTap: () => _onFilterChanged(index, t),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations t) {
    final filtering = _searchCtrl.text.isNotEmpty || _selectedFilterIndex != 0;
    return ListView(
      children: [
        EmptyStateView(
          icon: filtering ? Icons.search_off_rounded : Icons.inbox_outlined,
          title: filtering ? t.noResultsTitle : t.noClaimsTitle,
          message: filtering ? t.noResultsMessage : t.noClaimsMessage,
          actionLabel: filtering ? null : t.createClaimAction,
          onAction: filtering ? null : () => Navigator.pushNamed(context, AppRoutes.submitClaim),
        ),
      ],
    );
  }

  Widget _buildClaimsList(ClaimsListLoaded state) {
    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      itemCount: state.claims.length + (state.loadingMore ? 1 : 0),
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (index == state.claims.length) {
          return const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator(color: AppColors.primary)));
        }
        final claim = state.claims[index];
        return FadeInUp(
          delay: Duration(milliseconds: index.clamp(0, 8) * 40),
          child: _ClaimCard(
            claim: claim,
            onTap: () => Navigator.pushNamed(context, AppRoutes.claimDetail, arguments: claim['_id']),
          ),
        );
      },
    );
  }

  Widget _buildFab(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppGradients.primaryButton,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppGradients.buttonShadow(),
      ),
      child: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.submitClaim),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.white,
        elevation: 0,
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }
}

class _ClaimsListContent extends StatefulWidget {
  const _ClaimsListContent();

  @override
  State<_ClaimsListContent> createState() => _ClaimsListContentState();
}

// ── Filter Chip ──────────────────────────────────────────────────────────────

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({required this.label, required this.icon, required this.color, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              gradient: isSelected ? LinearGradient(colors: [color, color.withValues(alpha: 0.8)]) : null,
              color: isSelected ? null : Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? Colors.white.withValues(alpha: 0.3) : Colors.white.withValues(alpha: 0.2),
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Text(label, style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Claim Card ───────────────────────────────────────────────────────────────

class _ClaimCard extends StatelessWidget {
  final dynamic claim;
  final VoidCallback onTap;

  const _ClaimCard({required this.claim, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final status = claim['status'] ?? 'SOUMISE';
    final priority = claim['priority'] ?? 'MEDIUM';
    final info = claimStatusInfo(context, status);
    final createdAt = claim['createdAt'] != null ? DateTime.parse(claim['createdAt']) : DateTime.now();

    return AppCard(
      accentColor: info.color,
      onTap: onTap,
      borderRadius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusIconBox(status: status, size: 22, padding: 10),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(claim['reference'] ?? 'N/A',
                        style: TextStyle(fontSize: 12, color: AppColors.gray.withValues(alpha: 0.8), fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(
                      claim['title'] ?? t.noTitle,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.dark, height: 1.2),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              PriorityChip(priority: priority),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              StatusChip(status: status),
              const SizedBox(width: 10),
              CategoryChip(category: claim['category']),
              const Spacer(),
              Icon(Icons.access_time_rounded, size: 14, color: AppColors.gray.withValues(alpha: 0.6)),
              const SizedBox(width: 4),
              Text(_formatDate(context, t, createdAt), style: TextStyle(fontSize: 11, color: AppColors.gray.withValues(alpha: 0.8), fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(BuildContext context, AppLocalizations t, DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) {
      if (diff.inHours == 0) return t.minutesAgo(diff.inMinutes);
      return t.hoursAgo(diff.inHours);
    } else if (diff.inDays < 7) {
      return t.daysAgo(diff.inDays);
    } else {
      final locale = Localizations.localeOf(context).languageCode == 'fr' ? 'fr_FR' : 'en_US';
      return DateFormat('dd MMM yyyy', locale).format(date);
    }
  }
}
