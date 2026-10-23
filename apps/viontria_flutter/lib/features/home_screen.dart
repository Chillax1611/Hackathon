import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../domain/demo_store.dart';
import '../widgets/common.dart';
import '../widgets/vi_mascot.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.store,
    required this.openPillbox,
    required this.openAssistant,
    required this.openProgress,
    required this.onConfirm,
    required this.onUndo,
    required this.onDifficulty,
    required this.reducedMotion,
  });

  final DemoStore store;
  final VoidCallback openPillbox;
  final VoidCallback openAssistant;
  final VoidCallback openProgress;
  final ValueChanged<DemoMedication> onConfirm;
  final ValueChanged<DemoMedication> onUndo;
  final ValueChanged<DemoMedication> onDifficulty;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    final nowEcuador = DateTime.now().toUtc().subtract(const Duration(hours: 5));
    const weekdays = [
      'lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'
    ];
    const months = [
      'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
      'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'
    ];
    final dateLabel = '${weekdays[nowEcuador.weekday - 1]} '
        '${nowEcuador.day} de ${months[nowEcuador.month - 1]}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeading(
          eyebrow: 'Tu bienestar es lo primero',
          title: '¡Hola, Alex! 👋',
          subtitle: 'Hoy es $dateLabel. Avancemos a tu ritmo.',
          trailing: const VBadge('Mi día',
              icon: Icons.calendar_today_outlined, shade: VBadgeShade.gray),
        ),
        _WelcomeHero(openPillbox: openPillbox, reducedMotion: reducedMotion),
        const SizedBox(height: 21),
        LayoutBuilder(
          builder: (context, constraints) {
            final mobile = constraints.maxWidth < 620;
            final width = (constraints.maxWidth - (mobile ? 16 : 36)) / 3;
            return Wrap(
              spacing: mobile ? 8 : 18,
              runSpacing: 9,
              children: [
                _homeStat(width, mobile, Icons.check_circle_outline,
                    'Confirmadas hoy', '${store.confirmed} / ${store.medications.length}',
                    VColors.mint),
                _homeStat(width, mobile, Icons.schedule_outlined,
                    'Pendientes', '${store.pending}', VColors.peach),
                _homeStat(width, mobile, Icons.volunteer_activism_outlined,
                    'Dificultades', '${store.difficulties}', VColors.lavender),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            final list = _TodayMedications(
              store: store,
              onOpen: openPillbox,
              onConfirm: onConfirm,
              onDifficulty: onDifficulty,
              onUndo: onUndo,
            );
            final progress = _TodayProgress(store: store, onOpen: openProgress);
            if (constraints.maxWidth >= 760) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: list),
                  const SizedBox(width: 20),
                  Expanded(flex: 2, child: progress),
                ],
              );
            }
            return Column(
              children: [list, const SizedBox(height: 18), progress],
            );
          },
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: VColors.pale,
            border: Border.all(color: const Color(0xFFD6EBE3)),
            borderRadius: BorderRadius.circular(18),
          ),
          child: LayoutBuilder(builder: (context, constraints) {
            final mobile = constraints.maxWidth < 560;
            final content = Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFFC9EBE0),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.favorite,
                      color: VColors.brand, size: 24),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Recuerda: no tienes que hacerlo perfecto.',
                          style: TextStyle(color: Color(0xFF256257),
                              fontWeight: FontWeight.w800, fontSize: 15)),
                      SizedBox(height: 5),
                      Text('Si algo dificulta tu tratamiento, queremos '
                          'escucharte. Contar el motivo también es importante.',
                          style: TextStyle(color: Color(0xFF6B8F85),
                              fontSize: 12, height: 1.5)),
                    ],
                  ),
                ),
              ],
            );
            return mobile
                ? Column(children: [
                    content,
                    const SizedBox(height: 14),
                    VButton(label: 'Hablar con Vi', icon: Icons.arrow_forward,
                        onPressed: openAssistant,
                        kind: VButtonKind.outline, full: true),
                  ])
                : Row(children: [
                    Expanded(child: content),
                    const SizedBox(width: 14),
                    VButton(label: 'Hablar con Vi', icon: Icons.arrow_forward,
                        onPressed: openAssistant, kind: VButtonKind.outline),
                  ]);
          }),
        ),
      ],
    );
  }

  Widget _homeStat(double width, bool compact, IconData icon,
      String label, String value, Color tint) => SizedBox(
        width: width,
        child: compact
            ? SurfaceCard(
                padding: const EdgeInsets.all(11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 39,
                      width: 39,
                      decoration: BoxDecoration(color: tint,
                          borderRadius: BorderRadius.circular(12)),
                      child: Icon(icon, color: VColors.brand, size: 21),
                    ),
                    const SizedBox(height: 10),
                    Text(label,
                        maxLines: 2,
                        style: const TextStyle(color: VColors.muted,
                            fontSize: 9)),
                    const SizedBox(height: 5),
                    Text(value, style: const TextStyle(
                        color: VColors.ink, fontSize: 22,
                        fontWeight: FontWeight.w800)),
                  ],
                ),
              )
            : MetricCard(icon: icon, label: label, value: value, tint: tint),
      );
}

