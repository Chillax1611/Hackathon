import 'package:flutter_test/flutter_test.dart';
import 'package:viontria/domain/demo_store.dart';

void main() {
  group('Registro autodeclarado de dosis (solo demostración)', () {
    late DemoStore store;

    setUp(() => store = DemoStore());
    tearDown(() => store.dispose());

    test('inicia con un registro ficticio confirmado', () {
      expect(store.confirmed, 1);
      expect(store.difficulties, 0);
      expect(store.pending, store.medications.length - 1);
    });

    test('confirmar actualiza la cuenta', () {
      store.confirm(2);
      expect(store.stateFor(2), DoseState.selfReportedTaken);
      expect(store.confirmed, 2);
      expect(store.proportion, 2 / store.medications.length);
    });

    test('registrar una barrera no cuenta como una toma', () {
      store.reportDifficulty(3, 'Olvido');
      expect(store.stateFor(3), DoseState.difficulty);
      expect(store.difficulties, 1);
      expect(store.confirmed, 1);
    });

    test('corregir devuelve a pendiente', () {
      store.confirm(1);
      store.reset(1);
      expect(store.stateFor(1), DoseState.pending);
      expect(store.confirmed, 0);
    });

    test('permite agregar solamente medicamentos ficticios validados', () {
      expect(store.addExample(name: '', quantity: '1', time: '09:00'), isFalse);
      expect(store.addExample(name: 'Ejemplo D', quantity: '1 unidad',
          time: '09:00'), isTrue);
      expect(store.medications.length, 4);
      expect(store.stateFor(4), DoseState.pending);
    });
  });
}
