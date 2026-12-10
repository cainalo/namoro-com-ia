import 'package:flutter/material.dart';

// Ícones próprios do UFSCar Planner, desenhados em CustomPaint.
//
// São formas geométricas simples nas cores do app, criadas para o
// aplicativo em vez de reutilizar ícones genéricos de biblioteca.

enum UfscarIconKind { home, calendar, book, grid, chart, flask, pin, clock, doc, person }

class UfscarIcon extends StatelessWidget {
  const UfscarIcon({super.key, required this.kind, this.size = 24, this.color = Colors.white});

  final UfscarIconKind kind;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _UfscarIconPainter(kind: kind, color: color),
    );
  }
}

class _UfscarIconPainter extends CustomPainter {
  _UfscarIconPainter({required this.kind, required this.color});

  final UfscarIconKind kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.09
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final w = size.width;
    final h = size.height;

    switch (kind) {
      case UfscarIconKind.home:
        final roof = Path()
          ..moveTo(w * 0.08, h * 0.52)
          ..lineTo(w * 0.5, h * 0.12)
          ..lineTo(w * 0.92, h * 0.52);
        canvas.drawPath(roof, stroke);
        final body = Path()
          ..moveTo(w * 0.2, h * 0.48)
          ..lineTo(w * 0.2, h * 0.88)
          ..lineTo(w * 0.8, h * 0.88)
          ..lineTo(w * 0.8, h * 0.48);
        canvas.drawPath(body, stroke);
        canvas.drawRect(Rect.fromLTWH(w * 0.44, h * 0.62, w * 0.12, h * 0.26), fill);
        break;
      case UfscarIconKind.calendar:
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.1, h * 0.16, w * 0.8, h * 0.74), Radius.circular(w * 0.08)),
          stroke,
        );
        canvas.drawLine(Offset(w * 0.1, h * 0.38), Offset(w * 0.9, h * 0.38), stroke);
        canvas.drawLine(Offset(w * 0.32, h * 0.08), Offset(w * 0.32, h * 0.26), stroke);
        canvas.drawLine(Offset(w * 0.68, h * 0.08), Offset(w * 0.68, h * 0.26), stroke);
        canvas.drawCircle(Offset(w * 0.32, h * 0.58), w * 0.05, fill);
        canvas.drawCircle(Offset(w * 0.55, h * 0.58), w * 0.05, fill);
        canvas.drawCircle(Offset(w * 0.32, h * 0.74), w * 0.05, fill);
        canvas.drawCircle(Offset(w * 0.55, h * 0.74), w * 0.05, fill);
        break;
      case UfscarIconKind.book:
        final cover = Path()
          ..moveTo(w * 0.18, h * 0.12)
          ..lineTo(w * 0.5, h * 0.2)
          ..lineTo(w * 0.82, h * 0.12)
          ..lineTo(w * 0.82, h * 0.82)
          ..lineTo(w * 0.5, h * 0.9)
          ..lineTo(w * 0.18, h * 0.82)
          ..close();
        canvas.drawPath(cover, stroke);
        canvas.drawLine(Offset(w * 0.5, h * 0.2), Offset(w * 0.5, h * 0.9), stroke);
        for (var i = 0; i < 3; i++) {
          final y = h * (0.32 + i * 0.13);
          canvas.drawLine(Offset(w * 0.58, y), Offset(w * 0.74, y), stroke);
        }
        break;
      case UfscarIconKind.grid:
        const gap = 0.08;
        const cell = 0.36;
        for (var row = 0; row < 2; row++) {
          for (var col = 0; col < 2; col++) {
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromLTWH(w * (0.1 + col * (cell + gap)), h * (0.1 + row * (cell + gap)), w * cell, h * cell),
                Radius.circular(w * 0.08),
              ),
              fill,
            );
          }
        }
        break;
      case UfscarIconKind.chart:
        final bars = [0.3, 0.55, 0.78];
        for (var i = 0; i < bars.length; i++) {
          final barH = h * bars[i];
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(w * (0.14 + i * 0.28), h * 0.88 - barH, w * 0.16, barH),
              Radius.circular(w * 0.05),
            ),
            fill,
          );
        }
        break;
      case UfscarIconKind.flask:
        final flask = Path()
          ..moveTo(w * 0.38, h * 0.1)
          ..lineTo(w * 0.62, h * 0.1)
          ..lineTo(w * 0.62, h * 0.38)
          ..lineTo(w * 0.86, h * 0.8)
          ..lineTo(w * 0.14, h * 0.8)
          ..lineTo(w * 0.38, h * 0.38)
          ..close();
        canvas.drawPath(flask, stroke);
        canvas.drawLine(Offset(w * 0.3, h * 0.62), Offset(w * 0.7, h * 0.62), stroke);
        break;
      case UfscarIconKind.pin:
        canvas.drawCircle(Offset(w * 0.5, h * 0.38), w * 0.3, stroke);
        final tip = Path()
          ..moveTo(w * 0.24, h * 0.56)
          ..lineTo(w * 0.5, h * 0.92)
          ..lineTo(w * 0.76, h * 0.56);
        canvas.drawPath(tip, stroke);
        canvas.drawCircle(Offset(w * 0.5, h * 0.38), w * 0.09, fill);
        break;
      case UfscarIconKind.clock:
        canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.38, stroke);
        canvas.drawLine(Offset(w * 0.5, h * 0.5), Offset(w * 0.5, h * 0.28), stroke);
        canvas.drawLine(Offset(w * 0.5, h * 0.5), Offset(w * 0.68, h * 0.58), stroke);
        break;
      case UfscarIconKind.person:
        canvas.drawCircle(Offset(w * 0.5, h * 0.34), w * 0.17, stroke);
        final shoulders = Path()
          ..moveTo(w * 0.16, h * 0.88)
          ..quadraticBezierTo(w * 0.2, h * 0.58, w * 0.5, h * 0.58)
          ..quadraticBezierTo(w * 0.8, h * 0.58, w * 0.84, h * 0.88);
        canvas.drawPath(shoulders, stroke);
        break;
      case UfscarIconKind.doc:
        final doc = Path()
          ..moveTo(w * 0.24, h * 0.08)
          ..lineTo(w * 0.62, h * 0.08)
          ..lineTo(w * 0.78, h * 0.26)
          ..lineTo(w * 0.78, h * 0.92)
          ..lineTo(w * 0.24, h * 0.92)
          ..close();
        canvas.drawPath(doc, stroke);
        canvas.drawLine(Offset(w * 0.62, h * 0.08), Offset(w * 0.62, h * 0.26), stroke);
        canvas.drawLine(Offset(w * 0.78, h * 0.26), Offset(w * 0.62, h * 0.26), stroke);
        for (var i = 0; i < 3; i++) {
          final y = h * (0.42 + i * 0.14);
          canvas.drawLine(Offset(w * 0.36, y), Offset(w * 0.66, y), stroke);
        }
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _UfscarIconPainter oldDelegate) {
    return oldDelegate.kind != kind || oldDelegate.color != color;
  }
}
