import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../domain/demo_store.dart';
import '../widgets/common.dart';

class PillboxScreen extends StatefulWidget {
  const PillboxScreen({
    super.key,
    required this.store,
    required this.onConfirm,
    required this.onUndo,
    required this.onDifficulty,
    required this.onNotify,
  });
  final DemoStore store;
  final ValueChanged<DemoMedication> onConfirm;
  final ValueChanged<DemoMedication> onUndo;
  final ValueChanged<DemoMedication> onDifficulty;
  final ValueChanged<String> onNotify;

  @override
  State<PillboxScreen> createState() => _PillboxScreenState();
}

class _PillboxScreenState extends State<PillboxScreen> {
  late int selectedDay = today.weekday - 1;

  DateTime get today => DateTime.now().toUtc().subtract(const Duration(hours: 5));

  Future<void> addExample() async {
    final name = TextEditingController();
    final quantity = TextEditingController();
    var selectedTime = const TimeOfDay(hour: 8, minute: 0);
    final form = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Añadir un medicamento de ejemplo'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 390),
            child: Form(
              key: form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Kicker('Solo datos ficticios'),
                  const SizedBox(height: 8),
                  const Text('Los cambios se perderán al cerrar esta sesión.',
                      style: TextStyle(color: VColors.muted, fontSize: 12)),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: name,
                    maxLength: 60,
                    decoration: const InputDecoration(labelText: 'Nombre del ejemplo'),
                    validator: (value) => (value?.trim().isEmpty ?? true)
                        ? 'Escribe un nombre ficticio'
                        : null,
                  ),
                  const SizedBox(height: 9),
                  TextFormField(
                    controller: quantity,
                    maxLength: 60,
                    decoration: const InputDecoration(labelText: 'Cantidad ficticia'),
                    validator: (value) => (value?.trim().isEmpty ?? true)
                        ? 'Escribe una descripción ficticia'
                        : null,
                  ),
                  const SizedBox(height: 9),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: selectedTime,
                      );
                      if (time != null) {
                        setDialogState(() => selectedTime = time);
                      }
                    },
                    icon: const Icon(Icons.schedule_outlined),
                    label: Text('Hora: ${_timeLabel(selectedTime)}'),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar')),
            VButton(
              label: 'Añadir ejemplo',
              icon: Icons.add,
              onPressed: () {
                if (!form.currentState!.validate()) return;
                final okay = widget.store.addExample(
                  name: name.text,
                  quantity: quantity.text,
                  time: _timeLabel(selectedTime),
                );
                if (okay) {
                  Navigator.pop(context);
                  widget.onNotify('Medicamento ficticio añadido a esta sesión.');
                }
              },
            ),
          ],
        ),
      ),
    );
    name.dispose();
    quantity.dispose();
  }

  String _timeLabel(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    const dayNames = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
    final currentDay = today.weekday - 1;
    final monday = today.subtract(Duration(days: currentDay));
    final dates = List.generate(7, (index) => monday.add(Duration(days: index)));
    final enabledToday = selectedDay == currentDay;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeading(
          eyebrow: 'Control de tratamiento',
          title: 'Mi pastillero virtual',
          subtitle: 'Un espacio sencillo para registrar tus dosis.',
          trailing: VButton(
            label: 'Añadir ejemplo', icon: Icons.add,
            onPressed: addExample,
          ),
        ),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Esta semana', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 6),
                    const Text('Selecciona un día del pastillero.',
                        style: TextStyle(color: VColors.muted, fontSize: 12)),
                  ],
                )),
                const VBadge('Semana actual', icon: Icons.calendar_today_outlined),
              ]),
              const SizedBox(height: 20),
              Row(
                children: List.generate(7, (index) {
                  final active = selectedDay == index;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: index < 6 ? 5 : 0),
                      child: Material(
                        color: active ? const Color(0xFFE9F8F2)
                            : const Color(0xFFFCFEFD),
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          key: Key('day_$index'),
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => setState(() => selectedDay = index),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            decoration: BoxDecoration(
                              border: Border.all(
                                  color: active ? VColors.brand : VColors.stroke),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              children: [
                                Text(dayNames[index],
                                    style: const TextStyle(
                                        color: VColors.muted, fontSize: 10)),
                                const SizedBox(height: 6),
                                Text('${dates[index].day}', style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w800,
                                    color: VColors.ink)),
                                const SizedBox(height: 9),
                                CircleAvatar(
                                  radius: 3.5,
                                  backgroundColor: index < currentDay
                                      ? VColors.brand
                                      : index == currentDay
                                          ? const Color(0xFFEDB775)
                                          : const Color(0xFFD9E1DF),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        Row(children: [
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(enabledToday ? 'Dosis de hoy' : 'Dosis del ${dayNames[selectedDay]}',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 6),
              Text(enabledToday
                      ? 'Confirma solamente lo que realmente tomaste.'
                      : 'Los días anteriores y futuros requieren historial seguro.',
                  style: const TextStyle(color: VColors.muted, fontSize: 12)),
            ],
          )),
          VBadge('${widget.store.medications.length} programadas',
              shade: VBadgeShade.gray),
        ]),
        const SizedBox(height: 15),
        LayoutBuilder(builder: (context, constraints) {
          final cols = constraints.maxWidth >= 800
              ? 3
              : constraints.maxWidth >= 510
                  ? 2
                  : 1;
          final width = (constraints.maxWidth - 16 * (cols - 1)) / cols;
          return Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              for (final medication in widget.store.medications)
                SizedBox(
                  width: width,
                  child: _PillBoxCard(
                    medication: medication,
                    state: widget.store.stateFor(medication.id),
                    isToday: enabledToday,
                    onConfirm: () => widget.onConfirm(medication),
                    onUndo: () => widget.onUndo(medication),
                    onDifficulty: () => widget.onDifficulty(medication),
                  ),
                ),
            ],
          );
        }),
        const SizedBox(height: 19),
        if (MediaQuery.sizeOf(context).width < 560)
          Padding(
            padding: const EdgeInsets.only(bottom: 13),
            child: VButton(label: 'Añadir ejemplo',
                icon: Icons.add, onPressed: addExample, full: true),
          ),
        const SafetyNote(
          text: 'Una confirmación es autodeclarada; VIONTRIA no verifica '
              'físicamente la toma. Nunca dupliques, suspendas o cambies dosis '
              'por una sugerencia del prototipo.',
        ),
      ],
    );
  }
}