class _WelcomeHero extends StatelessWidget {
  const _WelcomeHero({required this.openPillbox, required this.reducedMotion});
  final VoidCallback openPillbox;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 275),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF16545A), Color(0xFF148F79)],
            begin: Alignment.centerLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(23),
          boxShadow: const [BoxShadow(
              color: Color(0x220E7263), blurRadius: 34, offset: Offset(0, 14))],
        ),
        clipBehavior: Clip.hardEdge,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final mobile = constraints.maxWidth < 620;
            final copy = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_awesome, color: Color(0xFFA5F6DB), size: 16),
                    SizedBox(width: 7),
                    Flexible(child: Text('TU COMPAÑERO DE BIENESTAR',
                        style: TextStyle(color: Color(0xFFA5F6DB),
                            fontWeight: FontWeight.w800, letterSpacing: 1.4,
                            fontSize: 10))),
                  ],
                ),
                const SizedBox(height: 17),
                const Text.rich(TextSpan(children: [
                  TextSpan(text: 'Un pequeño paso hoy,\n'),
                  TextSpan(text: 'un gran cuidado mañana.',
                      style: TextStyle(color: Color(0xFFB1F4DA))),
                ]), style: TextStyle(color: Colors.white,
                    fontSize: 27, height: 1.24, fontWeight: FontWeight.w800)),
                const SizedBox(height: 11),
                const Text('Tu tratamiento no es solo una lista de tareas. '
                    'Aquí tienes compañía para cada momento.',
                    style: TextStyle(color: Color(0xFFDBF3EC),
                        fontSize: 12, height: 1.7)),
                const SizedBox(height: 17),
                VButton(label: 'Ir a mi pastillero',
                    icon: Icons.arrow_forward_rounded,
                    kind: VButtonKind.white, onPressed: openPillbox),
              ],
            );

            if (!mobile) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 22),
                child: Row(
                  children: [
                    Expanded(flex: 3, child: copy),
                    const SizedBox(width: 12),
                    ViMascot(size: 215, reducedMotion: reducedMotion),
                  ],
                ),
              );
            }
            return Stack(
              children: [
                Positioned(
                  right: -50,
                  bottom: -28,
                  child: Opacity(
                    opacity: .96,
                  child: ViMascot(size: 160, reducedMotion: reducedMotion),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: SizedBox(
                    width: constraints.maxWidth - 48,
                    child: copy,
                  ),
                ),
              ],
            );
          },
        ),
      );
}

class _TodayMedications extends StatelessWidget {
  const _TodayMedications({
    required this.store,
    required this.onOpen,
    required this.onConfirm,
    required this.onUndo,
    required this.onDifficulty,
  });
  final DemoStore store;
  final VoidCallback onOpen;
  final ValueChanged<DemoMedication> onConfirm;
  final ValueChanged<DemoMedication> onUndo;
  final ValueChanged<DemoMedication> onDifficulty;

