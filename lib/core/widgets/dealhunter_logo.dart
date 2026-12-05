import 'package:flutter/material.dart';

import 'package:dealhunter/core/theme/app_theme.dart';

/// Logo de DealHunter: etiqueta con mira y nombre en dos colores.
class DealHunterLogo extends StatelessWidget {
  const DealHunterLogo({super.key, this.height = 44, this.showName = true});

  final double height;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tagColor = isDark ? AppTheme.lime : AppTheme.ink;
    final crossColor = isDark ? AppTheme.ink : AppTheme.cream;

    final mark = SizedBox(
      width: height,
      height: height,
      child: CustomPaint(
        painter: _LogoMarkPainter(tag: tagColor, cross: crossColor),
      ),
    );

    return Semantics(
      label: 'DealHunter',
      child: ExcludeSemantics(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              mark,
              if (showName) ...[
                SizedBox(width: height * 0.2),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'deal',
                        style: TextStyle(color: theme.colorScheme.onSurface),
                      ),
                      TextSpan(
                        text: 'hunter',
                        style: TextStyle(color: tagColor),
                      ),
                    ],
                  ),
                  style: TextStyle(
                    fontSize: height * 0.8,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LogoMarkPainter extends CustomPainter {
  const _LogoMarkPainter({required this.tag, required this.cross});

  final Color tag;
  final Color cross;

  static const _points = [
    Offset(105, 100),
    Offset(295, 95),
    Offset(520, 320),
    Offset(340, 515),
    Offset(105, 280),
  ];

  /// Poligono con las esquinas redondeadas.
  static Path _roundedPolygon(List<Offset> points, double radius) {
    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final prev = points[(i - 1 + points.length) % points.length];
      final current = points[i];
      final next = points[(i + 1) % points.length];
      final toPrev = prev - current;
      final toNext = next - current;
      final start = current + toPrev / toPrev.distance * radius;
      final end = current + toNext / toNext.distance * radius;
      if (i == 0) {
        path.moveTo(start.dx, start.dy);
      } else {
        path.lineTo(start.dx, start.dy);
      }
      path.quadraticBezierTo(current.dx, current.dy, end.dx, end.dy);
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    // El dibujo vive en un cuadro de 420 unidades.
    canvas.scale(size.width / 420);
    canvas.translate(-105, -95);

    canvas.drawPath(_roundedPolygon(_points, 26), Paint()..color = tag);

    final line = Paint()
      ..color = cross
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20
      ..strokeCap = StrokeCap.round;
    final fill = Paint()..color = cross;

    const center = Offset(300, 297);
    canvas.drawCircle(center, 62, line);
    canvas.drawCircle(center, 14, fill);
    canvas.drawLine(const Offset(300, 140), const Offset(300, 228), line);
    canvas.drawLine(const Offset(300, 366), const Offset(300, 455), line);
    canvas.drawLine(const Offset(145, 297), const Offset(228, 297), line);
    canvas.drawLine(const Offset(372, 297), const Offset(460, 297), line);
    canvas.drawCircle(const Offset(165, 165), 22, fill);
  }

  @override
  bool shouldRepaint(_LogoMarkPainter oldDelegate) =>
      oldDelegate.tag != tag || oldDelegate.cross != cross;
}
