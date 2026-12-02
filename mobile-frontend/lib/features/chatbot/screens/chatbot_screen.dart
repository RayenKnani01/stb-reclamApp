import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/di/injection.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../bloc/chatbot_cubit.dart';
import '../bloc/chatbot_state.dart';

class ChatbotScreen extends StatelessWidget {
  const ChatbotScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ChatbotCubit>()..loadHistory(),
      child: const _ChatbotContent(),
    );
  }
}

class _ChatbotContent extends StatefulWidget {
  const _ChatbotContent();

  @override
  State<_ChatbotContent> createState() => _ChatbotContentState();
}

class _ChatbotContentState extends State<_ChatbotContent> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  void _send(String text) {
    if (text.trim().isEmpty) return;
    context.read<ChatbotCubit>().send(text);
    _msgCtrl.clear();
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent + 100,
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
    final suggestions = [t.suggestionStatus, t.newClaimFab, t.suggestionContact, t.suggestionDelay];
    return BlocConsumer<ChatbotCubit, ChatbotState>(
      listener: (context, state) {
        if (state is ChatbotReady && state.error != null) {
          AppSnackbar.show(context, state.error!, type: SnackType.error);
        }
        if (state is ChatbotReady) _scrollToBottom();
      },
      builder: (context, state) {
        final messages = state is ChatbotReady ? state.messages : const [];
        final sending = state is ChatbotReady && state.sending;

        return Scaffold(
          backgroundColor: const Color(0xFFF3F6FB),
          body: Column(
            children: [
              _ChatHeader(onClear: () => context.read<ChatbotCubit>().clearSession()),
              Expanded(
                child: state is ChatbotLoading
                    ? ListView(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        children: const [
                          Align(alignment: Alignment.centerLeft, child: SkeletonBox(height: 52, width: 220, borderRadius: 16)),
                          SizedBox(height: 12),
                          Align(alignment: Alignment.centerRight, child: SkeletonBox(height: 44, width: 180, borderRadius: 16)),
                          SizedBox(height: 12),
                          Align(alignment: Alignment.centerLeft, child: SkeletonBox(height: 64, width: 250, borderRadius: 16)),
                        ],
                      )
                    : ListView.builder(
                        controller: _scrollCtrl,
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        itemCount: messages.length + (sending ? 1 : 0),
                        itemBuilder: (_, i) {
                          if (sending && i == messages.length) return const _TypingIndicator();
                          final delay = i >= messages.length - 1 ? Duration(milliseconds: 30 * i.clamp(0, 4)) : Duration.zero;
                          return FadeInUp(delay: delay, child: _BubbleTile(message: messages[i]));
                        },
                      ),
              ),
              if (messages.length <= 1)
                _SuggestionChips(suggestions: suggestions, onTap: _send),
              _InputBar(controller: _msgCtrl, onSend: () => _send(_msgCtrl.text)),
            ],
          ),
          bottomNavigationBar: const AppBottomNav(currentIndex: 2),
        );
      },
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _ChatHeader extends StatelessWidget {
  const _ChatHeader({required this.onClear});
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Container(
      decoration: AppGradients.header(radius: 24, shadowBlur: 16),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 16, 16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white.withValues(alpha: 0.4), width: 2),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.smart_toy_rounded, color: AppColors.white, size: 26),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.assistantTitle, style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w800, fontSize: 18)),
                    Row(
                      children: [
                        Container(width: 7, height: 7, decoration: const BoxDecoration(color: Color(0xFF4ADE80), shape: BoxShape.circle)),
                        const SizedBox(width: 5),
                        Text(t.online, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onClear,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppColors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.refresh_rounded, color: AppColors.white, size: 20),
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
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isBot = message.isBot;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isBot ? MainAxisAlignment.start : MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (isBot) ...[
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(color: AppColors.lightBlue, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: const Icon(Icons.smart_toy_rounded, color: AppColors.accent, size: 18),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: isBot ? AppColors.white : AppColors.primary,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isBot ? 4 : 16),
                  bottomRight: Radius.circular(isBot ? 16 : 4),
                ),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 2))],
              ),
              child: Text(
                message.content,
                style: TextStyle(color: isBot ? const Color(0xFF111827) : AppColors.white, fontSize: 14, height: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Typing indicator ──────────────────────────────────────────────────────────

class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator();

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(color: AppColors.lightBlue, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: const Icon(Icons.smart_toy_rounded, color: AppColors.accent, size: 18),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
                bottomRight: Radius.circular(16),
                bottomLeft: Radius.circular(4),
              ),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (i) {
                return AnimatedBuilder(
                  animation: _ctrl,
                  builder: (_, __) {
                    final offset = ((_ctrl.value * 3 - i) % 1.0).clamp(0.0, 1.0);
                    final bounce = offset < 0.5 ? offset * 2 : (1 - offset) * 2;
                    return Container(
                      margin: EdgeInsets.only(right: i < 2 ? 5 : 0, bottom: bounce * 6),
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: 0.5 + bounce * 0.5), shape: BoxShape.circle),
                    );
                  },
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Suggestion chips ──────────────────────────────────────────────────────────

class _SuggestionChips extends StatelessWidget {
  const _SuggestionChips({required this.suggestions, required this.onTap});
  final List<String> suggestions;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: suggestions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) => GestureDetector(
          onTap: () => onTap(suggestions[i]),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 4)],
            ),
            child: Text(suggestions[i], style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w600, fontSize: 12)),
          ),
        ),
      ),
    );
  }
}

// ── Input bar ─────────────────────────────────────────────────────────────────

class _InputBar extends StatelessWidget {
  const _InputBar({required this.controller, required this.onSend});
  final TextEditingController controller;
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
            onTap: onSend,
            child: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                gradient: AppGradients.primaryButton,
                borderRadius: BorderRadius.circular(14),
                boxShadow: AppGradients.buttonShadow(),
              ),
              child: const Icon(Icons.send_rounded, color: AppColors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
