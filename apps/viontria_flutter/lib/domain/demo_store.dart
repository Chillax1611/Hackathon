import 'package:flutter/foundation.dart';

/// Autodeclaración: nunca representa verificación física de una toma.
enum DoseState { pending, selfReportedTaken, difficulty }

enum PillColor { mint, peach, violet }

class DemoMedication {
  const DemoMedication({
    required this.id,
    required this.name,
    required this.quantity,
    required this.time,
    required this.color,
  });

  final int id;
  final String name;
  final String quantity;
  final String time;
  final PillColor color;
}

/// Datos exclusivamente ficticios, efímeros y sin conexiones externas.
class DemoStore extends ChangeNotifier {
  final List<DemoMedication> medications = [
    const DemoMedication(
      id: 1,
      name: 'Medicamento A',
      quantity: '1 comprimido (ejemplo)',
      time: '08:00',
      color: PillColor.mint,
    ),
    const DemoMedication(
      id: 2,
      name: 'Medicamento B',
      quantity: '1 unidad (ejemplo)',
      time: '14:00',
      color: PillColor.peach,
    ),
    const DemoMedication(
      id: 3,
      name: 'Medicamento C',
      quantity: '1 cápsula (ejemplo)',
      time: '20:00',
      color: PillColor.violet,
    ),
  ];

  final Map<int, DoseState> _states = {1: DoseState.selfReportedTaken};
  final Map<int, String> _difficulties = {};

  DoseState stateFor(int id) => _states[id] ?? DoseState.pending;
  String? difficultyFor(int id) => _difficulties[id];

  int get confirmed => medications
      .where((med) => stateFor(med.id) == DoseState.selfReportedTaken)
      .length;
  int get difficulties => medications
      .where((med) => stateFor(med.id) == DoseState.difficulty)
      .length;
  int get pending => medications.length - confirmed - difficulties;
  double get proportion =>
      medications.isEmpty ? 0 : confirmed / medications.length;

  void confirm(int id) {
    if (!medications.any((med) => med.id == id)) return;
    _states[id] = DoseState.selfReportedTaken;
    _difficulties.remove(id);
    notifyListeners();
  }

  void reportDifficulty(int id, String category) {
    if (!medications.any((med) => med.id == id)) return;
    _states[id] = DoseState.difficulty;
    _difficulties[id] = category;
    notifyListeners();
  }

  void reset(int id) {
    _states.remove(id);
    _difficulties.remove(id);
    notifyListeners();
  }

  bool addExample({
    required String name,
    required String quantity,
    required String time,
  }) {
    final safeName = name.trim();
    final safeQuantity = quantity.trim();
    if (safeName.isEmpty || safeQuantity.isEmpty ||
        safeName.length > 60 || safeQuantity.length > 60 ||
        !RegExp(r'^\d{2}:\d{2}$').hasMatch(time)) {
      return false;
    }

    final newId = medications.isEmpty
        ? 1
        : medications.map((med) => med.id).reduce((a, b) => a > b ? a : b) + 1;
    medications.add(DemoMedication(
      id: newId,
      name: safeName,
      quantity: safeQuantity,
      time: time,
      color: PillColor.values[(newId - 1) % PillColor.values.length],
    ));
    notifyListeners();
    return true;
  }
}
