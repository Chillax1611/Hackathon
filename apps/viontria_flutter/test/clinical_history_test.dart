import 'package:flutter_test/flutter_test.dart';
import 'package:viontria/domain/clinical_history_data.dart';

void main() {
  test('el historial ficticio se puede filtrar por categoría', () {
    expect(DemoClinicalHistory.filtered(null), hasLength(4));
    expect(
      DemoClinicalHistory.filtered(ClinicalEntryType.consultation),
      hasLength(2),
    );
    expect(
      DemoClinicalHistory.filtered(ClinicalEntryType.exam).single.id,
      'exam_01',
    );
  });
}
