import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../widgets/common.dart';

class PharmacyScreen extends StatefulWidget {
  const PharmacyScreen({super.key, required this.onNotify});
  final ValueChanged<String> onNotify;

  @override
  State<PharmacyScreen> createState() => _PharmacyScreenState();
}

class _PharmacyScreenState extends State<PharmacyScreen> {
  final TextEditingController query = TextEditingController();
  String? lastSearch;

  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeading(
            eyebrow: 'Acceso a medicamentos',
            title: 'Orientación de disponibilidad',
            subtitle: 'Una futura búsqueda por ubicación y establecimientos.',
            trailing: VBadge('Sin inventario conectado',
                icon: Icons.info_outline, shade: VBadgeShade.peach),
          ),
          SurfaceCard(child: Column(
            children: [
              Container(
                height: 67,
                width: 67,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5F7EE),
                  borderRadius: BorderRadius.circular(21),
                ),
                child: const Icon(Icons.location_on_outlined,
                    color: VColors.brand, size: 34),
              ),
              const SizedBox(height: 19),
              const Text('¿Dónde conseguir mi medicamento?',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: VColors.ink,
                      fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 11),
              const Text('Diseñamos la consulta de disponibilidad. '
                  'Todavía no hay conexiones oficiales de existencias '
                  'ni fechas de abastecimiento.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: VColors.muted,
                      fontSize: 13, height: 1.6)),
              const SizedBox(height: 22),
              Form(child: LayoutBuilder(builder: (context, constraints) {
                final search = TextField(
                  key: const Key('pharmacy_search'),
                  controller: query,
                  onChanged: (_) => setState(() => lastSearch = null),
                  onSubmitted: (_) => searchMedicine(),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Escribe un medicamento ficticio...',
                  ),
                );
                final action = VButton(
                  label: 'Consultar',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: query.text.trim().isEmpty ? null : searchMedicine,
                  full: constraints.maxWidth < 600,
                );
                if (constraints.maxWidth < 600) {
                  return Column(children: [
                    search,
                    const SizedBox(height: 12),
                    action,
                  ]);
                }
                return Row(children: [
                  Expanded(child: search),
                  const SizedBox(width: 12),
                  action,
                ]);
              })),
            ],
          )),
          if (lastSearch != null) ...[
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF6E6),
                border: Border.all(color: const Color(0xFFF4E6C6)),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, color: Color(0xFF886D45)),
                  const SizedBox(width: 13),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Aún no podemos verificar existencias de “$lastSearch”.',
                          style: const TextStyle(color: Color(0xFF886D45),
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 7),
                      const Text('Esta función necesita una fuente institucional '
                          'autorizada, fecha de actualización y validación de inventario.',
                          style: TextStyle(color: Color(0xFF886D45),
                              fontSize: 12, height: 1.5)),
                    ],
                  )),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          LayoutBuilder(builder: (context, constraints) {
            final cols = constraints.maxWidth >= 660 ? 3 : 1;
            final width = (constraints.maxWidth - (cols - 1) * 14) / cols;
            const steps = [
              ('01', 'Identificar medicamento'),
              ('02', 'Localizar establecimientos'),
              ('03', 'Verificar inventarios'),
            ];
            return Wrap(spacing: 14, runSpacing: 14,
              children: [
                for (final (index, title) in steps)
                  SizedBox(width: width, child: SurfaceCard(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(index, style: const TextStyle(color: VColors.brand,
                          fontWeight: FontWeight.w800)),
                      const SizedBox(height: 9),
                      Text(title, style: const TextStyle(color: VColors.ink,
                          fontWeight: FontWeight.w800, fontSize: 13)),
                      const SizedBox(height: 8),
                      const Text('Integración por desarrollar',
                          style: TextStyle(color: VColors.muted, fontSize: 11)),
                    ],
                  ))),
              ],
            );
          }),
          const SizedBox(height: 19),
          const SafetyNote(
            text: 'La proximidad de una farmacia no garantiza que disponga '
                'del medicamento. Nunca mostraremos existencias supuestas '
                'como datos reales.',
          ),
        ],
      );

  void searchMedicine() {
    final search = query.text.trim();
    if (search.isEmpty) return;
    setState(() => lastSearch = search);
    widget.onNotify('Consulta ilustrativa: todavía no hay inventarios conectados.');
  }
}
