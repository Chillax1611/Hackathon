import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viontria/app/viontria_app.dart';

void main() {
  testWidgets('se abre el pastillero y permite confirmar una dosis ficticia',
      (tester) async {
    await tester.pumpWidget(const ViontriaApp());
    expect(find.text('¡Hola, Alex! 👋'), findsOneWidget);

    final abrirPastillero = find.widgetWithText(
      FilledButton,
      'Ir a mi pastillero',
    );
    expect(abrirPastillero, findsOneWidget);
    await tester.ensureVisible(abrirPastillero);
    await tester.pump();
    await tester.tap(abrirPastillero);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Mi pastillero virtual'), findsOneWidget);

    final confirm = find.byKey(const Key('confirm_2'));
    await tester.ensureVisible(confirm);
    await tester.pump();
    await tester.tap(confirm);
    await tester.pump();
    expect(find.text('Registrada · deshacer'), findsWidgets);
  });

  testWidgets('el historial filtra los registros ficticios', (tester) async {
    await tester.pumpWidget(const ViontriaApp());

    await tester.tap(find.byKey(const Key('mobile_tab_3')));
    await tester.pumpAndSettle();
    expect(find.text('Mi historial clínico'), findsOneWidget);
    expect(find.text('Consulta de seguimiento'), findsOneWidget);

    final examFilter = find.widgetWithText(ChoiceChip, 'Exámenes');
    await tester.ensureVisible(examFilter);
    await tester.pump();
    await tester.tap(examFilter);
    await tester.pumpAndSettle();

    expect(find.text('Revisión de exámenes'), findsOneWidget);
    expect(find.text('Consulta de seguimiento'), findsNothing);
  });

  testWidgets('el menú Más permite acceder al asistente Vi', (tester) async {
    await tester.pumpWidget(const ViontriaApp());

    await tester.tap(find.byKey(const Key('mobile_tab_4')));
    await tester.pumpAndSettle();
    expect(find.text('Más opciones'), findsOneWidget);

    await tester.tap(find.text('Asistente Vi'));
    // Vi tiene una animación continua; pumpAndSettle nunca terminaría.
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Más opciones'), findsNothing);
    expect(find.text('Conversa con Vi'), findsOneWidget);
  });
}
