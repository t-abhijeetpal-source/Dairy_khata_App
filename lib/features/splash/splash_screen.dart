import 'dart:async';
import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/navigation/app_page_routes.dart';
import '../../main_shell.dart';
import '../auth/login_screen.dart';

/// Full-screen splash: Dudh Khata hero art with staged entrance, gentle float,
/// soft glow pulse, and a subtle gold-toned light sweep. Tap or timer continues.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const _heroAsset = 'assets/images/splash_screen_hero.png';
  static const _displayMs = 4200;

  /// Deep teal to match the promotional art background.
  static const Color _tealDeep = Color(0xFF1A4D52);
  static const Color _tealMid = Color(0xFF235F66);

  late final AnimationController _entrance;
  late final AnimationController _float;
  late final AnimationController _shimmer;
  late final AnimationController _glow;

  late final Animation<double> _fade;
  late final Animation<double> _scale;
  late final Animation<double> _riseY;
  late final Animation<double> _floatY;
  late final Animation<double> _glowBlur;

  Timer? _navTimer;
  bool _didNavigate = false;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _float = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat(reverse: true);

    _shimmer = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat();

    _glow = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _fade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0, 0.72, curve: Curves.easeOutCubic),
    );
    _scale = Tween<double>(begin: 0.86, end: 1.0).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0, 1, curve: Curves.easeOutBack),
      ),
    );
    _riseY = Tween<double>(begin: 28, end: 0).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0, 0.85, curve: Curves.easeOutCubic),
      ),
    );
    _floatY = Tween<double>(begin: -4, end: 4).animate(
      CurvedAnimation(parent: _float, curve: Curves.easeInOut),
    );
    _glowBlur = Tween<double>(begin: 14, end: 28).animate(
      CurvedAnimation(parent: _glow, curve: Curves.easeInOut),
    );

    _entrance.forward();
    _navTimer = Timer(
      const Duration(milliseconds: _displayMs),
      _goToMain,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      precacheImage(const AssetImage(_heroAsset), context);
    });
  }

  void _goToMain() {
    if (_didNavigate || !mounted) return;
    _didNavigate = true;
    _navTimer?.cancel();
    final nextWidget = FirebaseAuth.instance.currentUser != null
        ? const MainShell()
        : const LoginScreen();
    Navigator.of(context).pushReplacement(
      AppPageRoutes.fade<void>(
        nextWidget,
        duration: const Duration(milliseconds: 560),
      ),
    );
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _entrance.dispose();
    _float.dispose();
    _shimmer.dispose();
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _goToMain,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _tealDeep,
            gradient: RadialGradient(
              center: const Alignment(0, -0.15),
              radius: 1.15,
              colors: [
                _tealMid,
                _tealDeep,
                _tealDeep.withValues(alpha: 0.98),
              ],
              stops: const [0.0, 0.45, 1.0],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedBuilder(
                animation: Listenable.merge([
                  _entrance,
                  _float,
                  _glow,
                ]),
                builder: (context, child) {
                  return FadeTransition(
                    opacity: _fade,
                    child: Transform.translate(
                      offset: Offset(0, _riseY.value + _floatY.value),
                      child: Transform.scale(
                        scale: _scale.value,
                        child: child,
                      ),
                    ),
                  );
                },
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final maxW = constraints.maxWidth;
                    final maxH = constraints.maxHeight;
                    return _HeroWithEffects(
                      asset: _heroAsset,
                      maxWidth: maxW,
                      maxHeight: maxH,
                      shimmer: _shimmer,
                      glowBlur: _glowBlur.value,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroWithEffects extends StatelessWidget {
  const _HeroWithEffects({
    required this.asset,
    required this.maxWidth,
    required this.maxHeight,
    required this.shimmer,
    required this.glowBlur,
  });

  final String asset;
  final double maxWidth;
  final double maxHeight;
  final Animation<double> shimmer;
  final double glowBlur;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      asset,
      fit: BoxFit.cover,
      width: maxWidth,
      height: maxHeight,
      alignment: Alignment.center,
      gaplessPlayback: true,
    );

    return RepaintBoundary(
      child: SizedBox(
        width: maxWidth,
        height: maxHeight,
        child: DecoratedBox(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0D3338).withValues(alpha: 0.4),
                blurRadius: glowBlur,
                spreadRadius: 0,
                offset: Offset.zero,
              ),
              BoxShadow(
                color: const Color(0x28FFD88A),
                blurRadius: glowBlur * 0.4,
                spreadRadius: -6,
                offset: Offset.zero,
              ),
            ],
          ),
          child: Stack(
            fit: StackFit.expand,
            alignment: Alignment.center,
            clipBehavior: Clip.hardEdge,
            children: [
              image,
              Positioned.fill(
                child: ClipRect(
                  child: AnimatedBuilder(
                    animation: shimmer,
                    builder: (context, child) {
                      final t = shimmer.value;
                      final w = math.max(maxWidth, 1);
                      return Stack(
                        clipBehavior: Clip.hardEdge,
                        children: [
                          Transform.translate(
                            offset: Offset(w * (t * 2.2 - 0.6), 0),
                            child: IgnorePointer(
                              child: Opacity(
                                opacity: 0.32,
                                child: Container(
                                  width: w * 0.42,
                                  height: double.maxFinite,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                      colors: [
                                        Colors.white.withValues(alpha: 0),
                                        const Color(0xFFFFE8B8),
                                        Colors.white.withValues(alpha: 0),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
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
