import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../domain/demo_store.dart';
import '../widgets/common.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.store});
  final DemoStore store;

  @override
  Widget build(BuildContext context) {
    final todayIndex = DateTime.now()
            .toUtc()
            .subtract(const Duration(hours: 5))
            .weekday -
        1;
    const sample = <double>[.80, 1, .67, .83, 1, .67, .75];
    final points = List<double?>.generate(7, (i) {
      if (i < todayIndex) return sample[i];
      if (i == todayIndex) return store.proportion;
      return null;
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeading(
          eyebrow: 'Mi historial',
          title: 'Mi progreso',
          subtitle: 'Comprende tus registros y posibles barreras.',
          trailing: VBadge('Seguimiento semanal', icon: Icons.trending_up),
        ),
        LayoutBuilder(builder: (context, constraints) {
          final mobile = constraints.maxWidth < 620;
          final columns = mobile ? 1 : 3;
          final width = (constraints.maxWidth - 18 * (columns - 1)) / columns;
          return Wrap(spacing: 18, runSpacing: 12, children: [
            SizedBox(width: width, child: MetricCard(
              icon: Icons.check_circle_outline,
              label: 'Confirmadas hoy',
              value: '${store.confirmed} de ${store.medications.length}',
              tint: VColors.mint,
            )),
            SizedBox(width: width, child: MetricCard(
              icon: Icons.show_chart,
              label: 'Registro diario',
              value: '${(store.proportion * 100).round()}%',
              tint: VColors.lavender,
            )),
            SizedBox(width: width, child: MetricCard(
              icon: Icons.help_outline,
              label: 'Barreras',
              value: '${store.difficulties}',
              tint: VColors.peach,
            )),
          ]);
        }),
        const SizedBox(height: 20),
        LayoutBuilder(builder: (context, constraints) {
          final chart = _WeeklyChart(values: points);
          final balance = _DoseBalance(store: store);
          if (constraints.maxWidth >= 760) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: chart),
                const SizedBox(width: 20),
                Expanded(flex: 2, child: balance),
              ],
            );
          }
          return Column(children: [
            chart,
            const SizedBox(height: 18),
            balance,
          ]);
        }),
        const SizedBox(height: 20),
        SurfaceCard(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Kicker('Identificación de barreras'),
            const SizedBox(height: 5),
            Text('¿Qué dificultades aparecieron?',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 17),
            if (store.difficulties == 0)
              Container(
                padding: const EdgeInsets.all(19),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4FAF7),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Row(children: [
                  Icon(Icons.volunteer_activism_outlined, color: VColors.brand),
                  SizedBox(width: 10),
                  Expanded(child: Text('Aún no has registrado dificultades en esta sesión.',
                      style: TextStyle(color: VColors.muted, fontSize: 12))),
                ]),
              ),
            for (final medication in store.medications)
              if (store.stateFor(medication.id) == DoseState.difficulty)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.volunteer_activism_outlined,
                      color: VColors.brand),
                  title: Text(medication.name),
                  subtitle: Text(store.difficultyFor(medication.id) ?? 'Sin detalle'),
                ),
          ],
        )),
        const SizedBox(height: 18),
        const SafetyNote(text: 'Los porcentajes reflejan declaraciones del '
            'paciente, no ingesta verificada. Los días anteriores son '
            'ilustrativos. Las dificultades no reciben penalizaciones.'),
      ],
    );
  }
}

class _WeeklyChart extends StatelessWidget {
  const _WeeklyChart({required this.values});
  final List<double?> values;

  @override
  Widget build(BuildContext context) => SurfaceCard(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Kicker('Esta semana'),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(child: Text('Confirmaciones',
                style: Theme.of(context).textTheme.titleLarge)),
            const VBadge('Ejemplo + hoy', shade: VBadgeShade.gray),
          ]),
          const SizedBox(height: 24),
          SizedBox(height: 230, child: CustomPaint(
            painter: _AreaChartPainter(values),
            child: const SizedBox.expand(),
          )),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            for (final day in ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'])
              Text(day, style: const TextStyle(color: VColors.muted, fontSize: 11)),
          ]),
          const SizedBox(height: 20),
          const Text('Los días anteriores contienen valores ficticios; '
              'hoy refleja esta sesión.',
              style: TextStyle(color: VColors.muted, fontSize: 11)),
        ],
      ));
}

class _AreaChartPainter extends CustomPainter {
  const _AreaChartPainter(this.values);
  final List<double?> values;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    final grid = Paint()
      ..color = const Color(0xFFEAF0EE)
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = height * i / 4;
      canvas.drawLine(Offset(5, y), Offset(width - 5, y), grid);
    }

    final visible = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final v = values[i];
      if (v != null) {
        visible.add(Offset(width * (i + .5) / values.length,
            height * (1 - v.clamp(0.0, 1.0))));
      }
    }
    if (visible.isEmpty) return;
    final path = Path()..moveTo(visible.first.dx, visible.first.dy);
    for (final offset in visible.skip(1)) {
      path.lineTo(offset.dx, offset.dy);
    }
    final area = Path.from(path)
      ..lineTo(visible.last.dx, height)
      ..lineTo(visible.first.dx, height)
      ..close();
    canvas.drawPath(area, Paint()
      ..shader = const LinearGradient(
        colors: [Color(0x4027B69A), Color(0x0027B69A)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, width, height)));
    canvas.drawPath(path, Paint()
      ..color = const Color(0xFF20AC8F)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke);
    for (final offset in visible) {
      canvas.drawCircle(offset, 5, Paint()..color = Colors.white);
      canvas.drawCircle(offset, 3.5, Paint()..color = const Color(0xFF20AC8F));
    }
  }

  @override
  bool shouldRepaint(covariant _AreaChartPainter oldDelegate) =>
      oldDelegate.values.toString() != values.toString();
}

class _DoseBalance extends StatelessWidget {
  const _DoseBalance({required this.store});
  final DemoStore store;

  @override
  Widget build(BuildContext context) => SurfaceCard(child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Kicker('Hoy'),
          const SizedBox(height: 5),
          Text('Balance de dosis',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 20),
          Center(child: RingProgress(value: store.proportion)),
          const SizedBox(height: 24),
          _legend('Confirmadas', store.confirmed, const Color(0xFF20B595)),
          _legend('Con dificultad', store.difficulties, const Color(0xFFEFB969)),
          _legend('Sin confirmar', store.pending, const Color(0xFFD5E3E2)),
        ],
      ));

  Widget _legend(String label, int count, Color dot) => Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: VColors.stroke))),
        child: Row(children: [
          CircleAvatar(radius: 5, backgroundColor: dot),
          const SizedBox(width: 10),
          Expanded(child: Text(label,
              style: const TextStyle(color: VColors.muted, fontSize: 12))),
          Text('$count', style: const TextStyle(color: VColors.ink,
              fontWeight: FontWeight.w800)),
        ]),
      );
}
