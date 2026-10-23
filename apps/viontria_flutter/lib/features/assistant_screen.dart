import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../app/theme.dart';
import '../widgets/common.dart';
import '../widgets/vi_mascot.dart';

class _ChatMessage {
  const _ChatMessage(this.text, {this.mine = false, this.tag});
  final String text;
  final bool mine;
  final String? tag;
}

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({
    super.key,
    required this.onNotify,
    this.reducedMotion = false,
  });
  final ValueChanged<String> onNotify;
  final bool reducedMotion;

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final messages = <_ChatMessage>[
    const _ChatMessage('¡Hola! Soy Vi, tu acompañante virtual. Cuéntame qué '
        'ha dificultado tu tratamiento. Por ahora respondo con reglas '
        'demostrativas, sin IA clínica conectada.'),
  ];
  final TextEditingController input = TextEditingController();
  final ScrollController scroll = ScrollController();
  final stt.SpeechToText speech = stt.SpeechToText();
  bool listening = false;
  bool speechInitialized = false;

  static const quickPrompts = [
    'Olvidé una dosis',
    'Tengo miedo del tratamiento',
    'Me siento mareado',
    'Se me acabó el medicamento',
  ];

  @override
  void dispose() {
    speech.stop();
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  void send([String? preset]) {
    final value = (preset ?? input.text).trim();
    if (value.isEmpty) return;
    final result = classify(value);
    setState(() {
      messages.add(_ChatMessage(value, mine: true));
      messages.add(_ChatMessage(result.$2, tag: result.$1));
      input.clear();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scroll.hasClients) {
        scroll.animateTo(scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
      }
    });
  }

  (String, String) classify(String value) {
    final s = value.toLowerCase()
        .replaceAll(RegExp('[áàä]'), 'a')
        .replaceAll(RegExp('[éèë]'), 'e')
        .replaceAll(RegExp('[íìï]'), 'i')
        .replaceAll(RegExp('[óòö]'), 'o')
        .replaceAll(RegExp('[úùü]'), 'u');
    if (RegExp(r'pecho|asfix|desmay|convulsion|no puedo respirar').hasMatch(s)) {
      return ('Posible urgencia',
          'Si presentas síntomas graves, busca atención médica inmediata '
          'o contacta los servicios de emergencia. Este prototipo no '
          'puede evaluar una urgencia.');
    }
    if (RegExp(r'nause|mareo|maread|dolor|vomit|alerg|efecto|molest').hasMatch(s)) {
      return ('Molestias',
          'Siento que estés pasando por esto. Comunica tus síntomas a un '
          'profesional. No suspendas, dupliques ni ajustes una dosis por este chat.');
    }
    if (RegExp(r'no tengo|acab|farmacia|medicamento|dinero|costo|precio|comprar').hasMatch(s)) {
      return ('Acceso',
          'Entiendo lo difícil que puede ser conseguir un medicamento. '
          'Podemos registrar la barrera; los inventarios institucionales '
          'todavía no están conectados.');
    }
    if (RegExp(r'miedo|temor|duda|no entiendo|preocupa').hasMatch(s)) {
      return ('Dudas y temor',
          'Es válido tener inquietudes. Puedes prepararlas para conversarlas '
          'con tu profesional de salud. Las explicaciones médicas necesitan '
          'fuentes clínicas verificadas.');
    }
    if (RegExp(r'olvid|horario|ocupad|trabajo|tarde').hasMatch(s)) {
      return ('Rutina y olvido',
          'Gracias por contármelo. ¿Te ayudaría un aviso previo o '
          'relacionarlo con una actividad cotidiana? No cambies horarios '
          'prescritos sin validación profesional.');
    }
    return ('Acompañamiento',
        'Gracias por compartirlo. ¿Se relaciona con un olvido, dudas, '
        'molestias o dificultades para conseguir el medicamento? '
        'Esta respuesta es una simulación por palabras clave.');
  }

  Future<void> dictate() async {
    if (listening) {
      await speech.stop();
      if (mounted) setState(() => listening = false);
      return;
    }
    try {
      final available = speechInitialized || await speech.initialize(
        onStatus: (status) {
          if (mounted) setState(() => listening = status == 'listening');
        },
        onError: (_) => widget.onNotify('No fue posible reconocer la voz.'),
      );
      if (!available) {
        widget.onNotify('El reconocimiento de voz no está disponible o no fue autorizado.');
        return;
      }
      speechInitialized = true;
      await speech.listen(
        listenOptions: stt.SpeechListenOptions(localeId: 'es_EC'),
        onResult: (result) {
          if (mounted) setState(() => input.text = result.recognizedWords);
        },
      );
      if (mounted) setState(() => listening = true);
    } catch (_) {
      widget.onNotify('No fue posible activar el micrófono en este dispositivo.');
    }
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeading(
            eyebrow: 'Acompañamiento personalizado',
            title: 'Conversa con Vi',
            subtitle: 'Cuéntanos tus dudas con confianza.',
            trailing: VBadge('Simulación por reglas',
                icon: Icons.info_outline, shade: VBadgeShade.peach),
          ),
          LayoutBuilder(builder: (context, constraints) {
            final chat = _chat();
            if (constraints.maxWidth < 770) {
              return Column(children: [
                chat,
                const SizedBox(height: 15),
                _quickPrompts(),
              ]);
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 5, child: chat),
                const SizedBox(width: 20),
                Expanded(flex: 3, child: Column(children: [
                  _quickPrompts(),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(21),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F7F0),
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.medical_services_outlined,
                            color: VColors.brand, size: 26),
                        SizedBox(height: 9),
                        Text('Tu seguridad importa', style: TextStyle(
                            color: Color(0xFF2E625A),
                            fontWeight: FontWeight.w800)),
                        SizedBox(height: 6),
                        Text('Vi clasifica palabras clave. No diagnostica '
                            'ni prescribe. Ante síntomas graves, busca '
                            'asistencia sanitaria.',
                            style: TextStyle(color: Color(0xFF4A8075),
                                height: 1.6, fontSize: 12)),
                      ],
                    ),
                  ),
                ])),
              ],
            );
          }),
          const SizedBox(height: 17),
          const SafetyNote(text: 'Vi ofrece respuestas predefinidas y no '
              'evalúa síntomas ni modifica tratamientos. El dictado por '
              'voz utiliza el reconocimiento del dispositivo o navegador, '
              'que puede recurrir a servicios externos. No compartas '
              'información médica real en esta demostración.'),
        ],
      );

  Widget _chat() => SurfaceCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 21, vertical: 12),
              child: Row(children: [
                ViMascot(size: 61, reducedMotion: widget.reducedMotion),
                const SizedBox(width: 13),
                const Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Vi · Tu acompañante',
                        style: TextStyle(color: VColors.ink,
                            fontWeight: FontWeight.w800)),
                    SizedBox(height: 4),
                    Text('Demostración, sin IA clínica conectada',
                        style: TextStyle(color: VColors.muted, fontSize: 11)),
                  ],
                )),
                const CircleAvatar(radius: 5,
                    backgroundColor: Color(0xFF22C297)),
              ]),
            ),
            const Divider(height: 1, color: VColors.stroke),
            Container(
              color: const Color(0xFFF8FCFA),
              height: 370,
              child: ListView.builder(
                controller: scroll,
                padding: const EdgeInsets.all(19),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final item = messages[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 17),
                    child: Row(
                      mainAxisAlignment: item.mine
                          ? MainAxisAlignment.end
                          : MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (!item.mine) ...[
                          const CircleAvatar(
                            radius: 15,
                            backgroundColor: Color(0xFFDDF3EB),
                            child: Icon(Icons.monitor_heart,
                                color: VColors.brand, size: 17),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: item.mine ? VColors.brand : Colors.white,
                              border: Border.all(color: item.mine
                                  ? VColors.brand : VColors.stroke),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (item.tag != null) ...[
                                  Text(item.tag!.toUpperCase(), style: const TextStyle(
                                      color: VColors.brandDark, fontSize: 10,
                                      letterSpacing: .7,
                                      fontWeight: FontWeight.w800)),
                                  const SizedBox(height: 5),
                                ],
                                Text(item.text, style: TextStyle(
                                    fontSize: 12, height: 1.6,
                                    color: item.mine ? Colors.white
                                        : const Color(0xFF486667))),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const Divider(height: 1, color: VColors.stroke),
            Padding(
              padding: const EdgeInsets.all(13),
              child: Row(children: [
                IconButton(
                  tooltip: listening ? 'Detener dictado' : 'Dictado por voz',
                  onPressed: dictate,
                  icon: Icon(listening ? Icons.mic : Icons.mic_none,
                      color: listening ? VColors.brand : VColors.muted),
                ),
                Expanded(
                  child: TextField(
                    key: const Key('vi_input'),
                    controller: input,
                    minLines: 1,
                    maxLines: 3,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => send(),
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'Cuéntame qué sucede...',
                    ),
                  ),
                ),
                const SizedBox(width: 9),
                IconButton.filled(
                  key: const Key('vi_send'),
                  tooltip: 'Enviar',
                  onPressed: input.text.trim().isEmpty ? null : () => send(),
                  icon: const Icon(Icons.send_rounded, size: 19),
                ),
              ]),
            ),
          ],
        ),
      );

  Widget _quickPrompts() => SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Kicker('Para comenzar'),
            const SizedBox(height: 7),
            const Text('¿Qué te preocupa?', style: TextStyle(
                color: VColors.ink, fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 7),
            const Text('Elige una opción o escribe un mensaje.',
                style: TextStyle(color: VColors.muted, fontSize: 12)),
            const SizedBox(height: 14),
            for (final prompt in quickPrompts)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: OutlinedButton(
                  onPressed: () => send(prompt),
                  style: OutlinedButton.styleFrom(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.all(13),
                    side: const BorderSide(color: VColors.stroke),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Row(children: [
                    Expanded(child: Text(prompt, style: const TextStyle(
                        color: Color(0xFF597772), fontSize: 12))),
                    const Icon(Icons.chevron_right,
                        color: VColors.muted, size: 16),
                  ]),
                ),
              ),
          ],
        ),
      );
}
