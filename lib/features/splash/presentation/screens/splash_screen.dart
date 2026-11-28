import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/domain/entities/account_role.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';

/// Modern, high-performance splash screen for CremenKart.
/// Features a vibrant warm Surat street-food aesthetic, smooth micro-animations,
/// and smart session-aware routing with a 2.2-second optimal duration.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _shimmerController;
  Timer? _navTimer;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();

    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    // Smart 2.2s splash duration — snappy, premium, non-blocking
    _navTimer = Timer(const Duration(milliseconds: 2200), () {
      _navigateToNext();
    });
  }

  void _navigateToNext() {
    if (_hasNavigated || !mounted) return;
    _hasNavigated = true;

    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      if (authState.role == AccountRole.customer) {
        context.go('/');
      } else {
        context.go('/b2b');
      }
    } else if (authState is AuthNeedsProfileCompletion) {
      context.go('/complete-profile');
    } else {
      context.go('/login');
    }
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _pulseController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        // Allow user / tester to tap to skip immediately
        onTap: _navigateToNext,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFFFF9F2),
                Color(0xFFFFEDD8),
                Color(0xFFFED7AA),
                Color(0xFFFF7A00),
                Color(0xFFE25500),
              ],
              stops: [0.0, 0.25, 0.5, 0.85, 1.0],
            ),
          ),
          child: Stack(
            children: [
              // Subtle ambient glowing warm orbs
              Positioned(
                top: -60,
                right: -40,
                child: _buildGlowOrb(220, const Color(0xFFFF9E3D).withValues(alpha: 0.25)),
              ),
              Positioned(
                bottom: 80,
                left: -60,
                child: _buildGlowOrb(260, const Color(0xFFEA580C).withValues(alpha: 0.3)),
              ),

              // Main branded centerpiece
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Animated Logo with breathing pulse aura
                    _buildPulsingLogo(),

                    const SizedBox(height: 32),

                    // "CREMEN" Title
                    Text(
                      'Cremen',
                      style: GoogleFonts.outfit(
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: -1.2,
                        shadows: [
                          Shadow(
                            color: const Color(0xFF9A3412).withValues(alpha: 0.5),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                          Shadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    )
                        .animate()
                        .fadeIn(duration: 500.ms, curve: Curves.easeOut)
                        .slideY(begin: 0.25, duration: 500.ms, curve: Curves.easeOutCubic),

                    // Subtitle "EAT STREETS • SURAT"
                    Text(
                      'EAT STREETS • SURAT',
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFFFF7ED),
                        letterSpacing: 4.5,
                        shadows: [
                          Shadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    )
                        .animate(delay: 200.ms)
                        .fadeIn(duration: 500.ms)
                        .slideY(begin: 0.2, duration: 500.ms, curve: Curves.easeOutCubic),

                    const SizedBox(height: 18),

                    // Tagline Pill
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.45),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Text(
                        'Surat Ka Swadist Street Food 🌶️✨',
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
                    )
                        .animate(delay: 400.ms)
                        .fadeIn(duration: 600.ms)
                        .scale(
                          begin: const Offset(0.85, 0.85),
                          curve: Curves.elasticOut,
                          duration: 700.ms,
                        ),

                    const SizedBox(height: 54),

                    // Modern Linear Shimmer Loader
                    _buildModernLoader(),
                  ],
                ),
              ),

              // Bottom footer signature
              Positioned(
                bottom: 34,
                left: 0,
                right: 0,
                child: Column(
                  children: [
                    Text(
                      'Fresh • Hygienic • Delivered Hot',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.9),
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Crafted with ❤️ in Surat',
                      style: GoogleFonts.outfit(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.7),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                )
                    .animate(delay: 600.ms)
                    .fadeIn(duration: 600.ms),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlowOrb(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withValues(alpha: 0.0)],
        ),
      ),
    );
  }

  Widget _buildPulsingLogo() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final pulseValue = _pulseController.value;
        return Stack(
          alignment: Alignment.center,
          children: [
            // Outer expanding pulse ring
            Container(
              width: 140 + pulseValue * 36,
              height: 140 + pulseValue * 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: (1.0 - pulseValue) * 0.35),
                  width: 2.0 * (1.0 - pulseValue),
                ),
              ),
            ),
            // Middle soft glow halo
            Container(
              width: 144,
              height: 144,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF9E3D).withValues(alpha: 0.5),
                    blurRadius: 36,
                    spreadRadius: 8,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
            ),
            child!,
          ],
        );
      },
      child: Container(
        width: 124,
        height: 124,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: AppColors.brandPrimary.withValues(alpha: 0.45),
              blurRadius: 28,
              spreadRadius: 4,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: Colors.white,
              blurRadius: 12,
              spreadRadius: -2,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ClipOval(
          child: Image.asset(
            'assets/images/cremen_logo.png',
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.brandGradient,
              ),
              child: const Icon(Icons.fastfood_rounded, size: 54, color: Colors.white),
            ),
          ),
        ),
      )
          .animate()
          .scale(
            duration: 750.ms,
            curve: Curves.elasticOut,
            begin: const Offset(0.4, 0.4),
          )
          .fadeIn(duration: 400.ms),
    );
  }

  Widget _buildModernLoader() {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, _) {
        final progress = _shimmerController.value;
        return Container(
          width: 150,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(10),
          ),
          clipBehavior: Clip.antiAlias,
          child: Align(
            alignment: Alignment(-1.0 + 2.0 * progress, 0.0),
            child: Container(
              width: 50,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withValues(alpha: 0.9),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    )
        .animate(delay: 500.ms)
        .fadeIn(duration: 400.ms);
  }
}
