import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../widgets/common.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  bool simulatedConsent = false;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeading(
            eyebrow: 'Acompañamiento compartido',
            title: 'Mi red de apoyo',
            subtitle: 'Tú decides quién podrá acompañarte.',
            trailing: VBadge('Control del paciente',
                icon: Icons.verified_user_outlined),
          ),
          Container(
            padding: const EdgeInsets.all(29),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [
                Color(0xFFE9F7F1), Color(0xFFF3FBF5),
              ]),
              borderRadius: BorderRadius.circular(19),
            ),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(19),
                decoration: BoxDecoration(
                  color: const Color(0xFFCCECE0),
                  borderRadius: BorderRadius.circular(19),
                ),
                child: const Icon(Icons.people_outline,
                    color: VColors.brand, size: 39),
              ),
              const SizedBox(width: 22),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Sentirse acompañado también importa.',
                        style: TextStyle(color: VColors.ink,
                            fontSize: 19, fontWeight: FontWeight.w800)),
                    SizedBox(height: 9),
                    Text('VIONTRIA contempla que puedas autorizar a '
                        'personas de confianza para recibir información '
                        'seleccionada sobre tu seguimiento.',
                        style: TextStyle(color: Color(0xFF7B9890),
                            fontSize: 12, height: 1.7)),
                  ],
                ),
              ),
            ]),
          ),
          const SizedBox(height: 20),
          SurfaceCard(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Kicker('Consentimiento'),
              const SizedBox(height: 6),
              Row(children: [
                Expanded(child: Text('Autorizaciones del paciente',
                    style: Theme.of(context).textTheme.titleLarge)),
                const VBadge('Modo demostración', shade: VBadgeShade.gray),
              ]),
              const SizedBox(height: 24),
              SwitchListTile.adaptive(
                key: const Key('demo_consent'),
                contentPadding: EdgeInsets.zero,
                activeThumbColor: VColors.brand,
                secondary: const CircleAvatar(
                  radius: 23,
                  backgroundColor: VColors.mint,
                  child: Icon(Icons.supervised_user_circle_outlined,
                      color: VColors.brand),
                ),
                title: const Text('Simular autorización a un familiar',
                    style: TextStyle(color: VColors.ink,
                        fontSize: 13, fontWeight: FontWeight.w800)),
                subtitle: const Text('Esta opción no comparte información '
                    'ni envía una invitación real.',
                    style: TextStyle(color: VColors.muted,
                        fontSize: 12, height: 1.5)),
                value: simulatedConsent,
                onChanged: (value) => setState(() => simulatedConsent = value),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3FAF6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(children: [
                  const Icon(Icons.verified_user_outlined,
                      color: VColors.brandDark, size: 20),
                  const SizedBox(width: 10),
                  Expanded(child: Text(simulatedConsent
                      ? 'Autorización simulada activa; se puede desactivar.'
                      : 'No hay familiares autorizados en esta demostración.',
                      style: const TextStyle(color: VColors.brandDark,
                          fontSize: 12))),
                ]),
              ),
            ],
          )),
          const SizedBox(height: 20),
          LayoutBuilder(builder: (context, constraints) {
            final wide = constraints.maxWidth >= 650;
            final first = _infoCard(Icons.volunteer_activism_outlined,
                'Alertas tempranas',
                'La futura detección de patrones permitirá ofrecer '
                'acompañamiento y alertas conforme a reglas verificadas.',
                'Integración pendiente', VBadgeShade.peach);
            final second = _infoCard(Icons.verified_user_outlined,
                'Privacidad primero',
                'El paciente deberá controlar qué datos comparte, '
                'con quién y cómo revocar los permisos.',
                'Requisito esencial', VBadgeShade.mint);
            if (wide) {
              return Row(children: [
                Expanded(child: first),
                const SizedBox(width: 20),
                Expanded(child: second),
              ]);
            }
            return Column(children: [
              first,
              const SizedBox(height: 15),
              second,
            ]);
          }),
          const SizedBox(height: 17),
          const SafetyNote(text: 'El acceso familiar real requerirá '
              'autenticación, consentimiento informado y revocable, '
              'así como controles de acceso implementados en el servidor.'),
        ],
      );

  Widget _infoCard(IconData icon, String heading, String description,
      String badge, VBadgeShade shade) => SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: VColors.brand, size: 27),
            const SizedBox(height: 13),
            Text(heading, style: const TextStyle(color: VColors.ink,
                fontWeight: FontWeight.w800, fontSize: 17)),
            const SizedBox(height: 11),
            Text(description, style: const TextStyle(color: VColors.muted,
                fontSize: 12, height: 1.6)),
            const SizedBox(height: 15),
            VBadge(badge, shade: shade),
          ],
        ),
      );
}
