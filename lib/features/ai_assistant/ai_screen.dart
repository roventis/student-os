import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/demo_banner.dart'; // ResponsiveBody only.
import '../../shared/widgets/motion.dart';
import '../../shared/widgets/surface/surface.dart';

/// AI Study Assistant — Phase 1 placeholder chat.
///
/// The AI backend is NOT connected in Phase 1. Replies are canned local
/// demo responses chosen by keyword. The assistant never fabricates
/// grades, attendance, examination dates or fee records: questions about
/// official records get a refusal that points at the real record screens.
///
/// The canned-reply logic below is unchanged from Phase 1 — only the
/// presentation changed (surface bubbles, suggestion chips, typing
/// indicator, surface input bar). The demo-only status is shown
/// prominently at the top and repeated under the input.
class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _messages = <({bool fromUser, String text})>[
    (
      fromUser: false,
      text:
          'Hi, I\'m your study assistant (demo). Ask me to explain a '
          'concept, build a revision plan, or make practice questions.',
    ),
  ];

  /// Shown while the canned reply is being "composed".
  bool _typing = false;

  static const _officialRecordWords = [
    'grade',
    'grades',
    'mark',
    'marks',
    'attendance',
    'fee',
    'fees',
    'exam date',
    'result',
  ];

  static const _suggestions = [
    'Explain photosynthesis',
    'Binary trees',
    'Make a revision plan',
    'Give me a practice question',
  ];

  String _cannedReply(String input) {
    final lower = input.toLowerCase();
    if (_officialRecordWords.any(lower.contains)) {
      return 'I can\'t access official records in this demo — grades, '
          'attendance, exam dates and fees live on their own screens, and '
          'I never invent them. Check your dashboard for the demo values.';
    }
    if (lower.contains('photosynthesis')) {
      return 'Photosynthesis (demo answer): plants convert sunlight, water '
          'and carbon dioxide into glucose and oxygen, mostly in the '
          'chlorophyll of leaves. Light reactions split water and release '
          'oxygen; the Calvin cycle then fixes carbon into sugars.';
    }
    if (lower.contains('revision') || lower.contains('study plan')) {
      return 'A simple revision plan (demo): 1) list this week\'s topics, '
          '2) study each in 25-minute focused blocks, 3) test yourself '
          'from memory at the end of each block, 4) review mistakes the '
          'next morning. Tell me a subject and I\'ll sketch the days.';
    }
    if (lower.contains('binary tree') || lower.contains('data structure')) {
      return 'Binary trees (demo answer): a tree where each node has at most '
          'two children — left and right. In-order traversal visits left, '
          'node, right, which yields sorted order for a binary search tree.';
    }
    if (lower.contains('practice') || lower.contains('quiz')) {
      return 'Practice question (demo): What is the time complexity of '
          'binary search on a sorted array of n elements? Answer: O(log n) '
          '— each step halves the search space.';
    }
    return 'Demo reply: I\'m a local placeholder in Phase 1 — the real AI '
        'backend connects in Phase 8. Try asking about photosynthesis, '
        'binary trees, a revision plan, or a practice question.';
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty || _typing) return;
    final reply = _cannedReply(text);
    setState(() {
      _messages.add((fromUser: true, text: text));
      _typing = true;
    });
    _controller.clear();
    _scrollToBottom();
    // The reply is local and instant, but a short typing pause reads as a
    // conversation instead of an echo. The indicator is removed with the
    // reply, so no animation runs forever.
    Future<void>.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      setState(() {
        _typing = false;
        _messages.add((fromUser: false, text: reply));
      });
      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  Future<void> _confirmClearChat() async {
    final confirmed = await SurfaceDialog.show<bool>(
      context,
      title: const Text('Clear chat?'),
      content: const Text(
        'All messages in this demo chat will be removed. The greeting '
        'will be shown again.',
      ),
      semanticLabel: 'Clear chat?',
      actions: [
        TextButton(
          onPressed: () =>
              Navigator.of(context, rootNavigator: true).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(true),
          child: const Text('Clear'),
        ),
      ],
    );
    if (confirmed == true && mounted) {
      setState(() {
        _messages
          ..clear()
          ..add((
            fromUser: false,
            text:
                'Hi, I\'m your study assistant (demo). Ask me to explain a '
                'concept, build a revision plan, or make practice questions.',
          ));
        _typing = false;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Inside the app shell: transparent so the shell's surface background
    // shows through the surface bubbles and input bar.
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: SurfaceAppBar(
        title: const Text('AI Study Assistant'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            tooltip: 'Clear chat',
            onPressed: _confirmClearChat,
          ),
        ],
      ),
      body: ResponsiveBody(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.space16,
          AppTokens.space16,
          AppTokens.space16,
          AppTokens.space8,
        ),
        child: Column(
          children: [
            // Demo-only indicator: surface strip with an error-coloured
            // edge and icon — the demo status is never shown by colour
            // alone, and the text stays onSurface for AA contrast.
            SurfaceSurface(
              variant: SurfaceVariant.secondary,
              borderColor: theme.colorScheme.error,
              padding: const EdgeInsets.all(AppTokens.space12),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: theme.colorScheme.error,
                    semanticLabel: 'Demo only',
                  ),
                  const SizedBox(width: AppTokens.space8),
                  Expanded(
                    child: Text(
                      // Wave 4: kept short on purpose — the full sentence
                      // ("…answers are local demo responses, not live AI")
                      // made this strip 296px tall at 320dp / 1.5x text
                      // and overflowed the screen's fixed column by 308px
                      // in the test font (and ~40px in Roboto). The
                      // meaning is unchanged, and the asserted prefix
                      // ("AI backend not connected in Phase 1") is kept.
                      'AI backend not connected in Phase 1 — demo answers '
                      'only.',
                      style: AppTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Wave 4: NO generic DemoBanner here. The error-edged strip
            // above is this screen's demo indicator (same signal, more
            // specific); a second banner cost ~55-75px of the screen's
            // fixed column and overflowed it at 320dp / 1.5x text.
            // See design-system §D.24 for the recorded exception.
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                itemCount: _messages.length + (_typing ? 1 : 0),
                itemBuilder: (context, index) {
                  if (_typing && index == _messages.length) {
                    return const Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.only(bottom: AppTokens.space8),
                        child: _TypingIndicator(),
                      ),
                    );
                  }
                  final message = _messages[index];
                  return _MessageBubble(
                    fromUser: message.fromUser,
                    text: message.text,
                  );
                },
              ),
            ),
            const SizedBox(height: AppTokens.space8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _suggestions
                    .map(
                      (chip) => Padding(
                        padding: const EdgeInsets.only(right: AppTokens.space8),
                        child: ActionChip(
                          label: Text(chip),
                          onPressed: _typing
                              ? null
                              : () {
                                  _controller.text = chip;
                                  _send();
                                },
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: AppTokens.space8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: SurfaceSurface(
                    variant: SurfaceVariant.secondary,
                    padding: EdgeInsets.zero,
                    borderRadius: BorderRadius.circular(AppTokens.radiusInput),
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        hintText: 'Ask a study question…',
                        hintStyle: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppTokens.space16,
                          vertical: AppTokens.space12,
                        ),
                      ),
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                ),
                const SizedBox(width: AppTokens.space8),
                IconButton.filled(
                  onPressed: _send,
                  icon: const Icon(Icons.send),
                  tooltip: 'Send message',
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space8),
            const _AiDisclaimer(),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.fromUser, required this.text});

  final bool fromUser;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (fromUser) {
      // User messages keep the opaque primary fill (a solid bubble, not
      // a surface surface) so the onPrimary text keeps its full contrast.
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 480),
          margin: const EdgeInsets.only(bottom: AppTokens.space8),
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space12,
            vertical: AppTokens.space12,
          ),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(AppTokens.radiusM),
              topRight: Radius.circular(AppTokens.radiusS),
              bottomLeft: Radius.circular(AppTokens.radiusM),
              bottomRight: Radius.circular(AppTokens.radiusM),
            ),
          ),
          child: Text(
            text,
            style: AppTypography.body.copyWith(
              color: theme.colorScheme.onPrimary,
            ),
          ),
        ),
      );
    }
    // Assistant messages are surface surface panels with the assistant
    // avatar chip beside them.
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.space8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.auto_awesome_outlined,
              size: 18,
              color: theme.colorScheme.primary,
              semanticLabel: 'Assistant',
            ),
          ),
          const SizedBox(width: AppTokens.space8),
          Flexible(
            child: SurfacePanel(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space12,
                vertical: AppTokens.space12,
              ),
              child: Text(text, style: AppTypography.body),
            ),
          ),
        ],
      ),
    );
  }
}

