import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/onboarding_provider.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/buttons.dart';
import '../../shared/widgets/surface/surface.dart';
import '../../shared/widgets/motion.dart';

class _OnboardingPage {
  const _OnboardingPage({
    required this.title,
    required this.body,
    required this.art,
  });

  final String title;
  final String body;

  /// Which vector motif to paint for this page.
  final _OnboardingArt art;
}

enum _OnboardingArt { learn, organise, achieve }

const _pages = [
  _OnboardingPage(
    title: 'Learn',
    body:
        'Your classes, timetable, attendance and results — everything '
        'academic, in one place.',
    art: _OnboardingArt.learn,
  ),
  _OnboardingPage(
    title: 'Organise',
    body:
        'Tasks, assignments, revision plans and a study timer that keep '
        'your semester on track.',
    art: _OnboardingArt.organise,
  ),
  _OnboardingPage(
    title: 'Achieve',
    body:
        'An AI study assistant, flashcards and quizzes that help you '
        'understand — not just memorise.',
    art: _OnboardingArt.achieve,
  ),
];

/// Three-page swipeable onboarding in the surface language. "Get started"
/// marks onboarding complete and moves to the role picker.
///
/// Each page paints original vector artwork with [CustomPaint] — simple
/// geometric academic motifs (graduation cap + open book, checklist +
/// clock, rising bars + star) — set on a surface hero card. No photos,
/// no emoji, no network images. Page transitions run at the onboarding
/// motion token (350ms).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(onboardingProvider.notifier).complete();
    if (mounted) context.go('/role-picker');
  }

  void _next() {
    _controller.nextPage(
      duration: AppMotion.onboarding,
      curve: AppMotion.emphasizedDecelerate,
    );
  }

  void _previous() {
    _controller.previousPage(
      duration: AppMotion.onboarding,
      curve: AppMotion.emphasizedDecelerate,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLast = _page == _pages.length - 1;
    // Standalone route (outside the app shell), so the screen owns its
    // surface scaffold and background.
    return SurfaceScaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: _finish, child: const Text('Skip')),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (index) => setState(() => _page = index),
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTokens.space24,
                    ),
                    // Wave 3b: the page scrolls vertically, so the art +
                    // title + body never overflow at 320dp or at 1.5x
                    // text scale — the content centres when it fits and
                    // scrolls when it does not.
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: FadeSlideIn(
                              key: ValueKey('onboarding-page-$index'),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  // Surface hero card: the vector art floats on
                                  // surface instead of a flat coloured disc.
                                  SurfaceSurface(
                                    padding: const EdgeInsets.all(
                                      AppTokens.space24,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      AppTokens.radiusHero,
                                    ),
                                    child: RepaintBoundary(
                                      child: ExcludeSemantics(
                                        child: CustomPaint(
                                          size: const Size(216, 216),
                                          painter: _OnboardingArtPainter(
                                            art: page.art,
                                            container: theme
                                                .colorScheme
                                                .primaryContainer,
                                            primary: theme.colorScheme.primary,
                                            secondary:
                                                theme.colorScheme.secondary,
                                            tertiary:
                                                theme.colorScheme.tertiary,
                                            surface: theme.colorScheme.surface,
                                            outline: theme.colorScheme.outline,
                                            accent: theme.colorScheme.tertiary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppTokens.space32),
                                  Semantics(
                                    header: true,
                                    child: Text(
                                      page.title,
                                      style: AppTypography.display,
                                    ),
                                  ),
                                  const SizedBox(height: AppTokens.space16),
                                  Text(
                                    page.body,
                                    style: AppTypography.body.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (index) => AnimatedContainer(
                  duration: AppMotion.card,
                  curve: AppMotion.standard,
                  margin: const EdgeInsets.symmetric(
                    horizontal: AppTokens.space4,
                  ),
                  width: _page == index ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _page == index
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outline,
                    borderRadius: BorderRadius.circular(AppTokens.radiusFull),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppTokens.space8),
            Text(
              'Step ${_page + 1} of ${_pages.length}',
              style: AppTypography.caption.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppTokens.space24),
              child: Row(
                children: [
                  if (_page > 0) ...[
                    TextButton(onPressed: _previous, child: const Text('Back')),
                    const SizedBox(width: AppTokens.space8),
                  ],
                  Expanded(
                    child: PrimaryButton(
                      label: isLast ? 'Get started' : 'Next',
                      fullWidth: true,
                      onPressed: isLast ? _finish : _next,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Paints one onboarding motif on a 216×216 canvas.
///
/// All shapes are drawn from the theme colours passed in, so the artwork
/// stays correct in light and dark themes. Nothing here is an image asset.
class _OnboardingArtPainter extends CustomPainter {
  _OnboardingArtPainter({
    required this.art,
    required this.container,
    required this.primary,
    required this.secondary,
    required this.tertiary,
    required this.surface,
    required this.outline,
    required this.accent,
  });

  final _OnboardingArt art;
  final Color container;
  final Color primary;
  final Color secondary;
  final Color tertiary;
  final Color surface;
  final Color outline;
  final Color accent;

  Paint _fill(Color color) => Paint()
    ..color = color
    ..style = PaintingStyle.fill;

  Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    // Shared backdrop: a soft disc the motif sits on.
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      100,
      _fill(container),
    );
    switch (art) {
      case _OnboardingArt.learn:
        _paintLearn(canvas, size);
      case _OnboardingArt.organise:
        _paintOrganise(canvas, size);
      case _OnboardingArt.achieve:
        _paintAchieve(canvas, size);
    }
  }

  /// Graduation cap above an open book.
  void _paintLearn(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    // Open book: two page shapes meeting at the spine.
    final leftPage = Path()
      ..moveTo(center.dx - 62, 128)
      ..quadraticBezierTo(center.dx - 30, 116, center.dx, 126)
      ..lineTo(center.dx, 158)
      ..quadraticBezierTo(center.dx - 30, 148, center.dx - 62, 160)
      ..close();
    final rightPage = Path()
      ..moveTo(center.dx + 62, 128)
      ..quadraticBezierTo(center.dx + 30, 116, center.dx, 126)
      ..lineTo(center.dx, 158)
      ..quadraticBezierTo(center.dx + 30, 148, center.dx + 62, 160)
      ..close();
    canvas.drawPath(leftPage, _fill(surface));
    canvas.drawPath(rightPage, _fill(surface));
    canvas.drawPath(leftPage, _stroke(outline, 2));
    canvas.drawPath(rightPage, _stroke(outline, 2));
    // Text lines on each page.
    canvas.drawLine(
      const Offset(60, 136),
      const Offset(94, 136),
      _stroke(outline, 2),
    );
    canvas.drawLine(
      const Offset(122, 136),
      const Offset(156, 136),
      _stroke(outline, 2),
    );
    canvas.drawLine(
      const Offset(122, 146),
      const Offset(148, 146),
      _stroke(outline, 2),
    );
    canvas.drawLine(
      const Offset(60, 146),
      const Offset(86, 146),
      _stroke(outline, 2),
    );
    // Graduation cap: diamond board + band + tassel.
    final board = Path()
      ..moveTo(center.dx, 44)
      ..lineTo(center.dx + 56, 68)
      ..lineTo(center.dx, 92)
      ..lineTo(center.dx - 56, 68)
      ..close();
    canvas.drawPath(board, _fill(primary));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(center.dx, 96), width: 44, height: 14),
        const Radius.circular(4),
      ),
      _fill(secondary),
    );
    canvas.drawLine(
      Offset(center.dx + 56, 68),
      Offset(center.dx + 56, 96),
      _stroke(primary, 3),
    );
    canvas.drawCircle(Offset(center.dx + 56, 102), 5, _fill(tertiary));
  }

  /// Checklist card with a clock.
  void _paintOrganise(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    // Card.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: 128, height: 128),
        const Radius.circular(16),
      ),
      _fill(surface),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: 128, height: 128),
        const Radius.circular(16),
      ),
      _stroke(outline, 2),
    );
    // Three checklist rows: check circle + line.
    for (var i = 0; i < 3; i++) {
      final y = center.dy - 36 + i * 32;
      final checked = i < 2;
      canvas.drawCircle(
        Offset(center.dx - 40, y),
        10,
        _fill(checked ? primary : container),
      );
      if (checked) {
        canvas.drawPath(
          Path()
            ..moveTo(center.dx - 45, y)
            ..lineTo(center.dx - 41, y + 4)
            ..lineTo(center.dx - 34, y - 4),
          _stroke(surface, 2),
        );
      }
      canvas.drawLine(
        Offset(center.dx - 22, y),
        Offset(center.dx + 34, y),
        _stroke(outline, 3),
      );
    }
    // Clock overlapping the card's top-right corner.
    final clockCenter = Offset(center.dx + 52, center.dy - 52);
    canvas.drawCircle(clockCenter, 22, _fill(tertiary));
    canvas.drawCircle(clockCenter, 22, _stroke(surface, 2));
    canvas.drawLine(
      clockCenter,
      clockCenter + const Offset(0, -11),
      _stroke(surface, 2),
    );
    canvas.drawLine(
      clockCenter,
      clockCenter + const Offset(8, 0),
      _stroke(surface, 2),
    );
  }

  /// Rising bars with a star above the tallest.
  void _paintAchieve(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final barColors = [secondary, tertiary, primary];
    final barHeights = [44.0, 68.0, 92.0];
    for (var i = 0; i < 3; i++) {
      final x = center.dx - 58 + i * 44;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, center.dy + 46 - barHeights[i], 28, barHeights[i]),
          const Radius.circular(6),
        ),
        _fill(barColors[i]),
      );
    }
    // Baseline.
    canvas.drawLine(
      Offset(center.dx - 66, center.dy + 46),
      Offset(center.dx + 66, center.dy + 46),
      _stroke(outline, 3),
    );
    // Star above the tallest bar.
    _paintStar(
      canvas,
      Offset(center.dx + 44, center.dy - 52),
      26,
      _fill(accent),
    );
    // Small accent dots.
    canvas.drawCircle(
      Offset(center.dx - 62, center.dy - 44),
      5,
      _fill(tertiary),
    );
    canvas.drawCircle(
      Offset(center.dx + 66, center.dy - 8),
      4,
      _fill(secondary),
    );
  }

  void _paintStar(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? radius : radius * 0.45;
      final angle = -math.pi / 2 + i * math.pi / 5;
      final point = center + Offset(math.cos(angle) * r, math.sin(angle) * r);
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_OnboardingArtPainter oldDelegate) {
    return oldDelegate.art != art ||
        oldDelegate.container != container ||
        oldDelegate.primary != primary ||
        oldDelegate.surface != surface;
  }
}
