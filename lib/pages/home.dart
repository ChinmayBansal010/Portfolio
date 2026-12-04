// pages/home.dart
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:portfolio/constants/colors.dart';
import 'package:portfolio/constants/frosted_header.dart';
import 'package:portfolio/constants/nav_items.dart';
import 'package:portfolio/constants/navigation_helper.dart';
import 'package:portfolio/constants/size.dart';
import 'package:portfolio/widgets/contact.dart';
import 'package:portfolio/widgets/drawer_mobile.dart';
import 'package:portfolio/widgets/footer.dart';
import 'package:portfolio/widgets/header_desktop.dart';
import 'package:portfolio/widgets/header_mobile.dart';
import 'package:portfolio/widgets/main.dart';
import 'package:portfolio/widgets/project.dart';
import 'package:portfolio/widgets/skill.dart';

double _easeInOutCubic(double t) {
  t = t.clamp(0.0, 1.0);
  return t < 0.5 ? 4 * t * t * t : 1 - pow(-2 * t + 2, 3) / 2;
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with TickerProviderStateMixin {
  final scaffoldKey = GlobalKey<ScaffoldState>();
  final scrollController = ScrollController();
  final List<GlobalKey> navbarKeys = List.generate(navTitles.length, (_) => GlobalKey());
  final ValueNotifier<int> _currentActiveNavIndex = ValueNotifier<int>(0);
  bool _isScrollingProgrammatically = false;

  late final AnimationController _bootProgress;
  late final AnimationController _reveal;
  bool _revealStarted = false;
  bool _splashDone = false;


  static const _contentReadyDelay = Duration(milliseconds: 900);
  static const _revealLength = Duration(milliseconds: 700);

  @override
  void initState() {
    super.initState();
    scrollController.addListener(_onScroll);

    _bootProgress = AnimationController(vsync: this, duration: const Duration(milliseconds: 850))..forward();
    _reveal = AnimationController(vsync: this, duration: _revealLength);


    Future.delayed(_contentReadyDelay, () async {
      if (!mounted) return;
      setState(() => _revealStarted = true);
      await _reveal.forward();
      if (!mounted) return;
      setState(() => _splashDone = true);
    });
  }

  void _onScroll() {
    if (!mounted || _isScrollingProgrammatically || !_splashDone) return;
    if (!scrollController.hasClients || !scrollController.position.hasContentDimensions) return;

    final maxScroll = scrollController.position.maxScrollExtent;
    final viewportHeight = MediaQuery.sizeOf(context).height;
    const activationLine = 130.0;
    int detectedActiveIndex = _currentActiveNavIndex.value;
    if (scrollController.offset <= 24) {
      detectedActiveIndex = 0;
    } else if (scrollController.offset >= maxScroll - 80) {
      detectedActiveIndex = navbarKeys.length - 1;
    } else {
      double bestScore = double.infinity;
      for (int i = 0; i < navbarKeys.length; i++) {
        final keyContext = navbarKeys[i].currentContext;
        if (keyContext == null) continue;
        final renderBox = keyContext.findRenderObject() as RenderBox;
        final position = renderBox.localToGlobal(Offset.zero);
        final sectionTop = position.dy;
        final sectionBottom = sectionTop + renderBox.size.height;
        if (i == navbarKeys.length - 1 && sectionTop <= viewportHeight * 0.55) {
          detectedActiveIndex = i;
          break;
        }
        if (sectionBottom <= activationLine - 24) continue;
        final score = (sectionTop - activationLine).abs();
        if (score < bestScore) {
          bestScore = score;
          detectedActiveIndex = i;
        }
      }
    }
    if (_currentActiveNavIndex.value != detectedActiveIndex) {
      _currentActiveNavIndex.value = detectedActiveIndex;
    }
  }

  Future<void> _navigateToSection(int navIndex) async {
    if (!_splashDone) return;
    _isScrollingProgrammatically = true;
    _currentActiveNavIndex.value = navIndex;
    await NavigationHelper.scrollToSection(context: context, navIndex: navIndex, navbarKeys: navbarKeys);
    await Future.delayed(const Duration(milliseconds: 650));
    if (mounted) _isScrollingProgrammatically = false;
  }

  @override
  void dispose() {
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    _currentActiveNavIndex.dispose();
    _bootProgress.dispose();
    _reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= kMinDesktopWidth;
        return Scaffold(
          key: scaffoldKey,
          backgroundColor: AppColors.background,
          endDrawer: isDesktop
              ? null
              : DrawerMobile(
            onNavItemTap: (int navIndex) {
              scaffoldKey.currentState?.closeEndDrawer();
              _navigateToSection(navIndex);
            },
          ),
          body: Stack(
            children: [
              Positioned.fill(child: const _DeepSpaceWash()),
              Positioned.fill(child: _NebulaBackground(scrollController: scrollController)),
              Positioned.fill(
                child: _CinematicStarField(
                  scrollController: scrollController,
                  particleCount: isDesktop ? 110 : 55,
                ),
              ),

              Positioned.fill(
                child: IgnorePointer(
                  ignoring: !_splashDone,
                  child: AnimatedBuilder(
                    animation: _reveal,
                    builder: (context, child) => Opacity(
                      opacity: Curves.easeIn.transform(_reveal.value),
                      child: child,
                    ),
                    child: SingleChildScrollView(
                      controller: scrollController,
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        children: [
                          SizedBox(height: isDesktop ? 104 : 92, key: navbarKeys[0]),
                          MainSection(navbarKeys: navbarKeys, scrollController: scrollController),
                          const _PlanetTransition(number: '01', label: 'CAPABILITIES', title: 'The toolkit', accent: Color(0xFF70C7C0)),
                          _PlanetEnvironment(variant: 0, child: SkillSection(navbarKey: navbarKeys[1])),
                          const _PlanetTransition(number: '02', label: 'SELECTED WORK', title: 'Built and shipped', accent: Color(0xFF9AABF5)),
                          _PlanetEnvironment(variant: 1, child: ProjectSection(navbarKey: navbarKeys[2])),
                          const _PlanetTransition(number: '03', label: 'CONTACT', title: 'Start a conversation', accent: Color(0xFFD2B18A)),
                          _PlanetEnvironment(variant: 2, child: GetInTouchSection(navbarKey: navbarKeys[3])),
                          const SizedBox(height: 16),
                          const Footer(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              if (!_splashDone)
                Positioned.fill(
                  child: IgnorePointer(
                    ignoring: _revealStarted,
                    child: AnimatedBuilder(
                      animation: _reveal,
                      builder: (context, child) {
                        final fade = 1.0 - Curves.easeIn.transform(_reveal.value);
                        return Opacity(opacity: fade, child: child);
                      },
                      child: _SplashContent(progress: _bootProgress),
                    ),
                  ),
                ),

              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: AnimatedBuilder(
                  animation: _reveal,
                  builder: (context, child) => Opacity(
                    opacity: Curves.easeIn.transform(_reveal.value),
                    child: IgnorePointer(ignoring: !_splashDone, child: child),
                  ),
                  child: FrostedHeaderWrapper(
                    backgroundColor: AppColors.background,
                    backgroundAlpha: 88,
                    blurSigma: 24,
                    enableBorder: true,
                    height: isDesktop ? 94 : 84,
                    child: ValueListenableBuilder<int>(
                      valueListenable: _currentActiveNavIndex,
                      builder: (context, activeIndex, _) => isDesktop
                          ? HeaderDesktop(onNavMenuTap: _navigateToSection, activeIndex: activeIndex)
                          : HeaderMobile(
                        onLogoTap: () => _navigateToSection(0),
                        onMenuTap: () => scaffoldKey.currentState?.openEndDrawer(),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DeepSpaceWash extends StatelessWidget {
  const _DeepSpaceWash();
  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.background,
            Color.lerp(AppColors.background, const Color(0xFF0A0714), 0.6)!,
            Color.lerp(AppColors.background, const Color(0xFF06060C), 0.85)!,
          ],
          stops: const [0.0, 0.55, 1.0],
        ),
      ),
    );
  }
}

class _NebulaBackground extends StatefulWidget {
  final ScrollController scrollController;
  const _NebulaBackground({required this.scrollController});
  @override
  State<_NebulaBackground> createState() => _NebulaBackgroundState();
}

class _NebulaBackgroundState extends State<_NebulaBackground> with SingleTickerProviderStateMixin {
  late Ticker _ticker;
  double _t = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      if (mounted) setState(() => _t = elapsed.inMilliseconds / 1000.0);
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.scrollController,
      builder: (context, _) {
        final offset = (widget.scrollController.hasClients && widget.scrollController.position.hasContentDimensions)
            ? widget.scrollController.offset
            : 0.0;
        return CustomPaint(painter: _NebulaPainter(t: _t, scrollOffset: offset));
      },
    );
  }
}

class _NebulaPainter extends CustomPainter {
  final double t;
  final double scrollOffset;
  _NebulaPainter({required this.t, required this.scrollOffset});

  void _blob(Canvas canvas, Size size, Offset center, double radius, double hue, double sat, double light, double alpha) {
    final shader = RadialGradient(
      colors: [
        HSLColor.fromAHSL(alpha, hue, sat, light).toColor(),
        HSLColor.fromAHSL(alpha * 0.4, hue, sat, light).toColor(),
        Colors.transparent,
      ],
      stops: const [0.0, 0.45, 1.0],
    ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), Paint()..shader = shader);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scrollShift = scrollOffset * 0.22;
    final hue1 = 260.0 + sin(t * 0.15) * 20;
    final alpha1 = 0.06 + sin(t * 0.2) * 0.016;
    final c1 = Offset(size.width * (0.3 + sin(t * 0.05) * 0.05), size.height * 0.4 - scrollShift + cos(t * 0.07) * 30);
    _blob(canvas, size, c1, size.width * 0.55, hue1, 0.7, 0.35, alpha1);

    final hue2 = 195.0 + cos(t * 0.1) * 15;
    final alpha2 = 0.042 + cos(t * 0.17) * 0.012;
    final c2 = Offset(size.width * (0.75 + cos(t * 0.04) * 0.04), size.height * 0.6 - scrollShift * 0.7 + sin(t * 0.06) * 26);
    _blob(canvas, size, c2, size.width * 0.45, hue2, 0.65, 0.3, alpha2);

    final hue3 = 320.0 + sin(t * 0.08) * 12;
    final alpha3 = 0.022 + sin(t * 0.11 + 1.2) * 0.008;
    final c3 = Offset(size.width * (0.5 + sin(t * 0.03 + 2) * 0.15), size.height * (0.85 - scrollShift * 0.4 / size.height));
    _blob(canvas, size, c3, size.width * 0.4, hue3, 0.6, 0.4, alpha3.clamp(0.0, 1.0));
  }

  @override
  bool shouldRepaint(_NebulaPainter old) => old.t != t || old.scrollOffset != scrollOffset;
}

class _StarParticle {
  late double x, y, z, twinkle, twinkleSpeed, radius;
  double prevScreenX = 0, prevScreenY = 0;
  bool hasPrev = false;
  late Color baseColor;

  static final _rng = Random();
  static const _fov = 450.0;
  static const _depth = 4000.0;
  static const _colors = [
    Color(0xFF6C63FF),
    Color(0xFF06B6D4),
    Color(0xFFA78BFA),
    Color(0xFFF472B6),
    Color(0xFFFFFFFF),
  ];

  _StarParticle() {
    _reset(init: true);
  }

  void _reset({bool init = false}) {
    x = (_rng.nextDouble() - 0.5) * 3200;
    y = (_rng.nextDouble() - 0.5) * 3200;
    z = init ? _rng.nextDouble() * _depth : _depth;
    twinkle = _rng.nextDouble() * pi * 2;
    twinkleSpeed = 0.025 + _rng.nextDouble() * 0.04;
    radius = 0.5 + _rng.nextDouble() * 2.0;
    baseColor = _colors[_rng.nextInt(_colors.length)];
    hasPrev = false;
  }

  void update({required double scrollDelta}) {
    z -= scrollDelta * 1.2 + 0.35;
    twinkle += twinkleSpeed;
    if (z < -_fov) _reset();
  }

  void draw(Canvas canvas, Size size, double mouseX, double mouseY, double scrollVelocity) {
    if (z < -_fov + 10) return;
    final scale = _fov / (_fov + z);
    final parallaxX = (mouseX - 0.5) * 50 * scale;
    final parallaxY = (mouseY - 0.5) * 50 * scale;
    final px = size.width / 2 + x * scale + parallaxX;
    final py = size.height / 2 + y * scale + parallaxY;
    if (px < -8 || px > size.width + 8 || py < -8 || py > size.height + 8) {
      hasPrev = false;
      return;
    }

    final depth = (1.0 - z / _depth).clamp(0.0, 1.0);
    final twinkleVal = 0.5 + 0.5 * sin(twinkle);
    final alpha = depth * (0.4 + 0.6 * twinkleVal) * 0.92;
    final r = max(0.3, radius * scale * (0.7 + 0.3 * twinkleVal));
    final c = baseColor.withValues(alpha: alpha);

    final speedFactor = (scrollVelocity.abs() * scale).clamp(0.0, 40.0);
    if (hasPrev && speedFactor > 2.5 && depth > 0.25) {
      final trailPaint = Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = r * 1.4
        ..shader = ui.Gradient.linear(Offset(prevScreenX, prevScreenY), Offset(px, py), [Colors.transparent, c]);
      canvas.drawLine(Offset(prevScreenX, prevScreenY), Offset(px, py), trailPaint);
    } else {
      canvas.drawCircle(Offset(px, py), r, Paint()..color = c);
      if (depth > 0.65 && r > 1.0) {
        canvas.drawCircle(Offset(px, py), r * 2.5, Paint()..color = baseColor.withValues(alpha: alpha * 0.12));
      }
    }

    prevScreenX = px;
    prevScreenY = py;
    hasPrev = true;
  }
}

class _CinematicStarField extends StatefulWidget {
  final ScrollController scrollController;
  final int particleCount;
  const _CinematicStarField({required this.scrollController, this.particleCount = 600});
  @override
  State<_CinematicStarField> createState() => _CinematicStarFieldState();
}

class _CinematicStarFieldState extends State<_CinematicStarField> with SingleTickerProviderStateMixin {
  late List<_StarParticle> _particles;
  late Ticker _ticker;
  double _lastScrollOffset = 0;
  double _scrollVelocity = 0;
  double _mouseX = 0.5, _mouseY = 0.5;

  @override
  void initState() {
    super.initState();
    _particles = List.generate(widget.particleCount, (_) => _StarParticle());
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    if (!mounted) return;
    final currentOffset = (widget.scrollController.hasClients && widget.scrollController.position.hasContentDimensions)
        ? widget.scrollController.offset
        : 0.0;
    final scrollDelta = currentOffset - _lastScrollOffset;
    _lastScrollOffset = currentOffset;
    _scrollVelocity = _scrollVelocity * 0.85 + scrollDelta * 0.15;
    for (final p in _particles) {
      p.update(scrollDelta: scrollDelta);
    }
    setState(() {});
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerHover: (e) {
        final size = MediaQuery.sizeOf(context);
        _mouseX = e.localPosition.dx / size.width;
        _mouseY = e.localPosition.dy / size.height;
      },
      child: CustomPaint(
        painter: _StarFieldPainter(particles: _particles, mouseX: _mouseX, mouseY: _mouseY, scrollVelocity: _scrollVelocity),
        size: Size.infinite,
      ),
    );
  }
}

class _StarFieldPainter extends CustomPainter {
  final List<_StarParticle> particles;
  final double mouseX, mouseY, scrollVelocity;
  _StarFieldPainter({required this.particles, required this.mouseX, required this.mouseY, required this.scrollVelocity});

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      p.draw(canvas, size, mouseX, mouseY, scrollVelocity);
    }
  }

  @override
  bool shouldRepaint(_StarFieldPainter old) => true;
}


class _SplashContent extends StatelessWidget {
  const _SplashContent({required this.progress});
  final AnimationController progress;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 760;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: compact ? 28 : 48),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: AnimatedBuilder(
            animation: progress,
            builder: (context, _) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(width: 28, height: 2, color: AppColors.accent),
                    const SizedBox(width: 12),
                    Text(
                      'CHINMAY BANSAL  /  PORTFOLIO',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2.1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Text(
                  'Engineering intelligent systems.',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: compact ? 38 : 64,
                    fontWeight: FontWeight.w800,
                    height: 1.02,
                    letterSpacing: compact ? -1.7 : -2.8,
                  ),
                ),
                const SizedBox(height: 16),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: Text(
                    'Computer vision, applied AI and software built for real-world use.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: compact ? 14 : 16,
                      height: 1.65,
                    ),
                  ),
                ),
                const SizedBox(height: 34),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: SizedBox(
                    width: compact ? 180 : 240,
                    height: 2,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: ColoredBox(color: AppColors.borderStrong.withValues(alpha: 0.35)),
                        ),
                        FractionallySizedBox(
                          widthFactor: progress.value,
                          child: const ColoredBox(color: AppColors.accent),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlanetEnvironment extends StatelessWidget {
  const _PlanetEnvironment({required this.variant, required this.child});
  final int variant;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = switch (variant) {
      0 => const [Color(0xFF0B1A27), Color(0xFF0A1422), Color(0xFF08111F)],
      1 => const [Color(0xFF11182B), Color(0xFF0D1728), Color(0xFF08111F)],
      _ => const [Color(0xFF171A27), Color(0xFF101827), Color(0xFF08111F)],
    };
    final glow = switch (variant) {
      0 => const Color(0xFF4FB7AC),
      1 => const Color(0xFF788CEB),
      _ => const Color(0xFFC69B70),
    };
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            right: -100,
            child: IgnorePointer(
              child: Container(
                width: 360,
                height: 360,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [glow.withValues(alpha: 0.075), Colors.transparent]),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: -120,
            child: IgnorePointer(
              child: Container(
                width: 320,
                height: 320,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [glow.withValues(alpha: 0.045), Colors.transparent]),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _PlanetTransition extends StatelessWidget {
  const _PlanetTransition({
    required this.number,
    required this.label,
    required this.title,
    required this.accent,
  });
  final String number;
  final String label;
  final String title;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 720;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(24, compact ? 42 : 58, 24, compact ? 34 : 48),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.background,
            Color.lerp(AppColors.background, accent, 0.055)!,
            AppColors.background,
          ],
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: Row(
            children: [
              Container(
                width: compact ? 38 : 46,
                height: compact ? 38 : 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: accent.withValues(alpha: 0.55)),
                  color: accent.withValues(alpha: 0.07),
                ),
                child: Center(
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: accent),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$number  /  $label',
                      style: TextStyle(color: accent, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 2),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      title,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: compact ? 19 : 24,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                flex: compact ? 1 : 2,
                child: Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [accent.withValues(alpha: 0.5), Colors.transparent]),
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
