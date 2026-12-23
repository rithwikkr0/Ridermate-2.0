import 'package:flutter/material.dart';

/// Original side elevation. Does not depict a specific manufacturer or model.
class Motorcycle extends StatelessWidget {
  const Motorcycle({super.key, this.height = 112});
  final double height;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Center(
      child: AspectRatio(
        aspectRatio: 2.45,
        child: CustomPaint(
          painter: _Bike(Theme.of(context).colorScheme.onSurface),
        ),
      ),
    ),
  );
}

class _Bike extends CustomPainter {
  const _Bike(this.ink);
  final Color ink;
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 245, size.height / 100);
    final pen = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    void line(List<Offset> points) {
      c.drawPath(Path()..addPolygon(points, false), pen);
    }

    for (final x in [46.0, 199.0]) {
      final hub = Offset(x, 66);
      c.drawCircle(hub, 26, pen..strokeWidth = 7);
      c.drawCircle(hub, 18, pen..strokeWidth = 1.2);
      c.drawCircle(hub, 6, pen..strokeWidth = 3);
    }
    line(const [
      Offset(46, 66),
      Offset(101, 71),
      Offset(160, 28),
      Offset(75, 39),
      Offset(46, 66),
    ]);
    line(const [Offset(155, 8), Offset(170, 10), Offset(199, 66)]);
    line(const [
      Offset(165, 23),
      Offset(142, 75),
      Offset(108, 75),
      Offset(81, 38),
    ]);
    line(const [Offset(31, 24), Offset(87, 37), Offset(102, 36)]);
    line(const [
      Offset(173, 18),
      Offset(187, 20),
      Offset(187, 32),
      Offset(180, 32),
    ]);
    line(const [Offset(54, 52), Offset(101, 63)]);
    c.drawPath(
      Path()
        ..moveTo(96, 33)
        ..quadraticBezierTo(124, 3, 161, 25)
        ..lineTo(135, 42)
        ..lineTo(110, 42)
        ..close(),
      Paint()..color = const Color(0xffff7300),
    );
    c.drawPath(
      Path()
        ..moveTo(23, 18)
        ..lineTo(83, 31)
        ..lineTo(69, 36)
        ..lineTo(35, 29)
        ..close(),
      Paint()..color = const Color(0xffff7300),
    );
    c.drawCircle(const Offset(117, 58), 11, pen);
  }

  @override
  bool shouldRepaint(_Bike old) => old.ink != ink;
}
