import 'package:flutter/material.dart';

import '../domain/demo_store.dart';
import '../features/assistant_screen.dart';
import '../features/clinical_history_screen.dart';
import '../features/home_screen.dart';
import '../features/pharmacy_screen.dart';
import '../features/pillbox_screen.dart';
import '../features/progress_screen.dart';
import '../features/support_screen.dart';
import '../widgets/common.dart';
import 'theme.dart';

class _Section {
  const _Section(this.label, this.icon);
  final String label;
  final IconData icon;
}

class ViontriaApp extends StatefulWidget {
  const ViontriaApp({super.key});

  @override
  State<ViontriaApp> createState() => _ViontriaAppState();
}

class _ViontriaAppState extends State<ViontriaApp> {
  static const sections = <_Section>[
    _Section('Inicio', Icons.home_outlined),
    _Section('Mi pastillero', Icons.medication_outlined),
    _Section('Mi progreso', Icons.bar_chart_rounded),
    _Section('Historial médico', Icons.folder_shared_outlined),
    _Section('Asistente Vi', Icons.chat_bubble_outline_rounded),
    _Section('Red de apoyo', Icons.people_outline),
    _Section('Medicamentos', Icons.location_on_outlined),
  ];

  static const mobileSections = <_Section>[
    _Section('Inicio', Icons.home_outlined),
    _Section('Pastillero', Icons.medication_outlined),
    _Section('Progreso', Icons.bar_chart_rounded),
    _Section('Historial', Icons.folder_shared_outlined),
    _Section('Más', Icons.grid_view_outlined),
  ];

  final DemoStore store = DemoStore();
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();
  int selectedTab = 0;
  bool reducedMotion = false;

  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  void go(int index) => setState(() => selectedTab = index);

  void notify(String message) {
    messengerKey.currentState?.hideCurrentSnackBar();
    messengerKey.currentState?.showSnackBar(SnackBar(
      content: Row(
        children: [
          const Icon(Icons.auto_awesome, color: Color(0xFF8CF1D4), size: 19),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
        ],
      ),
      duration: const Duration(seconds: 4),
      backgroundColor: VColors.sidebar,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ));
  }

  void confirm(DemoMedication medication) {
    store.confirm(medication.id);
    notify('¡Gracias por confirmar! Registrado solo en esta sesión.');
  }

  void undo(DemoMedication medication) {
    store.reset(medication.id);
    notify('Registro ficticio revertido.');
  }

