import 'package:flutter/material.dart';

/// A pixel-perfect Google "G" logo painted via vector canvas paths.
class GoogleLogoPainter extends CustomPainter {
  const GoogleLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Standard 24x24 coordinate space scale
    final scale = size.width / 24.0;
    canvas.save();
    canvas.scale(scale, scale);

    final paint = Paint()..style = PaintingStyle.fill;

    // 1. Blue (#4285F4)
    paint.color = const Color(0xFF4285F4);
    final bluePath = Path()
      ..moveTo(23.49, 12.28)
      ..cubicTo(23.49, 11.46, 23.42, 10.66, 23.28, 9.9)
      ..lineTo(12.0, 9.9)
      ..lineTo(12.0, 14.41)
      ..lineTo(18.47, 14.41)
      ..cubicTo(18.19, 15.89, 17.36, 17.15, 16.1, 17.99)
      ..lineTo(19.9, 20.94)
      ..cubicTo(22.16, 18.85, 23.49, 15.76, 23.49, 12.28)
      ..close();
    canvas.drawPath(bluePath, paint);

    // 2. Green (#34A853)
    paint.color = const Color(0xFF34A853);
    final greenPath = Path()
      ..moveTo(12.0, 24.0)
      ..cubicTo(15.25, 24.0, 17.98, 22.92, 19.97, 21.07)
      ..lineTo(16.1, 18.0)
      ..cubicTo(15.02, 18.73, 13.64, 19.18, 12.0, 19.18)
      ..cubicTo(8.84, 19.18, 6.13, 16.89, 5.26, 13.81)
      ..lineTo(1.36, 16.83)
      ..cubicTo(3.26, 20.59, 7.42, 24.0, 12.0, 24.0)
      ..close();
    canvas.drawPath(greenPath, paint);

    // 3. Yellow (#FBBC05)
    paint.color = const Color(0xFFFBBC05);
    final yellowPath = Path()
      ..moveTo(5.26, 13.81)
      ..cubicTo(5.03, 13.09, 4.9, 12.32, 4.9, 11.5)
      ..cubicTo(4.9, 10.68, 5.03, 9.91, 5.26, 9.19)
      ..lineTo(1.36, 6.17)
      ..cubicTo(0.49, 7.85, 0.0, 9.61, 0.0, 11.5)
      ..cubicTo(0.0, 13.39, 0.49, 15.15, 1.36, 16.83)
      ..lineTo(5.26, 13.81)
      ..close();
    canvas.drawPath(yellowPath, paint);

    // 4. Red (#EA4335)
    paint.color = const Color(0xFFEA4335);
    final redPath = Path()
      ..moveTo(12.0, 4.82)
      ..cubicTo(13.56, 4.82, 14.98, 5.39, 16.09, 6.33)
      ..lineTo(19.5, 2.92)
      ..cubicTo(17.51, 1.07, 14.98, 0.0, 12.0, 0.0)
      ..cubicTo(7.42, 0.0, 3.26, 3.41, 1.36, 7.17)
      ..lineTo(5.26, 10.19)
      ..cubicTo(6.13, 7.11, 8.84, 4.82, 12.0, 4.82)
      ..close();
    canvas.drawPath(redPath, paint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Standalone Google "G" icon widget.
class GoogleLogo extends StatelessWidget {
  final double size;
  const GoogleLogo({super.key, this.size = 22});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: const GoogleLogoPainter(),
    );
  }
}

/// Branded Google Sign-In button following Material 3 & Google Brand guidelines.
class GoogleSignInButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool isLoading;
  final String label;

  const GoogleSignInButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
    this.label = 'Continue with Google',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: isLoading ? null : onPressed,
          splashColor: Colors.black.withValues(alpha: 0.05),
          highlightColor: Colors.black.withValues(alpha: 0.03),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isLoading)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Color(0xFF4285F4),
                    ),
                  )
                else
                  const GoogleLogo(size: 22),
                const SizedBox(width: 12),
                Text(
                  isLoading ? 'Signing in with Google...' : label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                    letterSpacing: 0.2,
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
