import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Versión vectorial de Vi: cuerpo blanco, acento menta y corazón coral,
/// siguiendo el diseño del prototipo web original.
class ViMascot extends StatefulWidget {
  const ViMascot({super.key, this.size = 225, this.reducedMotion = false});
  final double size;
  final bool reducedMotion;

  @override
  State<ViMascot> createState() => _ViMascotState();
}

class _ViMascotState extends State<ViMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3800),
  );

  @override
  void initState() {
    super.initState();
    if (!widget.reducedMotion) _float.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant ViMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reducedMotion == oldWidget.reducedMotion) return;
    if (widget.reducedMotion) {
      _float.stop();
    } else {
      _float.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    final reduced = widget.reducedMotion ||
        (MediaQuery.maybeOf(context)?.disableAnimations ?? false);

    return Semantics(
      image: true,
      label: 'Vi, personaje blanco y verde menta con rostro sonriente',
      child: AnimatedBuilder(
        animation: _float,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, reduced ? 0 : -8 * math.sin(_float.value * math.pi)),
          child: child,
        ),
        child: SizedBox(
          height: s,
          width: s,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: s * .83,
                height: s * .83,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0x12FFFFFF),
                  border: Border.all(color: const Color(0x1FFFFFFF), width: 22),
                ),
              ),
              Positioned(
                bottom: s * .055,
                child: Container(
                  width: s * .52,
                  height: s * .08,
                  decoration: BoxDecoration(
                    color: const Color(0x55043C34),
                    borderRadius: BorderRadius.circular(100),
                    boxShadow: const [BoxShadow(
                      color: Color(0x33043C34),
                      blurRadius: 16,
                    )],
                  ),
                ),
              ),
              Positioned(
                top: s * .24,
                child: Container(
                  width: s * .62,
                  height: s * .63,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Colors.white, Color(0xFFE1FFF2)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(s * .28),
                      topRight: Radius.circular(s * .28),
                      bottomLeft: Radius.circular(s * .23),
                      bottomRight: Radius.circular(s * .23),
                    ),
                    boxShadow: const [BoxShadow(
                      color: Color(0x6606443C),
                      blurRadius: 23,
                      offset: Offset(0, 13),
                    )],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        top: s * .24,
                        child: Row(
                          children: [
                            _eye(s),
                            SizedBox(width: s * .15),
                            _eye(s),
                          ],
                        ),
                      ),
                      Positioned(
                        top: s * .35,
                        child: CustomPaint(
                          size: Size(s * .11, s * .08),
                          painter: const _SmilePainter(),
                        ),
                      ),
                      Positioned(
                        bottom: s * .06,
                        child: Icon(Icons.favorite_rounded,
                            color: const Color(0xFFF38F92), size: s * .12),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: s * .19,
                child: Container(
                  width: s * .2,
                  height: s * .13,
                  decoration: BoxDecoration(
                    color: const Color(0xFF5EE9C3),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(s * .1),
                      topRight: Radius.circular(s * .1),
                      bottomLeft: Radius.circular(s * .025),
                      bottomRight: Radius.circular(s * .025),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _eye(double s) => Container(
        height: s * .056,
        width: s * .046,
        decoration: const BoxDecoration(
          color: Color(0xFF215459),
          shape: BoxShape.circle,
        ),
      );
}

class _SmilePainter extends CustomPainter {
  const _SmilePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF215459)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawArc(
      Rect.fromLTWH(1, 0, size.width - 2, size.height * 1.1),
      0,
      math.pi,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
