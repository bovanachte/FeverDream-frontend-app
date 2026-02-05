// 6. Custom Painter to draw the specific wireframe chart lines
import 'package:flutter/material.dart';

class ChartPainter extends CustomPainter {
  final ColorScheme colorScheme;
  ChartPainter({required this.colorScheme});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint linePaint = Paint()
      ..color = colorScheme.primary
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final Paint secondaryLinePaint = Paint()
      ..color = colorScheme.tertiary
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final Path path1 = Path();
    final Path path2 = Path();

    // Generate smooth curves using quadratic bezier (control points)
    // Starting point
    path1.moveTo(0, size.height * 0.7);
    path2.moveTo(0, size.height * 0.9);

    // Curve 1 (Primary)
    path1.quadraticBezierTo(
      size.width * 0.25, size.height * 0.5, // Control point
      size.width * 0.5, size.height * 0.4,  // End point
    );
    path1.quadraticBezierTo(
      size.width * 0.75, size.height * 0.3, 
      size.width, size.height * 0.5, 
    );

    // Curve 2 (Secondary)
    path2.quadraticBezierTo(
      size.width * 0.3, size.height * 0.2, 
      size.width * 0.6, size.height * 0.6, 
    );
    path2.quadraticBezierTo(
      size.width * 0.8, size.height * 0.8, 
      size.width, size.height * 0.3, 
    );

    // Draw shadow/gradient under the primary line (Optional cool effect)
    final Path fillPath = Path.from(path1);
    fillPath.lineTo(size.width, size.height);
    fillPath.lineTo(0, size.height);
    fillPath.close();
    
    final Paint fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          colorScheme.primary.withOpacity(0.2),
          colorScheme.primary.withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
      
    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path1, linePaint);
    canvas.drawPath(path2, secondaryLinePaint);
    
    // Draw dots at peaks (Material Design detail)
    canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.4), 4, Paint()..color = colorScheme.primary);
    canvas.drawCircle(Offset(size.width * 0.6, size.height * 0.6), 4, Paint()..color = colorScheme.tertiary);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;

}