  void difficulty(DemoMedication medication) {
    final context = navigatorKey.currentContext;
    if (context == null) return;
    final choices = <(String, IconData)>[
      ('Olvidé la dosis', Icons.schedule_outlined),
      ('Sentí molestias', Icons.favorite_border),
      ('No conseguí el medicamento', Icons.medication_outlined),
      ('Tengo dudas o miedo', Icons.help_outline),
      ('Dificultad económica', Icons.volunteer_activism_outlined),
      ('Otro motivo', Icons.chat_bubble_outline),
    ];
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => SafeArea(
        child: Container(
          margin: const EdgeInsets.all(14),
          padding: const EdgeInsets.all(24),
          constraints: const BoxConstraints(maxWidth: 510),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(23),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Kicker('Estamos contigo'),
                const SizedBox(height: 9),
                Text('¿Qué dificultó tu toma?',
                    style: Theme.of(sheetContext).textTheme.headlineMedium),
                const SizedBox(height: 7),
                const Text('Contarlo es importante. No penalizamos las dificultades.'),
                const SizedBox(height: 16),
                for (final (reason, icon) in choices)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: const Color(0xFFFBFDFC),
                      borderRadius: BorderRadius.circular(11),
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                          side: const BorderSide(color: VColors.stroke),
                        ),
                        leading: Icon(icon, color: VColors.brand),
                        title: Text(reason, style: const TextStyle(fontSize: 13)),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          store.reportDifficulty(medication.id, reason);
                          Navigator.of(sheetContext).pop();
                          notify('Gracias por contar lo ocurrido. No estás solo/a.');
                        },
                      ),
                    ),
                  ),
                const SizedBox(height: 4),
                const Text('Clasificación ficticia; no equivale a una evaluación clínica.',
                    style: TextStyle(fontSize: 11, color: VColors.muted)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget selectedScreen() => switch (selectedTab) {
        0 => HomeScreen(
            store: store,
            openPillbox: () => go(1),
            openAssistant: () => go(4),
            openProgress: () => go(2),
            onConfirm: confirm,
            onUndo: undo,
            onDifficulty: difficulty,
            reducedMotion: reducedMotion,
          ),
        1 => PillboxScreen(
            store: store,
            onConfirm: confirm,
            onUndo: undo,
            onDifficulty: difficulty,
            onNotify: notify,
          ),
        2 => ProgressScreen(store: store),
        3 => const ClinicalHistoryScreen(),
        4 => AssistantScreen(onNotify: notify, reducedMotion: reducedMotion),
        5 => const SupportScreen(),
        6 => PharmacyScreen(onNotify: notify),
        _ => _MoreScreen(go: go),
      };

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'VIONTRIA · Tu salud, cada día',
        debugShowCheckedModeBanner: false,
        theme: buildViontriaTheme(),
        navigatorKey: navigatorKey,
        scaffoldMessengerKey: messengerKey,
        home: AnimatedBuilder(
          animation: store,
          builder: (context, _) => LayoutBuilder(
            builder: (context, constraints) {
              final desktop = constraints.maxWidth > 900;
              return Scaffold(
                body: SafeArea(
                  child: Row(
                    children: [
                      if (desktop)
                        SizedBox(
                          width: constraints.maxWidth < 1170 ? 225 : 255,
                          child: _DesktopSidebar(
                            selectedTab: selectedTab,
                            sections: sections,
                            onSelect: go,
                          ),
                        ),
                      Expanded(
                        child: Column(
                          children: [
                            _TopBar(
                              desktop: desktop,
                              section: selectedTab == 7
                                  ? 'Más opciones'
                                  : sections[selectedTab].label,
                              reducedMotion: reducedMotion,
                              toggleMotion: () => setState(
                                  () => reducedMotion = !reducedMotion),
                              onNotifications: () => notify(
                                  'Los recordatorios se integrarán en una próxima fase.'),
                            ),
                            Expanded(
                              child: SingleChildScrollView(
                                key: ValueKey('screen_scroll_$selectedTab'),
                                padding: EdgeInsets.fromLTRB(
                                  desktop ? (constraints.maxWidth < 1170 ? 28 : 48) : 15,
                                  desktop ? 30 : 18,
                                  desktop ? (constraints.maxWidth < 1170 ? 28 : 48) : 15,
                                  desktop ? 36 : 23,
                                ),
                                child: Center(
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(maxWidth: 1230),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        const _DemoNotice(),
                                        const SizedBox(height: 28),
                                        AnimatedSwitcher(
                                          duration: Duration(
                                              milliseconds: reducedMotion ? 0 : 250),
                                          child: KeyedSubtree(
                                            key: ValueKey(selectedTab),
                                            child: selectedScreen(),
                                          ),
                                        ),
                                        const SizedBox(height: 34),
                                        const Divider(color: VColors.stroke),
                                        const Padding(
                                          padding: EdgeInsets.symmetric(vertical: 15),
                                          child: Wrap(
                                            alignment: WrapAlignment.spaceBetween,
                                            runSpacing: 8,
                                            children: [
                                              Text('VIONTRIA · Tu tratamiento, nuestra prioridad',
                                                  style: TextStyle(fontSize: 11,
                                                      color: VColors.muted)),
                                              Text('Prototipo demostrativo · No usar para decisiones médicas',
                                                  style: TextStyle(fontSize: 11,
                                                      color: VColors.muted)),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                bottomNavigationBar: desktop
                    ? null
                    : _MobileNavigation(
                        sections: mobileSections,
                        selected: selectedTab < 4 ? selectedTab : 4,
                        onSelect: (index) => go(index == 4 ? 7 : index),
                      ),
              );
            },
          ),
        ),
      );
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({
    required this.selectedTab,
    required this.sections,
    required this.onSelect,
  });
  final int selectedTab;
  final List<_Section> sections;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => Container(
        color: VColors.sidebar,
        padding: const EdgeInsets.fromLTRB(19, 30, 19, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    color: const Color(0xFF29B99B),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(Icons.monitor_heart_rounded, color: Colors.white),
                ),
                const SizedBox(width: 11),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('VIONTRIA', style: TextStyle(
                          color: Colors.white, fontSize: 20,
                          fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                      Text('Tu salud, cada día', style: TextStyle(
                          color: Color(0xFFA4C6C7), fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 52),
            const Padding(
              padding: EdgeInsets.only(left: 14, bottom: 15),
              child: Text('TU ESPACIO', style: TextStyle(
                color: Color(0xFF7FA5A8), fontSize: 10,
                fontWeight: FontWeight.w800, letterSpacing: 2,
              )),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: sections.length,
                itemBuilder: (context, index) {
                  final active = selectedTab == index;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Material(
                      color: active ? const Color(0xFF24796E) : Colors.transparent,
                      borderRadius: BorderRadius.circular(13),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(13),
                        onTap: () => onSelect(index),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 15, vertical: 14),
                          decoration: active
                              ? const BoxDecoration(
                                  border: Border(
                                    left: BorderSide(color: Color(0xFF77EAD5), width: 3)),
                                )
                              : null,
                          child: Row(
                            children: [
                              Icon(sections[index].icon,
                                  size: 20,
                                  color: active ? Colors.white : VColors.sidebarText),
                              const SizedBox(width: 13),
                              Expanded(child: Text(sections[index].label,
                                  style: TextStyle(
                                    color: active ? Colors.white : VColors.sidebarText,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ))),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF28605E), Color(0xFF16454B)],
                ),
                border: Border.all(color: const Color(0xFF3A6B6C)),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.auto_awesome, color: Color(0xFF8FF2D8), size: 23),
                  const SizedBox(height: 11),
                  const Text('Cada paso cuenta', style: TextStyle(
                      color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 7),
                  const Text('No importa si hoy fue difícil. Estamos aquí para acompañarte.',
                      style: TextStyle(color: Color(0xFFBCD5D1),
                          fontSize: 12, height: 1.6)),
                  TextButton.icon(
                    onPressed: () => onSelect(4),
                    label: const Text('Hablar con Vi', style: TextStyle(
                        color: Color(0xFF92F0DC), fontSize: 12,
                        fontWeight: FontWeight.w800)),
                    icon: const Icon(Icons.arrow_forward,
                        size: 15, color: Color(0xFF92F0DC)),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(4, 20, 0, 0),
              child: Row(
                children: [
                  Icon(Icons.verified_user_outlined, color: Color(0xFF729B9C), size: 15),
                  SizedBox(width: 8),
                  Text('Sin datos clínicos reales', style: TextStyle(
                      color: Color(0xFF729B9C), fontSize: 10)),
                ],
              ),
            ),
          ],
        ),
      );
}

class _MobileNavigation extends StatelessWidget {
  const _MobileNavigation({
    required this.sections,
    required this.selected,
    required this.onSelect,
  });
  final List<_Section> sections;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: VColors.stroke)),
          boxShadow: [BoxShadow(color: Color(0x1524473E), blurRadius: 25)],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
            child: Row(
              children: List.generate(sections.length, (index) {
                final active = selected == index;
                return Expanded(
                  child: InkWell(
                    key: Key('mobile_tab_$index'),
                    onTap: () => onSelect(index),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(sections[index].icon,
                              size: 22,
                              color: active ? VColors.brand : const Color(0xFF8AA1A0)),
                          const SizedBox(height: 4),
                          Text(sections[index].label,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                color: active ? VColors.brandDark : const Color(0xFF8AA1A0),
                                fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                              )),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      );
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.desktop,
    required this.section,
    required this.reducedMotion,
    required this.toggleMotion,
    required this.onNotifications,
  });
  final bool desktop;
  final String section;
  final bool reducedMotion;
  final VoidCallback toggleMotion;
  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context) => Container(
        height: desktop ? 86 : 73,
        padding: EdgeInsets.symmetric(horizontal: desktop ? 45 : 18),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(bottom: BorderSide(color: VColors.stroke)),
        ),
        child: Row(
          children: [
            if (desktop) ...[
              const Text('Mi espacio de salud', style: TextStyle(
                  color: VColors.muted, fontSize: 12)),
              const SizedBox(width: 10),
              const Icon(Icons.chevron_right, color: VColors.muted, size: 16),
              const SizedBox(width: 10),
              Flexible(child: Text(section, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFF38585E),
                      fontWeight: FontWeight.w800, fontSize: 12))),
            ] else ...[
              const Icon(Icons.monitor_heart_outlined,
                  color: VColors.brandDark, size: 24),
              const SizedBox(width: 9),
              const Text('VIONTRIA', style: TextStyle(
                  color: VColors.brandDark, fontWeight: FontWeight.w900,
                  letterSpacing: 1, fontSize: 18)),
            ],
            const Spacer(),
            IconButton(
              tooltip: reducedMotion ? 'Activar animaciones' : 'Reducir movimiento',
              onPressed: toggleMotion,
              icon: Icon(reducedMotion ? Icons.motion_photos_off : Icons.tune_rounded,
                  color: VColors.muted, size: 21),
            ),
            IconButton(
              tooltip: 'Recordatorios',
              onPressed: onNotifications,
              icon: const Icon(Icons.notifications_none,
                  color: VColors.muted, size: 22),
            ),
            const SizedBox(width: 6),
            const CircleAvatar(
              radius: 18,
              backgroundColor: Color(0xFFD9EEE7),
              child: Text('A', style: TextStyle(
                  color: VColors.brandDark, fontWeight: FontWeight.w800)),
            ),
            if (desktop) ...[
              const SizedBox(width: 10),
              const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Alex', style: TextStyle(
                      color: VColors.ink, fontWeight: FontWeight.w800,
                      fontSize: 12)),
                  Text('Paciente demo', style: TextStyle(
                      color: VColors.muted, fontSize: 10)),
                ],
              ),
            ],
          ],
        ),
      );
}

class _DemoNotice extends StatelessWidget {
  const _DemoNotice();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFDF1),
          border: Border.all(color: const Color(0xFFE7E6D6)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, color: Color(0xFFD6AE49), size: 18),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Prototipo privado. Los medicamentos y datos iniciales son '
                'ficticios. No ingreses información clínica real.',
                style: TextStyle(color: Color(0xFF817855),
                    fontSize: 12, height: 1.5),
              ),
            ),
          ],
        ),
      );
}

