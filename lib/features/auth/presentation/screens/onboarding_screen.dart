import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';

/// Redesigned, creative Guest Explorer & Discovery screen for CremenKart.
/// Welcomes guests with a vibrant Surat food showcase, category highlights,
/// clear guest ordering benefits, and edge-to-edge dark/light mode compatibility.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _activeCardIndex = 0;

  final List<_ShowcaseItem> _showcaseItems = const [
    _ShowcaseItem(
      emoji: '🍲',
      title: 'Surat Street Food Cart',
      subtitle: 'Authentic Bhel Puri, Colegian Bhel, Chinese Bhel freshly tossed with homemade chutneys.',
      badge: 'FRESH STREET CART',
      accentColor: Color(0xFFF97316),
      icon: Icons.outdoor_grill_rounded,
    ),
    _ShowcaseItem(
      emoji: '📦',
      title: 'Sealed Namkeen & Snacks',
      subtitle: 'Traditional Surati Patra, Crispy Chakali & savoury namkeen vacuum-sealed for maximum crunch.',
      badge: 'PAN-INDIA SHIPPING',
      accentColor: Color(0xFFF59E0B),
      icon: Icons.inventory_2_rounded,
    ),
    _ShowcaseItem(
      emoji: '⚡',
      title: 'Frictionless Guest Checkout',
      subtitle: 'No passwords or mandatory accounts needed. Browse, add to cart, and order with Cash or UPI.',
      badge: 'INSTANT ORDERING',
      accentColor: Color(0xFF10B981),
      icon: Icons.shopping_bag_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgGradient = isDark
        ? const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF080D1A),
              Color(0xFF0F172A),
              Color(0xFF141F36),
            ],
          )
        : const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFFBEB),
              Color(0xFFFFF7ED),
              Color(0xFFFFEDD5),
            ],
          );

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF080D1A) : const Color(0xFFFFFBEB),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(gradient: bgGradient),
        child: Stack(
          children: [
            // Ambient glowing circles
            Positioned(
              top: -60,
              right: -60,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.brandPrimary.withValues(alpha: isDark ? 0.2 : 0.15),
                ),
              ),
            ),
            Positioned(
              bottom: 80,
              left: -80,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.brandSecondary.withValues(alpha: isDark ? 0.12 : 0.1),
                ),
              ),
            ),

            SafeArea(
              child: Column(
                children: [
                  // Top Navigation Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1E293B) : Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back_rounded, size: 20),
                            color: isDark ? Colors.white : AppColors.textPrimaryLight,
                            onPressed: () => context.go('/login'),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.brandPrimary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.brandPrimary.withValues(alpha: 0.3),
                              width: 1,
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('✨', style: TextStyle(fontSize: 12)),
                              SizedBox(width: 5),
                              Text(
                                'Guest Explorer',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.brandPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.go('/'),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Skip',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.brandPrimary,
                                  fontSize: 14,
                                ),
                              ),
                              SizedBox(width: 2),
                              Icon(Icons.chevron_right_rounded, color: AppColors.brandPrimary, size: 18),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Scrollable Content
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 6),

                          // Brand Badge with Founder
                          Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF1E293B)
                                    : Colors.white.withValues(alpha: 0.8),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isDark ? const Color(0xFF334155) : const Color(0xFFFED7AA),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.brandPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'CREMEN ENTERPRISES • Surat, Gujarat',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF9A3412),
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ).animate().fadeIn(duration: 350.ms),

                          const SizedBox(height: 14),

                          // Main Headline
                          Center(
                            child: Text(
                              'Taste The Real Surat.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.outfit(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                                color: isDark ? Colors.white : AppColors.textPrimaryLight,
                              ),
                            ),
                          ).animate(delay: 80.ms).fadeIn(duration: 350.ms).slideY(begin: 0.2),

                          const SizedBox(height: 6),

                          Center(
                            child: Text(
                              'Crafted for Taste. Sealed for Crunch.\nEnjoy fresh evening bhel & traditional namkeen.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.inter(
                                fontSize: 13.5,
                                height: 1.45,
                                color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                              ),
                            ),
                          ).animate(delay: 140.ms).fadeIn(duration: 350.ms),

                          const SizedBox(height: 20),

                          // Interactive Food Category Carousel Showcase
                          SizedBox(
                            height: 195,
                            child: PageView.builder(
                              physics: const BouncingScrollPhysics(),
                              itemCount: _showcaseItems.length,
                              onPageChanged: (idx) => setState(() => _activeCardIndex = idx),
                              itemBuilder: (context, index) {
                                final item = _showcaseItems[index];
                                return _ShowcaseCard(
                                  item: item,
                                  isDark: isDark,
                                );
                              },
                            ),
                          ).animate(delay: 200.ms).fadeIn(duration: 400.ms).scale(begin: const Offset(0.95, 0.95)),

                          const SizedBox(height: 12),

                          // Page indicator dots
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              _showcaseItems.length,
                              (index) => AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                width: _activeCardIndex == index ? 22 : 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  color: _activeCardIndex == index
                                      ? AppColors.brandPrimary
                                      : (isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1)),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // What You Get as a Guest Container
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF1E293B).withValues(alpha: 0.7)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isDark
                                    ? const Color(0xFF334155).withValues(alpha: 0.7)
                                    : const Color(0xFFE2E8F0),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: isDark
                                      ? Colors.black.withValues(alpha: 0.25)
                                      : Colors.orange.withValues(alpha: 0.05),
                                  blurRadius: 14,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Guest Perks & Highlights',
                                  style: GoogleFonts.outfit(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? Colors.white : AppColors.textPrimaryLight,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _PerkRow(
                                  icon: Icons.check_circle_rounded,
                                  color: AppColors.successGreen,
                                  title: 'Full Menu Access',
                                  subtitle: 'See real-time prices & customized street snacks',
                                  isDark: isDark,
                                ),
                                const SizedBox(height: 10),
                                _PerkRow(
                                  icon: Icons.add_shopping_cart_rounded,
                                  color: AppColors.brandPrimary,
                                  title: 'Instant Cart & Order',
                                  subtitle: 'Add items & checkout with Cash on Delivery or UPI',
                                  isDark: isDark,
                                ),
                                const SizedBox(height: 10),
                                _PerkRow(
                                  icon: Icons.verified_user_rounded,
                                  color: AppColors.brandSecondary,
                                  title: '100% Hygienic & Pure Veg',
                                  subtitle: 'Prepared daily with premium quality ingredients',
                                  isDark: isDark,
                                ),
                              ],
                            ),
                          ).animate(delay: 260.ms).fadeIn(duration: 350.ms).slideY(begin: 0.1),

                          const SizedBox(height: 24),

                          // Primary Action Button
                          AppButton(
                            label: 'Explore Food Menu Now',
                            icon: Icons.restaurant_menu_rounded,
                            onPressed: () => context.go('/'),
                          ).animate(delay: 320.ms).fadeIn(duration: 350.ms).slideY(begin: 0.1),

                          const SizedBox(height: 14),

                          // Secondary Auth Prompt
                          Center(
                            child: TextButton(
                              onPressed: () => context.go('/login'),
                              child: RichText(
                                text: TextSpan(
                                  text: 'Want to track saved orders? ',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                                  ),
                                  children: const [
                                    TextSpan(
                                      text: 'Log In',
                                      style: TextStyle(
                                        color: AppColors.brandPrimary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ).animate(delay: 380.ms).fadeIn(duration: 350.ms),

                          const SizedBox(height: 12),
                        ],
                      ),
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

class _ShowcaseItem {
  final String emoji;
  final String title;
  final String subtitle;
  final String badge;
  final Color accentColor;
  final IconData icon;

  const _ShowcaseItem({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.accentColor,
    required this.icon,
  });
}

class _ShowcaseCard extends StatelessWidget {
  final _ShowcaseItem item;
  final bool isDark;

  const _ShowcaseCard({
    required this.item,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  const Color(0xFF1E293B),
                  const Color(0xFF162032),
                ]
              : [
                  Colors.white,
                  const Color(0xFFFFF7ED),
                ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: item.accentColor.withValues(alpha: isDark ? 0.4 : 0.6),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: item.accentColor.withValues(alpha: isDark ? 0.15 : 0.1),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: item.accentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: item.accentColor.withValues(alpha: 0.4),
                  ),
                ),
                child: Text(
                  item.badge,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: item.accentColor,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              Text(item.emoji, style: const TextStyle(fontSize: 26)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.title,
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.subtitle,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.35,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _PerkRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool isDark;

  const _PerkRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: isDark ? const Color(0xFFF1F5F9) : const Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 1),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11.5,
                  color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
