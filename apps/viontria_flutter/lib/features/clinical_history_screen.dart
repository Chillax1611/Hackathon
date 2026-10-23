import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../domain/clinical_history_data.dart';
import '../widgets/common.dart';

class ClinicalHistoryScreen extends StatefulWidget {
  const ClinicalHistoryScreen({super.key});

  @override
  State<ClinicalHistoryScreen> createState() => _ClinicalHistoryScreenState();
}

class _ClinicalHistoryScreenState extends State<ClinicalHistoryScreen> {
  ClinicalEntryType? selectedFilter;

  @override
  Widget build(BuildContext context) {
    final records = DemoClinicalHistory.filtered(selectedFilter);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeading(
          eyebrow: 'Tu información, organizada',
          title: 'Mi historial clínico',
          subtitle: 'Consulta antecedentes y atenciones en un solo lugar.',
        ),
        const _ClinicalOverview(),
        const SizedBox(height: 19),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Mis antecedentes',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 5),
              const Text(
                'Condiciones únicamente ilustrativas, no diagnósticos.',
                style: TextStyle(color: VColors.muted),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 9,
                runSpacing: 7,
                children: DemoClinicalHistory.conditions
                    .map((condition) => Chip(
                          avatar: const Icon(Icons.favorite_outline,
                              size: 18, color: VColors.brandDark),
                          label: Text(condition),
                          backgroundColor: VColors.mint,
                          side: BorderSide.none,
                        ))
                    .toList(),
              ),
              const SizedBox(height: 15),
              const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: VColors.brandDark, size: 20),
                  SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Alergias: sin información en esta demostración. '
                      'Esto no significa que la persona no tenga alergias.',
                      style: TextStyle(color: VColors.ink, height: 1.45),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: Text('Línea de tiempo clínica',
                  style: Theme.of(context).textTheme.titleLarge),
            ),
            Text('${records.length} registros',
                style: const TextStyle(color: VColors.muted)),
          ],
        ),
        const SizedBox(height: 13),
        Wrap(
          key: const Key('clinical_filters'),
          spacing: 9,
          runSpacing: 6,
          children: [
            _filterChip('Todos', null),
            _filterChip('Consultas', ClinicalEntryType.consultation),
            _filterChip('Exámenes', ClinicalEntryType.exam),
            _filterChip('Indicaciones', ClinicalEntryType.plan),
          ],
        ),
        const SizedBox(height: 14),
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          child: Column(
            key: ValueKey(selectedFilter),
            children: [
              for (final record in records) ...[
                _RecordCard(record: record),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
        const SizedBox(height: 9),
        const SafetyNote(
          text: 'Historial demostrativo y de solo lectura. No ingreses '
              'información sanitaria real: todavía no existen autenticación, '
              'almacenamiento seguro ni control de acceso a expedientes.',
        ),
      ],
    );
  }

  Widget _filterChip(String label, ClinicalEntryType? type) => ChoiceChip(
        label: Text(label),
        selected: selectedFilter == type,
        onSelected: (_) => setState(() => selectedFilter = type),
        selectedColor: VColors.mint,
        side: const BorderSide(color: VColors.stroke),
        showCheckmark: false,
      );
}

class _ClinicalOverview extends StatelessWidget {
  const _ClinicalOverview();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(23),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF164E55), Color(0xFF277C7C)],
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0x33FFFFFF),
                borderRadius: BorderRadius.circular(17),
              ),
              child: const Icon(Icons.folder_shared_outlined,
                  size: 35, color: Colors.white),
            ),
            const SizedBox(width: 15),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Expediente de Alex',
                      style: TextStyle(
                        fontSize: 20,
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      )),
                  SizedBox(height: 5),
                  Text('Datos ficticios · Solo para explorar el diseño',
                      style: TextStyle(
                        color: Color(0xFFD8F1ED),
                        height: 1.4,
                      )),
                ],
              ),
            ),
          ],
        ),
      );
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.record});

  final DemoClinicalEntry record;

  @override
  Widget build(BuildContext context) {
    final icon = switch (record.type) {
      ClinicalEntryType.consultation => Icons.medical_services_outlined,
      ClinicalEntryType.exam => Icons.biotech_outlined,
      ClinicalEntryType.plan => Icons.assignment_outlined,
    };
    final label = switch (record.type) {
      ClinicalEntryType.consultation => 'Consulta',
      ClinicalEntryType.exam => 'Examen',
      ClinicalEntryType.plan => 'Indicación simulada',
    };

    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          key: Key('clinical_${record.id}'),
          tilePadding: const EdgeInsets.symmetric(horizontal: 5),
          childrenPadding: const EdgeInsets.fromLTRB(10, 0, 10, 13),
          leading: CircleAvatar(
            backgroundColor: VColors.mint,
            child: Icon(icon, color: VColors.brandDark),
          ),
          title: Text(record.title,
              style: const TextStyle(
                color: VColors.ink,
                fontWeight: FontWeight.w700,
              )),
          subtitle: Text('${record.dateLabel} · $label',
              style: const TextStyle(color: VColors.muted)),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(record.summary,
                      style: const TextStyle(
                        color: VColors.ink,
                        fontWeight: FontWeight.w600,
                      )),
                  const SizedBox(height: 8),
                  Text(record.detail,
                      style: const TextStyle(
                          color: VColors.muted, height: 1.5)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