class _MoreScreen extends StatelessWidget {
  const _MoreScreen({required this.go});
  final ValueChanged<int> go;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeading(
            eyebrow: 'Tu espacio',
            title: 'Más opciones',
            subtitle: 'Accede a las herramientas de acompañamiento.',
          ),
          SurfaceCard(
            padding: const EdgeInsets.all(9),
            child: Column(
              children: [
                _moreTile('Asistente Vi', 'Conversa y expresa tus dificultades',
                    Icons.chat_bubble_outline, () => go(4)),
                const Divider(height: 1, color: VColors.stroke),
                _moreTile('Red de apoyo', 'Acompañamiento familiar simulado',
                    Icons.people_outline, () => go(5)),
                const Divider(height: 1, color: VColors.stroke),
                _moreTile('Medicamentos', 'Orientación de disponibilidad',
                    Icons.location_on_outlined, () => go(6)),
              ],
            ),
          ),
        ],
      );

  Widget _moreTile(String label, String subtitle, IconData icon, VoidCallback onTap) =>
      ListTile(
        leading: CircleAvatar(
          backgroundColor: VColors.mint,
          child: Icon(icon, color: VColors.brandDark),
        ),
        title: Text(label, style: const TextStyle(
            color: VColors.ink, fontWeight: FontWeight.w800)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right, color: VColors.muted),
        onTap: onTap,
      );
}
