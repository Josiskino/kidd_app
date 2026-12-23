import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import '../../config/theme/design_tokens.dart';
import '../../core/providers/onboarding/app_entry_provider.dart';

class StarterScreen extends ConsumerStatefulWidget {
  const StarterScreen({super.key});

  @override
  ConsumerState<StarterScreen> createState() => _StarterScreenState();
}

class _StarterScreenState extends ConsumerState<StarterScreen> {
  static const double _completeThreshold = 0.72;

  double _dragProgress = 0;
  bool _backdropReady = false;

  void _startAfterBackdropFrame() {
    if (_backdropReady) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_backdropReady) setState(() => _backdropReady = true);
    });
  }

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: [SystemUiOverlay.bottom],
    );
  }

  @override
  void dispose() {
    _restoreSystemOverlays();
    super.dispose();
  }

  void _complete() {
    _restoreSystemOverlays();
    ref.read(appEntryProvider.notifier).completeStarter();
  }

  void _restoreSystemOverlays() {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
  }

  void _handleDragUpdate(DragUpdateDetails details, double maxDistance) {
    if (maxDistance <= 0) return;
    setState(() {
      _dragProgress = (_dragProgress + details.delta.dx / maxDistance).clamp(
        0,
        1,
      );
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    if (_dragProgress >= _completeThreshold) {
      _complete();
      return;
    }

    setState(() => _dragProgress = 0);
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final shortestSide = mediaQuery.size.shortestSide;

    return Scaffold(
      backgroundColor: CupertinoColors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image(
            frameBuilder: (context, child, frame, _) {
              if (frame != null) _startAfterBackdropFrame();
              return child;
            },
            errorBuilder: (context, error, stack) {
              _startAfterBackdropFrame();
              return const SizedBox.expand();
            },
            image: const AssetImage('assets/images/starter_anime_collage.png'),
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 100,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x66080716), Color(0x00080716)],
                ),
              ),
            ),
          ),
          // Anchor the fade to the copy so tall screens reveal more artwork.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: math.min(
              mediaQuery.size.height,
              480 + math.max(0.0, mediaQuery.padding.bottom - 44),
            ),
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x00080716),
                    Color(0x30080716),
                    Color(0xA6080716),
                    Color(0xC8080716),
                    Color(0xA6080716),
                  ],
                  stops: [0, 0.20, 0.43, 0.66, 1],
                ),
              ),
            ),
          ),
          SafeArea(
            minimum: const EdgeInsets.fromLTRB(32, 18, 32, 44),
            child: Column(
              children: [
                const _StarterStatusBar(),
                Expanded(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: SingleChildScrollView(
                      child: _StarterCopy(ready: _backdropReady),
                    ),
                  ),
                ),
                SizedBox(height: shortestSide < 360 ? 20 : 28),
                FractionallySizedBox(
                  widthFactor: shortestSide < 390 ? 0.92 : 0.82,
                  child: _SwipeStartControl(
                    progress: _dragProgress,
                    onTap: _complete,
                    onDragUpdate: _handleDragUpdate,
                    onDragEnd: _handleDragEnd,
                    onCancel: () => setState(() => _dragProgress = 0),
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

class _StarterCopy extends StatelessWidget {
  const _StarterCopy({required this.ready});

  final bool ready;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).shortestSide;
    final titleSize = (width * 0.135).clamp(40.0, 58.0);
    final theme = Theme.of(context).textTheme;
    const shadows = [
      Shadow(color: Color(0x99000000), offset: Offset(0, 2), blurRadius: 8),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          label: 'Ready for adventure?',
          excludeSemantics: true,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              children: [
                _StarterEntrance(
                  ready: ready,
                  child: Text(
                    'Ready for',
                    style: theme.headlineLarge?.copyWith(
                      fontFamily: 'Fredoka',
                      color: Colors.white,
                      shadows: shadows,
                      fontSize: titleSize * 0.72,
                      height: 1.1,
                      letterSpacing: 0,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                _StarterEntrance(
                  ready: ready,
                  delay: DesignTokens.motionNormal,
                  bounce: true,
                  child: Text(
                    'adventure?',
                    style: theme.headlineLarge?.copyWith(
                      fontFamily: 'Fredoka',
                      color: const Color(0xFFFFD866),
                      shadows: shadows,
                      fontSize: titleSize,
                      height: 1.06,
                      letterSpacing: 0.3,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        _StarterEntrance(
          ready: ready,
          delay: DesignTokens.motionNormal * 2,
          child: Text(
            'Meet robots and dragons\nin cartoons and anime.',
            textAlign: TextAlign.center,
            style: theme.bodyLarge?.copyWith(
              fontFamily: 'Nunito',
              color: const Color(0xFFF5F4FA),
              shadows: shadows,
              fontSize: (width * 0.043).clamp(14.0, 17.0),
              height: 1.4,
              letterSpacing: 0,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _StarterEntrance extends StatelessWidget {
  const _StarterEntrance({
    required this.ready,
    required this.child,
    this.delay = Duration.zero,
    this.bounce = false,
  });

  final Widget child;
  final bool ready;
  final Duration delay;
  final bool bounce;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;

    // Give the native splash time to clear after the poster grid is painted.
    final leadIn = DesignTokens.motionNormal + delay;
    final duration = leadIn + DesignTokens.motionSlow + DesignTokens.motionFast;
    final start = leadIn.inMilliseconds / duration.inMilliseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: ready ? 1.0 : 0.0),
      duration: duration,
      child: child,
      builder: (context, time, child) {
        final progress = Interval(start, 1).transform(time);
        final fade = DesignTokens.curveEmphasized.transform(progress);
        final lift = bounce ? Curves.easeOutBack.transform(progress) : fade;
        return Opacity(
          opacity: fade,
          child: Transform.translate(
            offset: Offset(0, (1 - lift) * (bounce ? 24 : 12)),
            child: bounce
                ? Transform.scale(scale: 0.82 + 0.18 * lift, child: child)
                : child,
          ),
        );
      },
    );
  }
}

class _StarterStatusBar extends StatelessWidget {
  const _StarterStatusBar();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Text(
          '12:45',
          style: TextStyle(
            color: CupertinoColors.white,
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: 0,
          ),
        ),
        Spacer(),
        Icon(CupertinoIcons.wifi, color: CupertinoColors.white, size: 18),
        SizedBox(width: 8),
        Icon(
          CupertinoIcons.battery_100,
          color: CupertinoColors.white,
          size: 24,
        ),
      ],
    );
  }
}

class _SwipeStartControl extends StatelessWidget {
  const _SwipeStartControl({
    required this.progress,
    required this.onTap,
    required this.onDragUpdate,
    required this.onDragEnd,
    required this.onCancel,
  });

  final double progress;
  final VoidCallback onTap;
  final void Function(DragUpdateDetails, double) onDragUpdate;
  final GestureDragEndCallback onDragEnd;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFFFD866);
    const size = 56.0;
    const inset = 7.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final travel = math.max(1.0, constraints.maxWidth - size - 2 * inset);
        return Semantics(
          button: true,
          label: 'Slide to start',
          onTap: onTap,
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            onHorizontalDragUpdate: (details) => onDragUpdate(details, travel),
            onHorizontalDragEnd: onDragEnd,
            onHorizontalDragCancel: onCancel,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(36),
                gradient: const LinearGradient(
                  colors: [Color(0xFF35275F), Color(0xFF171938)],
                ),
                border: Border.all(color: const Color(0x887B79B6), width: 1.5),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x55000000),
                    blurRadius: 16,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: progress),
                duration:
                    progress == 0 && !MediaQuery.disableAnimationsOf(context)
                    ? const Duration(milliseconds: 280)
                    : Duration.zero,
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  final dx = travel * value;
                  return SizedBox(
                    height: size + 2 * inset,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          right: inset,
                          width: size,
                          child: Transform.scale(
                            scale: 1 + value * .35,
                            child: const Icon(
                              Icons.star_rounded,
                              color: gold,
                              size: 32,
                              shadows: [
                                Shadow(
                                  color: Color(0x99FFAE32),
                                  blurRadius: 14,
                                ),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 35,
                          right: 35,
                          child: Opacity(
                            opacity: (value * 5).clamp(0, 1),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: List.generate(
                                13,
                                (index) => Icon(
                                  index % 4 == 0
                                      ? Icons.auto_awesome
                                      : Icons.circle,
                                  color: index / 12 < value
                                      ? gold
                                      : Colors.white38,
                                  size: index % 4 == 0 ? 12 : 4,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 70, right: 58),
                          child: Opacity(
                            opacity: (1 - value * 5).clamp(0, 1),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    'Slide to start',
                                    style: TextStyle(
                                      fontFamily: 'Nunito',
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                  if (constraints.maxWidth >= 250) ...[
                                    const SizedBox(width: 6),
                                    const Icon(
                                      Icons.keyboard_double_arrow_right_rounded,
                                      color: Color(0xFFBDB4EA),
                                      size: 22,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: inset + dx,
                          child: Container(
                            height: size,
                            width: size,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xFFFF9152),
                                  Color(0xFFFF394E),
                                  Color(0xFFDA2047),
                                ],
                              ),
                              border: Border.all(
                                color: const Color(0x88FFD2AE),
                                width: 1.5,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x77FF4455),
                                  blurRadius: 12,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Transform.rotate(
                              angle: math.pi / 4 * value,
                              child: const Icon(
                                Icons.rocket_launch_rounded,
                                color: Colors.white,
                                size: 29,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
