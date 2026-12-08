import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../shared/widgets/demo_banner.dart';

/// AI Study Assistant — Phase 1 placeholder chat.
///
/// The AI backend is NOT connected in Phase 1. Replies are canned local
/// demo responses chosen by keyword. The assistant never fabricates
/// grades, attendance, examination dates or fee records: questions about
/// official records get a refusal that points at the real record screens.
class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final _controller = TextEditingController();
  final _messages = <({bool fromUser, String text})>[
    (
      fromUser: false,
      text:
          'Hi, I\'m your study assistant (demo). Ask me to explain a '
          'concept, build a revision plan, or make practice questions.',
    ),
  ];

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
    if (text.isEmpty) return;
    setState(() {
      _messages.add((fromUser: true, text: text));
      _messages.add((fromUser: false, text: _cannedReply(text)));
    });
    _controller.clear();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('AI Study Assistant')),
      body: ResponsiveBody(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.space16,
          AppTokens.space16,
          AppTokens.space16,
          AppTokens.space8,
        ),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppTokens.space12),
              decoration: BoxDecoration(
                color: theme.colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(AppTokens.radiusM),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: theme.colorScheme.onErrorContainer,
                  ),
                  const SizedBox(width: AppTokens.space8),
                  Expanded(
                    child: Text(
                      'AI backend not connected in Phase 1 — answers are '
                      'local demo responses, not live AI.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onErrorContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTokens.space12),
            const DemoBanner(),
            const SizedBox(height: AppTokens.space12),
            Expanded(
              child: ListView.builder(
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final message = _messages[index];
                  final alignment = message.fromUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft;
                  return Align(
                    alignment: alignment,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 480),
                      margin: const EdgeInsets.only(bottom: AppTokens.space8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTokens.space12,
                        vertical: AppTokens.space12,
                      ),
                      decoration: BoxDecoration(
                        color: message.fromUser
                            ? theme.colorScheme.primary
                            : theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(AppTokens.radiusM),
                      ),
                      child: Text(
                        message.text,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: message.fromUser
                              ? theme.colorScheme.onPrimary
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppTokens.space8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Ask a study question…',
                    ),
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                  ),
                ),
                const SizedBox(width: AppTokens.space8),
                FilledButton(
                  onPressed: _send,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(
                      AppTokens.minTouchTarget,
                      AppTokens.minTouchTarget,
                    ),
                    padding: EdgeInsets.zero,
                    shape: const CircleBorder(),
                  ),
                  child: const Icon(Icons.send),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space8),
            Wrap(
              spacing: AppTokens.space8,
              children:
                  [
                        'Explain photosynthesis',
                        'Binary trees',
                        'Make a revision plan',
                        'Give me a practice question',
                      ]
                      .map(
                        (chip) => ActionChip(
                          label: Text(chip),
                          onPressed: () {
                            _controller.text = chip;
                            _send();
                          },
                        ),
                      )
                      .toList(),
            ),
            const SizedBox(height: AppTokens.space8),
            const _AiDisclaimer(),
          ],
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
      'Demo responses only. The assistant never states grades, attendance, '
      'exam dates or fees.',
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      textAlign: TextAlign.center,
    );
  }
}