class _PillBoxCard extends StatelessWidget {
  const _PillBoxCard({
    required this.medication,
    required this.state,
    required this.isToday,
    required this.onConfirm,
    required this.onUndo,
    required this.onDifficulty,
  });
  final DemoMedication medication;
  final DoseState state;
  final bool isToday;
  final VoidCallback onConfirm;
  final VoidCallback onUndo;
  final VoidCallback onDifficulty;

  @override
  Widget build(BuildContext context) => SurfaceCard(
        padding: const EdgeInsets.all(19),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 260),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(children: [
                Text(medication.time,
                    style: const TextStyle(color: Color(0xFF467570),
                        fontSize: 12, fontWeight: FontWeight.w800)),
                const Spacer(),
                const Icon(Icons.schedule_outlined,
                    color: VColors.muted, size: 16),
              ]),
              const SizedBox(height: 14),
              PillIllustration(color: medication.color, large: true),
              const SizedBox(height: 12),
              Text(medication.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: VColors.ink,
                      fontSize: 15, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(medication.quantity, maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: VColors.muted, fontSize: 12)),
              const SizedBox(height: 16),
              if (!isToday)
                const VBadge('Solo vista ilustrativa', shade: VBadgeShade.gray)
              else if (state == DoseState.selfReportedTaken)
                VButton(label: 'Registrada · deshacer',
                    kind: VButtonKind.soft,
                    icon: Icons.check_circle_outline,
                    onPressed: onUndo, full: true)
              else if (state == DoseState.difficulty)
                VButton(label: 'Dificultad registrada',
                    kind: VButtonKind.subtle,
                    icon: Icons.favorite_outline,
                    onPressed: onDifficulty, full: true)
              else ...[
                VButton(key: Key('confirm_${medication.id}'),
                    label: 'Confirmar toma',
                    icon: Icons.check,
                    onPressed: onConfirm, full: true),
                const SizedBox(height: 4),
                TextButton(onPressed: onDifficulty,
                    child: const Text('No pude tomarla',
                        style: TextStyle(fontSize: 11))),
              ],
            ],
          ),
        ),
      );
}
