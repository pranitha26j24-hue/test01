import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Professional vector-painted Notilingo logo using the brand Blue, White, and Green palette.
class NotilingoLogo extends StatelessWidget {
  final double size;
  final bool showWordmark;
  final bool lightWordmark;

  const NotilingoLogo({
    super.key,
    this.size = 72,
    this.showWordmark = false,
    this.lightWordmark = false,
  });

  @override
  Widget build(BuildContext context) {
    final icon = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.brandBlue, Color(0xFF0E7A6D), AppTheme.brandGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.27),
        boxShadow: [
          BoxShadow(
            color: AppTheme.brandBlue.withValues(alpha: 0.25),
            blurRadius: size * 0.24,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _NotilingoMarkPainter(),
      ),
    );

    if (!showWordmark) return icon;

    final titleColor = lightWordmark
        ? Colors.white
        : Theme.of(context).colorScheme.onSurface;
    final subColor = lightWordmark
        ? Colors.white.withValues(alpha: 0.85)
        : AppTheme.brandGreen;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon,
        SizedBox(width: size * 0.24),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Notilingo',
              style: TextStyle(
                fontSize: size * 0.44,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: titleColor,
                height: 1.05,
              ),
            ),
            Text(
              'Notices • Languages • Classes',
              style: TextStyle(
                fontSize: size * 0.19,
                fontWeight: FontWeight.w600,
                color: subColor,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _NotilingoMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final whitePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // White speech bubble shape
    final bubble = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.17, h * 0.19, w * 0.66, h * 0.48),
      Radius.circular(w * 0.16),
    );
    canvas.drawRRect(bubble, whitePaint);

    // Bubble tail
    final tail = Path()
      ..moveTo(w * 0.30, h * 0.64)
      ..lineTo(w * 0.28, h * 0.82)
      ..lineTo(w * 0.47, h * 0.64)
      ..close();
    canvas.drawPath(tail, whitePaint);

    // Inner blue globe circle
    final center = Offset(w * 0.50, h * 0.43);
    final radius = w * 0.165;
    canvas.drawCircle(center, radius, Paint()..color = AppTheme.brandBlue);

    // Green community wave arc on right half of globe
    final greenArc = Paint()
      ..color = AppTheme.brandGreenLight
      ..style = PaintingStyle.fill;
    final arcRect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(arcRect, -1.25, 2.5, true, greenArc);

    // Crisp white translation lines inside emblem
    final linePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = w * 0.04
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.41, h * 0.38),
      Offset(w * 0.59, h * 0.38),
      linePaint,
    );
    canvas.drawLine(
      Offset(w * 0.39, h * 0.44),
      Offset(w * 0.61, h * 0.44),
      linePaint,
    );
    canvas.drawLine(
      Offset(w * 0.44, h * 0.50),
      Offset(w * 0.56, h * 0.50),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
