import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Anel de progresso neon: trilho, marcas de minuto, arco com brilho e ponto na ponta.
class AnelPainter extends CustomPainter {
  final double progresso; // 0..1
  final Color a;
  final Color b;
  final double brilho;

  AnelPainter({required this.progresso, required this.a, required this.b, this.brilho = 1});

  @override
  void paint(Canvas canvas, Size size) {
    final centro = size.center(Offset.zero);
    final raio = size.shortestSide / 2 - 18;
    final espessura = size.shortestSide * 0.035;
    final rect = Rect.fromCircle(center: centro, radius: raio);
    const inicio = -math.pi / 2;
    final varredura = 2 * math.pi * progresso.clamp(0.0, 1.0);

    // marcas (60, uma por "minuto" da volta)
    final marca = Paint()..strokeCap = StrokeCap.round;
    for (var i = 0; i < 60; i++) {
      final ang = inicio + i * 2 * math.pi / 60;
      final grande = i % 5 == 0;
      final passou = i / 60 <= progresso;
      marca
        ..color = (passou ? a : Colors.white).withValues(alpha: passou ? 0.9 : (grande ? 0.28 : 0.12))
        ..strokeWidth = grande ? 2.4 : 1.2;
      final r1 = raio + espessura * 1.2;
      final r2 = r1 + (grande ? espessura * 1.1 : espessura * 0.6);
      canvas.drawLine(
        centro + Offset(math.cos(ang) * r1, math.sin(ang) * r1),
        centro + Offset(math.cos(ang) * r2, math.sin(ang) * r2),
        marca,
      );
    }

    // trilho
    canvas.drawCircle(
      centro,
      raio,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = espessura
        ..color = Colors.white.withValues(alpha: 0.07),
    );

    if (varredura <= 0) return;

    final gradiente = SweepGradient(
      colors: [b, a, a],
      stops: const [0.0, 0.6, 1.0],
      transform: const GradientRotation(inicio),
    ).createShader(rect);

    // brilho (arco desfocado por baixo)
    canvas.drawArc(
      rect,
      inicio,
      varredura,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = espessura * 2.2
        ..shader = gradiente
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 14 * brilho),
    );

    // arco principal
    canvas.drawArc(
      rect,
      inicio,
      varredura,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = espessura
        ..shader = gradiente,
    );

    // ponto na ponta
    final fimAng = inicio + varredura;
    final ponta = centro + Offset(math.cos(fimAng) * raio, math.sin(fimAng) * raio);
    canvas.drawCircle(ponta, espessura * 0.9, Paint()..color = a.withValues(alpha: 0.5)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    canvas.drawCircle(ponta, espessura * 0.45, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(AnelPainter old) =>
      old.progresso != progresso || old.a != a || old.b != b || old.brilho != brilho;
}