  @override
  Widget build(BuildContext context) => SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Kicker('Seguimiento diario'),
            const SizedBox(height: 4),
            Row(children: [
              Expanded(child: Text('Mis medicamentos de hoy',
                  style: Theme.of(context).textTheme.titleLarge)),
              TextButton.icon(
                onPressed: onOpen,
                label: const Text('Ver todos',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                icon: const Icon(Icons.arrow_forward, size: 16),
              ),
            ]),
            const SizedBox(height: 15),
            for (final medication in store.medications.take(3)) ...[
              _TodayMedication(
                  medication: medication,
                  state: store.stateFor(medication.id),
                  reason: store.difficultyFor(medication.id),
                  onConfirm: () => onConfirm(medication),
                  onUndo: () => onUndo(medication),
                  onDifficulty: () => onDifficulty(medication)),
              const SizedBox(height: 11),
            ],
          ],
        ),
      );
}

class _TodayMedication extends StatelessWidget {
  const _TodayMedication({
    required this.medication,
    required this.state,
    required this.reason,
    required this.onConfirm,
    required this.onUndo,
    required this.onDifficulty,
  });
  final DemoMedication medication;
  final DoseState state;
  final String? reason;
  final VoidCallback onConfirm;
  final VoidCallback onUndo;
  final VoidCallback onDifficulty;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          border: Border.all(color: VColors.stroke),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Row(children: [
              PillIllustration(color: medication.color),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(medication.name,
                        style: const TextStyle(color: VColors.ink,
                            fontSize: 12, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text('${medication.quantity} · ${medication.time}',
                        style: const TextStyle(color: VColors.muted, fontSize: 11)),
                  ],
                ),
              ),
              VBadge(switch (state) {
                DoseState.selfReportedTaken => 'Registrada',
                DoseState.difficulty => 'Dificultad',
                DoseState.pending => 'Pendiente',
              }, shade: switch (state) {
                DoseState.selfReportedTaken => VBadgeShade.mint,
                DoseState.difficulty => VBadgeShade.peach,
                DoseState.pending => VBadgeShade.gray,
              }),
            ]),
            const SizedBox(height: 12),
            if (state == DoseState.pending)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  VButton(label: 'Ya la tomé', icon: Icons.check,
                      compact: true, onPressed: onConfirm),
                  VButton(label: 'Tuve un problema', compact: true,
                      kind: VButtonKind.subtle, onPressed: onDifficulty),
                ],
              )
            else
              Row(
                children: [
                  Expanded(child: Text(
                      state == DoseState.selfReportedTaken
                          ? 'Confirmada por el paciente'
                          : (reason ?? 'Dificultad registrada'),
                      style: const TextStyle(color: VColors.muted, fontSize: 11))),
                  TextButton(onPressed: onUndo,
                      child: const Text('Deshacer', style: TextStyle(fontSize: 11))),
                ],
              ),
          ],
        ),
      );
}

class _TodayProgress extends StatelessWidget {
  const _TodayProgress({required this.store, required this.onOpen});
  final DemoStore store;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Kicker('Continuidad'),
            const SizedBox(height: 5),
            Row(children: [
              Expanded(child: Text('Tu progreso de hoy',
                  style: Theme.of(context).textTheme.titleLarge)),
              const Icon(Icons.trending_up, color: VColors.brand),
            ]),
            const SizedBox(height: 20),
            Center(child: RingProgress(value: store.proportion)),
            const SizedBox(height: 19),
            Text('Has confirmado ${store.confirmed} de '
                '${store.medications.length} dosis programadas en esta sesión.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: VColors.muted,
                    fontSize: 12, height: 1.5)),
            const SizedBox(height: 19),
            VButton(label: 'Revisar mi progreso',
                icon: Icons.arrow_forward_rounded, kind: VButtonKind.soft,
                full: true, onPressed: onOpen),
          ],
        ),
      );
}
