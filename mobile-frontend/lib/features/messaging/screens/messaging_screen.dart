import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/di/injection.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../bloc/messaging_cubit.dart';
import '../bloc/messaging_state.dart';

class MessagingScreen extends StatelessWidget {
  const MessagingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<MessagingCubit>()..loadConversation(),
      child: const _MessagingContent(),
    );
  }
}

class _MessagingContent extends StatefulWidget {
  const _MessagingContent();

  @override
  State<_MessagingContent> createState() => _MessagingContentState();
}

class _MessagingContentState extends State<_MessagingContent> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  void _send(String text) {
    if (text.trim().isEmpty) return;
    context.read<MessagingCubit>().send(text);
    _msgCtrl.clear();
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocConsumer<MessagingCubit, MessagingState>(
      listener: (context, state) {
        if (state is MessagingReady && state.error != null) {
          AppSnackbar.show(context, state.error!, type: SnackType.error);
        }
        if (state is MessagingReady) _scrollToBottom();
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xFFF3F6FB),
          body: Column(
            children: [
              _MessagingHeader(agentName: state is MessagingReady ? state.agentName : null),
              Expanded(child: _buildBody(context, t, state)),
              if (state is MessagingReady)
                _InputBar(controller: _msgCtrl, sending: state.sending, onSend: () => _send(_msgCtrl.text)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, AppLocalizations t, MessagingState state) {
    if (state is MessagingLoading) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        children: const [
          Align(alignment: Alignment.centerLeft, child: SkeletonBox(height: 56, width: 230, borderRadius: 16)),
          SizedBox(height: 12),
          Align(alignment: Alignment.centerRight, child: SkeletonBox(height: 44, width: 180, borderRadius: 16)),
          SizedBox(height: 12),
          Align(alignment: Alignment.centerLeft, child: SkeletonBox(height: 64, width: 250, borderRadius: 16)),
        ],
      );
    }
    if (state is MessagingError) {
      return ErrorStateView(message: state.message, onRetry: () => context.read<MessagingCubit>().loadConversation());
    }

    final messages = (state as MessagingReady).messages;
    if (messages.isEmpty) {
      return EmptyStateView(
        icon: Icons.support_agent_rounded,
        title: t.supportEmptyTitle,
        message: t.supportEmptyMessage,
      );
    }

    return ListView.builder(
      controller: _scrollCtrl,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      itemCount: messages.length,
      itemBuilder: (_, i) {
        final delay = i >= messages.length - 4 ? Duration(milliseconds: 30 * (i - (messages.length - 4)).clamp(0, 4)) : Duration.zero;
        return FadeInUp(delay: delay, child: _BubbleTile(message: messages[i]));
      },
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _MessagingHeader extends StatelessWidget {
  const _MessagingHeader({this.agentName});
  final String? agentName;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Container(
      decoration: AppGradients.header(radius: 24, shadowBlur: 16),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 16, 16),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_rounded, color: AppColors.white, size: 24),
                onPressed: () => Navigator.canPop(context)
                    ? Navigator.pop(context)
                    : Navigator.pushReplacementNamed(context, AppRoutes.home),
              ),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white.withValues(alpha: 0.4), width: 2),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.headset_mic_rounded, color: AppColors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.supportTitle, style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w800, fontSize: 18)),
                    Row(
                      children: [
                        Container(width: 7, height: 7, decoration: const BoxDecoration(color: Color(0xFF4ADE80), shape: BoxShape.circle)),
                        const SizedBox(width: 5),
                        Text(agentName ?? t.online, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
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

// ── Chat Bubble ───────────────────────────────────────────────────────────────

class _BubbleTile extends StatelessWidget {
  const _BubbleTile({required this.message});
  final SupportMessage message;

  void _showReactionPicker(BuildContext context) {
    final cubit = context.read<MessagingCubit>();
    String? myEmoji;
    for (final r in message.reactions) {
      if (r.role == 'CLIENT') {
        myEmoji = r.emoji;
        break;
      }
    }
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 24, offset: const Offset(0, 8))],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: kReactionEmojis.map((emoji) {
              final selected = emoji == myEmoji;
              return GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  cubit.react(message.id, emoji);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.lightBlue.withValues(alpha: 0.6) : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  child: Text(emoji, style: const TextStyle(fontSize: 28)),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMine = message.isMine;

    final grouped = <String, int>{};
    bool hasMine = false;
    for (final r in message.reactions) {
      grouped[r.emoji] = (grouped[r.emoji] ?? 0) + 1;
      if (r.role == 'CLIENT') hasMine = true;
    }

    return Padding(
      padding: EdgeInsets.only(bottom: grouped.isNotEmpty ? 20 : 12),
      child: Row(
        mainAxisAlignment: isMine ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMine) ...[
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(color: AppColors.lightBlue, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: const Icon(Icons.headset_mic_rounded, color: AppColors.accent, size: 16),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                if (message.claimReference != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: GestureDetector(
                      onTap: () => Navigator.pushNamed(context, AppRoutes.claimDetail, arguments: message.claimId),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.lightBlue.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.receipt_long_rounded, size: 11, color: AppColors.accent),
                            const SizedBox(width: 4),
                            Text(
                              message.claimReference!,
                              style: const TextStyle(color: AppColors.accent, fontSize: 11, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                GestureDetector(
                  onLongPress: () => _showReactionPicker(context),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: isMine ? AppColors.primary : AppColors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(16),
                            topRight: const Radius.circular(16),
                            bottomLeft: Radius.circular(isMine ? 16 : 4),
                            bottomRight: Radius.circular(isMine ? 4 : 16),
                          ),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 2))],
                        ),
                        child: Text(
                          message.content,
                          style: TextStyle(color: isMine ? AppColors.white : const Color(0xFF111827), fontSize: 14, height: 1.4),
                        ),
                      ),
                      if (grouped.isNotEmpty)
                        Positioned(
                          bottom: -12,
                          left: isMine ? null : 8,
                          right: isMine ? 8 : null,
                          child: GestureDetector(
                            onTap: () => _showReactionPicker(context),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: hasMine ? Border.all(color: AppColors.accent, width: 1.2) : null,
                                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 4, offset: const Offset(0, 1))],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: grouped.entries.map((e) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 1),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(e.key, style: const TextStyle(fontSize: 12)),
                                        if (e.value > 1) ...[
                                          const SizedBox(width: 2),
                                          Text(
                                            '${e.value}',
                                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.gray),
                                          ),
                                        ],
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 3),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(DateFormat.Hm().format(message.createdAt), style: const TextStyle(color: AppColors.gray, fontSize: 10)),
                      if (isMine) ...[
                        const SizedBox(width: 3),
                        Icon(
                          message.isRead ? Icons.done_all_rounded : Icons.done_rounded,
                          size: 13,
                          color: message.isRead ? AppColors.accent : AppColors.gray,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Input bar ─────────────────────────────────────────────────────────────────

class _InputBar extends StatelessWidget {
  const _InputBar({required this.controller, required this.sending, required this.onSend});
  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, -4))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF3F6FB),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Row(
                children: [
                  Container(
                    margin: const EdgeInsets.all(8),
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: AppColors.lightBlue, borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.chat_bubble_outline_rounded, color: AppColors.accent, size: 16),
                  ),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      style: const TextStyle(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: t.messageHint,
                        hintStyle: const TextStyle(color: AppColors.gray, fontSize: 14),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      onSubmitted: (_) => onSend(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: sending ? null : onSend,
            child: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                gradient: AppGradients.primaryButton,
                borderRadius: BorderRadius.circular(14),
                boxShadow: AppGradients.buttonShadow(),
              ),
              child: sending
                  ? const Padding(
                      padding: EdgeInsets.all(13),
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.white),
                    )
                  : const Icon(Icons.send_rounded, color: AppColors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