/// Three animated dots shown while the canned reply is being composed.
/// Mounted only while typing, so the animation stops with the reply.
/// When reduced motion is on ([motionEnabled] false — system setting or
/// the app's reduced-motion preference), the dots render statically and
/// the controller never repeats.
class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator();

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _animate = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate = motionEnabled(context);
    if (animate != _animate) {
      _animate = animate;
      if (_animate) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: 'Assistant is typing',
      child: SurfacePanel(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space16,
          vertical: AppTokens.space12,
        ),
        child: _animate
            ? AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(3, (index) {
                      final phase = (_controller.value * 3 - index * 0.33)
                          .clamp(0.0, 1.0);
                      final opacity =
                          0.35 +
                          0.65 * (1 - (phase - 0.5).abs() * 2).clamp(0.0, 1.0);
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTokens.space4,
                        ),
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.onSurfaceVariant
                                .withValues(alpha: opacity),
                            shape: BoxShape.circle,
                          ),
                        ),
                      );
                    }),
                  );
                },
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(3, (index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTokens.space4,
                    ),
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.onSurfaceVariant,
                        shape: BoxShape.circle,
                      ),
                    ),
                  );
                }),
              ),
      ),
    );
  }
}

class _AiDisclaimer extends StatelessWidget {
  const _AiDisclaimer();

  @override
  Widget build(BuildContext context) {
    return Text(
      // Wave 4: one short line — the longer form ("…never states
      // grades, attendance, exam dates or fees") wrapped to 7 lines at
      // 320dp / 1.5x text and helped overflow the fixed column. The
      // strip above already carries the full demo explanation.
      'Demo responses only.',
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      textAlign: TextAlign.center,
    );
  }
}
