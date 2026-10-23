/// Tipos de registro que se presentan únicamente como ejemplo visual.
enum ClinicalEntryType { consultation, exam, plan }

class DemoClinicalEntry {
  const DemoClinicalEntry({
    required this.id,
    required this.dateLabel,
    required this.title,
    required this.type,
    required this.summary,
    required this.detail,
  });

  final String id;
  final String dateLabel;
  final String title;
  final ClinicalEntryType type;
  final String summary;
  final String detail;
}

/// No representa el expediente de una persona real ni contiene datos clínicos.
class DemoClinicalHistory {
  static const conditions = [
    'Condición crónica de ejemplo A',
    'Condición crónica de ejemplo B',
  ];

  /// Lista ordenada de más reciente a más antigua, sin persistencia.
  static const entries = <DemoClinicalEntry>[
    DemoClinicalEntry(
      id: 'visit_01',
      dateLabel: '12 oct 2026',
      title: 'Consulta de seguimiento',
      type: ClinicalEntryType.consultation,
      summary: 'Revisión general de seguimiento (simulación).',
      detail: 'Entrada de ejemplo para ilustrar una consulta. No incluye '
          'diagnósticos, recomendaciones ni decisiones clínicas reales.',
    ),
    DemoClinicalEntry(
      id: 'exam_01',
      dateLabel: '24 sep 2026',
      title: 'Revisión de exámenes',
      type: ClinicalEntryType.exam,
      summary: 'Documento de laboratorio ficticio.',
      detail: 'En una futura versión se podrán consultar resultados '
          'verificados y documentos autorizados. Aquí no hay valores médicos.',
    ),
    DemoClinicalEntry(
      id: 'plan_01',
      dateLabel: '02 sep 2026',
      title: 'Registro del plan de atención',
      type: ClinicalEntryType.plan,
      summary: 'Actualización del plan en una consulta simulada.',
      detail: 'Este registro no modifica el pastillero ni constituye '
          'una indicación de tratamiento o ajuste de dosis.',
    ),
    DemoClinicalEntry(
      id: 'visit_00',
      dateLabel: '15 ago 2026',
      title: 'Primera valoración',
      type: ClinicalEntryType.consultation,
      summary: 'Registro de visita ficticia.',
      detail: 'Ejemplo visual de cómo se presentaría una atención '
          'previa dentro de la línea de tiempo.',
    ),
  ];

  static List<DemoClinicalEntry> filtered(ClinicalEntryType? type) =>
      entries.where((entry) => type == null || entry.type == type).toList();
}
