import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

enum WaveThemeMode { dark, welcome, light }

class HalalWaveBackground extends StatelessWidget {
  final Widget child;
  final WaveThemeMode mode;

  const HalalWaveBackground({
    super.key,
    required this.child,
    this.mode = WaveThemeMode.light,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: HalalWavePainter(mode: mode),
      child: SizedBox.expand(child: child),
    );
  }
}

class HalalWavePainter extends CustomPainter {
  final WaveThemeMode mode;

  HalalWavePainter({required this.mode});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    if (mode == WaveThemeMode.welcome) {
      // 1. Deep Royal Wine & Burgundy Canvas (Brightened & Lighter Base)
      final basePaint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF4A081C), // Rich Deep Wine Top
            Color(0xFF6E0F2D), // Vibrant Burgundy Center
            Color(0xFF420718), // Warm Burgundy Bottom (Not Black)
          ],
          stops: [0.0, 0.45, 1.0],
        ).createShader(rect);
      canvas.drawRect(rect, basePaint);

      // 2. Ambient Spotlight behind the Logo
      final glowPaint = Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.0, -0.30),
          radius: 0.85,
          colors: [
            const Color(0xFFB51A46).withValues(alpha: 0.35),
            Colors.transparent,
          ],
        ).createShader(rect);
      canvas.drawRect(rect, glowPaint);

      // 3. Top-Right Floating Elegant Curve
      final topRightPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            const Color(0xFF7E1233).withValues(alpha: 0.45),
            const Color(0xFF380614).withValues(alpha: 0.15),
          ],
        ).createShader(rect);

      final topRightPath = Path();
      topRightPath.moveTo(size.width * 0.35, 0);
      topRightPath.lineTo(size.width, 0);
      topRightPath.lineTo(size.width, size.height * 0.22);
      topRightPath.cubicTo(
        size.width * 0.80,
        size.height * 0.18,
        size.width * 0.55,
        size.height * 0.10,
        size.width * 0.35,
        0,
      );
      topRightPath.close();
      canvas.drawPath(topRightPath, topRightPaint);

      // 4. Top-Left Fluid Accent Swoosh
      final topLeftPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF690C25).withValues(alpha: 0.5),
            const Color(0xFF330512).withValues(alpha: 0.2),
          ],
        ).createShader(rect);

      final topLeftPath = Path();
      topLeftPath.moveTo(0, 0);
      topLeftPath.lineTo(size.width * 0.45, 0);
      topLeftPath.cubicTo(
        size.width * 0.25,
        size.height * 0.08,
        size.width * 0.08,
        size.height * 0.15,
        0,
        size.height * 0.22,
      );
      topLeftPath.close();
      canvas.drawPath(topLeftPath, topLeftPaint);

      // 5. Lower Wave 1 - Flowing Mid-Bottom Ribbon (Lighter Burgundy Flow)
      final wave1Paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [
            const Color(0xFF821338).withValues(alpha: 0.55),
            const Color(0xFF4C081D).withValues(alpha: 0.65),
          ],
        ).createShader(rect);

      final path1 = Path();
      path1.moveTo(0, size.height * 0.65);
      path1.cubicTo(
        size.width * 0.32,
        size.height * 0.58,
        size.width * 0.68,
        size.height * 0.72,
        size.width,
        size.height * 0.62,
      );
      path1.lineTo(size.width, size.height);
      path1.lineTo(0, size.height);
      path1.close();
      canvas.drawPath(path1, wave1Paint);

      // Glowing Edge highlight on Wave 1
      final wave1LinePaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.transparent,
            const Color(0xFFF05282).withValues(alpha: 0.45),
            const Color(0xFFFF7A9F).withValues(alpha: 0.25),
            Colors.transparent,
          ],
          stops: const [0.0, 0.45, 0.75, 1.0],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;

      final wave1Line = Path();
      wave1Line.moveTo(0, size.height * 0.65);
      wave1Line.cubicTo(
        size.width * 0.32,
        size.height * 0.58,
        size.width * 0.68,
        size.height * 0.72,
        size.width,
        size.height * 0.62,
      );
      canvas.drawPath(wave1Line, wave1LinePaint);

      // 6. Lower Wave 2 - Dynamic Contrast Swoop (Warm Wine Ribbon)
      final wave2Paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [
            const Color(0xFF5E0B25).withValues(alpha: 0.65),
            const Color(0xFF9E1742).withValues(alpha: 0.50),
          ],
        ).createShader(rect);

      final path2 = Path();
      path2.moveTo(0, size.height * 0.76);
      path2.cubicTo(
        size.width * 0.36,
        size.height * 0.82,
        size.width * 0.70,
        size.height * 0.70,
        size.width,
        size.height * 0.74,
      );
      path2.lineTo(size.width, size.height);
      path2.lineTo(0, size.height);
      path2.close();
      canvas.drawPath(path2, wave2Paint);

      // Glowing Edge highlight on Wave 2
      final wave2LinePaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.transparent,
            const Color(0xFFF05282).withValues(alpha: 0.4),
            Colors.transparent,
          ],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6;

      final wave2Line = Path();
      wave2Line.moveTo(0, size.height * 0.76);
      wave2Line.cubicTo(
        size.width * 0.36,
        size.height * 0.82,
        size.width * 0.70,
        size.height * 0.70,
        size.width,
        size.height * 0.74,
      );
      canvas.drawPath(wave2Line, wave2LinePaint);

      // 7. Lower Wave 3 - Soft Warm Burgundy Foundation (Lighter Bottom)
      final wave3Paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF380615).withValues(alpha: 0.5),
            const Color(0xFF4C081D).withValues(alpha: 0.75),
          ],
        ).createShader(rect);

      final path3 = Path();
      path3.moveTo(0, size.height * 0.89);
      path3.cubicTo(
        size.width * 0.42,
        size.height * 0.86,
        size.width * 0.68,
        size.height * 0.93,
        size.width,
        size.height * 0.88,
      );
      path3.lineTo(size.width, size.height);
      path3.lineTo(0, size.height);
      path3.close();
      canvas.drawPath(path3, wave3Paint);
    } else if (mode == WaveThemeMode.dark || mode == WaveThemeMode.welcome) {
      // 1. Dark Base Background with rich deep wine / burgundy gradient
      final basePaint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF3B0414), // Deep Wine Top
            Color(0xFF5A0A22), // Rich Burgundy Center
            Color(0xFF22020A), // Dark Midnight Burgundy Bottom
          ],
          stops: [0.0, 0.45, 1.0],
        ).createShader(rect);
      canvas.drawRect(rect, basePaint);

      // 2. Ambient Center Glow behind the monogram
      final glowPaint = Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.0, -0.18),
          radius: 0.90,
          colors: [
            const Color(0xFFB51A46).withValues(alpha: 0.30),
            Colors.transparent,
          ],
        ).createShader(rect);
      canvas.drawRect(rect, glowPaint);

      // 3. Top-Right Ambient Flowing Ribbon
      final topRightPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            const Color(0xFF7E1233).withValues(alpha: 0.45),
            const Color(0xFF380614).withValues(alpha: 0.10),
          ],
        ).createShader(rect);

      final topRightPath = Path();
      topRightPath.moveTo(size.width * 0.25, 0);
      topRightPath.lineTo(size.width, 0);
      topRightPath.lineTo(size.width, size.height * 0.26);
      topRightPath.cubicTo(
        size.width * 0.78,
        size.height * 0.20,
        size.width * 0.50,
        size.height * 0.12,
        size.width * 0.25,
        0,
      );
      topRightPath.close();
      canvas.drawPath(topRightPath, topRightPaint);

      // 4. Top-Left Flowing Curved Ribbon 1 (Outer)
      final topWave1Paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF7B1030).withValues(alpha: 0.50),
            const Color(0xFF2E040E).withValues(alpha: 0.70),
          ],
        ).createShader(rect);

      final topPath1 = Path();
      topPath1.moveTo(0, 0);
      topPath1.lineTo(size.width * 0.75, 0);
      topPath1.cubicTo(
        size.width * 0.45,
        size.height * 0.10,
        size.width * 0.12,
        size.height * 0.22,
        0,
        size.height * 0.38,
      );
      topPath1.close();
      canvas.drawPath(topPath1, topWave1Paint);

      // 5. Top-Left Flowing Curved Ribbon 2 (Inner Swoosh)
      final topWave2Paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.centerRight,
          colors: [
            const Color(0xFF630924).withValues(alpha: 0.65),
            const Color(0xFF1E0208).withValues(alpha: 0.35),
          ],
        ).createShader(rect);

      final topPath2 = Path();
      topPath2.moveTo(0, 0);
      topPath2.lineTo(size.width * 0.45, 0);
      topPath2.cubicTo(
        size.width * 0.25,
        size.height * 0.08,
        size.width * 0.06,
        size.height * 0.16,
        0,
        size.height * 0.26,
      );
      topPath2.close();
      canvas.drawPath(topPath2, topWave2Paint);

      // Top-Left Wave 2 Stroke Highlight
      final topWave2LinePaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.transparent,
            const Color(0xFFF05282).withValues(alpha: 0.35),
            Colors.transparent,
          ],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8;

      final topWave2Line = Path();
      topWave2Line.moveTo(size.width * 0.45, 0);
      topWave2Line.cubicTo(
        size.width * 0.25,
        size.height * 0.08,
        size.width * 0.06,
        size.height * 0.16,
        0,
        size.height * 0.26,
      );
      canvas.drawPath(topWave2Line, topWave2LinePaint);

      // 6. Mid-Left Lateral Soft Wave (New)
      final midWavePaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            const Color(0xFF6E0F2B).withValues(alpha: 0.35),
            Colors.transparent,
          ],
        ).createShader(rect);

      final midPath = Path();
      midPath.moveTo(0, size.height * 0.42);
      midPath.cubicTo(
        size.width * 0.30,
        size.height * 0.40,
        size.width * 0.45,
        size.height * 0.52,
        0,
        size.height * 0.60,
      );
      midPath.close();
      canvas.drawPath(midPath, midWavePaint);

      // 7. Lower Sweeping Wave Layer 1 (Upper Flowing Ribbon)
      final wave1Paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [
            const Color(0xFF8B133A).withValues(alpha: 0.55),
            const Color(0xFF4C081E).withValues(alpha: 0.65),
          ],
        ).createShader(rect);

      final path1 = Path();
      path1.moveTo(0, size.height * 0.64);
      path1.cubicTo(
        size.width * 0.30,
        size.height * 0.56,
        size.width * 0.70,
        size.height * 0.72,
        size.width,
        size.height * 0.61,
      );
      path1.lineTo(size.width, size.height);
      path1.lineTo(0, size.height);
      path1.close();
      canvas.drawPath(path1, wave1Paint);

      // Wave 1 Glowing Highlight Edge
      final wave1LinePaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.transparent,
            const Color(0xFFF05282).withValues(alpha: 0.40),
            const Color(0xFFFF7A9F).withValues(alpha: 0.25),
            Colors.transparent,
          ],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;

      final wave1Line = Path();
      wave1Line.moveTo(0, size.height * 0.64);
      wave1Line.cubicTo(
        size.width * 0.30,
        size.height * 0.56,
        size.width * 0.70,
        size.height * 0.72,
        size.width,
        size.height * 0.61,
      );
      canvas.drawPath(wave1Line, wave1LinePaint);

      // 8. Lower Sweeping Wave Layer 2 (Cross-directional Ribbon)
      final wave2Paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomRight,
          end: Alignment.topLeft,
          colors: [
            const Color(0xFF6E0D2A).withValues(alpha: 0.65),
            const Color(0xFF9E1541).withValues(alpha: 0.45),
          ],
        ).createShader(rect);

      final path2 = Path();
      path2.moveTo(0, size.height * 0.74);
      path2.cubicTo(
        size.width * 0.35,
        size.height * 0.81,
        size.width * 0.68,
        size.height * 0.68,
        size.width,
        size.height * 0.73,
      );
      path2.lineTo(size.width, size.height);
      path2.lineTo(0, size.height);
      path2.close();
      canvas.drawPath(path2, wave2Paint);

      // Wave 2 Glowing Highlight Edge
      final wave2LinePaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.transparent,
            const Color(0xFFF05282).withValues(alpha: 0.35),
            Colors.transparent,
          ],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6;

      final wave2Line = Path();
      wave2Line.moveTo(0, size.height * 0.74);
      wave2Line.cubicTo(
        size.width * 0.35,
        size.height * 0.81,
        size.width * 0.68,
        size.height * 0.68,
        size.width,
        size.height * 0.73,
      );
      canvas.drawPath(wave2Line, wave2LinePaint);

      // 9. Lower Sweeping Wave Layer 3 (Deep Velvet Swirl)
      final wave3Paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [
            const Color(0xFF5A0A22).withValues(alpha: 0.75),
            const Color(0xFF7E1034).withValues(alpha: 0.50),
          ],
        ).createShader(rect);

      final path3 = Path();
      path3.moveTo(0, size.height * 0.84);
      path3.cubicTo(
        size.width * 0.38,
        size.height * 0.89,
        size.width * 0.72,
        size.height * 0.79,
        size.width,
        size.height * 0.82,
      );
      path3.lineTo(size.width, size.height);
      path3.lineTo(0, size.height);
      path3.close();
      canvas.drawPath(path3, wave3Paint);

      // Wave 3 Glowing Highlight Edge
      final wave3LinePaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.transparent,
            const Color(0xFFF05282).withValues(alpha: 0.30),
            Colors.transparent,
          ],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4;

      final wave3Line = Path();
      wave3Line.moveTo(0, size.height * 0.84);
      wave3Line.cubicTo(
        size.width * 0.38,
        size.height * 0.89,
        size.width * 0.72,
        size.height * 0.79,
        size.width,
        size.height * 0.82,
      );
      canvas.drawPath(wave3Line, wave3LinePaint);

      // 10. Lower Base Wave 4 (Foundation Depth Curve)
      final wave4Paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF2E040E).withValues(alpha: 0.65),
            const Color(0xFF420718).withValues(alpha: 0.85),
          ],
        ).createShader(rect);

      final path4 = Path();
      path4.moveTo(0, size.height * 0.92);
      path4.cubicTo(
        size.width * 0.40,
        size.height * 0.90,
        size.width * 0.70,
        size.height * 0.95,
        size.width,
        size.height * 0.91,
      );
      path4.lineTo(size.width, size.height);
      path4.lineTo(0, size.height);
      path4.close();
      canvas.drawPath(path4, wave4Paint);
    } else {
      // Light Mode: Warm Cream base with Soft Blush flowing ribbons
      final basePaint = Paint()..color = AppColors.warmCream;
      canvas.drawRect(rect, basePaint);

      final wave1Paint = Paint()
        ..color = AppColors.softBlush.withValues(alpha: 0.85);

      final path1 = Path();
      path1.moveTo(0, size.height * 0.60);
      path1.cubicTo(
        size.width * 0.35,
        size.height * 0.54,
        size.width * 0.65,
        size.height * 0.66,
        size.width,
        size.height * 0.61,
      );
      path1.lineTo(size.width, size.height);
      path1.lineTo(0, size.height);
      path1.close();
      canvas.drawPath(path1, wave1Paint);

      final wave2Paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [
            AppColors.softBlush,
            AppColors.warmCream.withValues(alpha: 0.5),
          ],
        ).createShader(rect);

      final path2 = Path();
      path2.moveTo(0, size.height * 0.74);
      path2.cubicTo(
        size.width * 0.45,
        size.height * 0.80,
        size.width * 0.75,
        size.height * 0.70,
        size.width,
        size.height * 0.76,
      );
      path2.lineTo(size.width, size.height);
      path2.lineTo(0, size.height);
      path2.close();
      canvas.drawPath(path2, wave2Paint);
    }
  }

  @override
  bool shouldRepaint(covariant HalalWavePainter oldDelegate) =>
      oldDelegate.mode != mode;
}
