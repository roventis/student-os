import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

/// Returns false when the platform requests reduced motion
/// (`MediaQuery.disableAnimations`). Every entrance animation in the app
/// must check this and skip instantly to its final state when false.
bool motionEnabled(BuildContext context) =>
    !MediaQuery.of(context).disableAnimations;

/// Fades a child in while sliding it up slightly (12dp), over
/// [AppMotion.screen] with the emphasized-decelerate curve.
///
/// Only transform and opacity are animated, never width/height. When
/// reduced motion is on, the child renders immediately with no animation.
/// The controller is disposed in [State.dispose].
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = const Offset(0, 12),
  });

  final Widget child;

  /// Delay before the entrance starts (used by [StaggeredEntrance]).
  final Duration delay;

  /// Starting slide offset; the child ends at [Offset.zero].
  final Offset offset;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppMotion.screen);
    final curved = CurvedAnimation(
      parent: _controller,
      curve: AppMotion.emphasizedDecelerate,
    );
    _opacity = curved;
    _slide = Tween<Offset>(
      begin: widget.offset,
      end: Offset.zero,
    ).animate(curved);
    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!motionEnabled(context)) return widget.child;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _opacity.value,
          child: Transform.translate(offset: _slide.value, child: child),
        );
      },
      child: widget.child,
    );
  }
}

/// Staggers a short list of children with [FadeSlideIn], stepping
/// [AppMotion.staggerStep] per child. Delays are capped so the last child's
/// delay plus [AppMotion.screen] never exceeds [AppMotion.staggerBudget]
/// (480ms total, under the 500ms ceiling).
///
/// Our stagger values are a design decision, not M3 values — M3 publishes
/// no stagger timings. Never use this on lists the user scrolls repeatedly
/// (tasks, schedule, notifications); entrance animation on every rebuild
/// is noise. Dashboard hero groups only.
class StaggeredEntrance extends StatelessWidget {
  const StaggeredEntrance({
    super.key,
    required this.children,
    this.staggerStep = AppMotion.staggerStep,
  });

  final List<Widget> children;
  final Duration staggerStep;

  Duration _delayFor(int index) {
    final maxDelay = AppMotion.staggerBudget - AppMotion.screen;
    final delay = Duration(milliseconds: index * staggerStep.inMilliseconds);
    return delay <= maxDelay ? delay : maxDelay;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < children.length; i++)
          FadeSlideIn(delay: _delayFor(i), child: children[i]),
      ],
    );
  }
}
