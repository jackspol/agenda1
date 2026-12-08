import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../logging/app_logger.dart';

/// Ditado por voz (reconhecimento do próprio Android). Trocado nos testes.
abstract interface class IVoiceInput {
  /// Começa a ouvir. [onText] recebe o texto até agora (e se já é o final);
  /// [onDone] avisa quando parou de ouvir. Falso se o celular não tem
  /// reconhecimento de voz ou o microfone foi negado.
  Future<bool> start({
    required void Function(String text, bool isFinal) onText,
    required VoidCallback onDone,
  });

  Future<void> stop();
}

final voiceInputProvider = Provider<IVoiceInput>((ref) => DeviceVoiceInput());

class DeviceVoiceInput implements IVoiceInput {
  final _speech = SpeechToText();
  VoidCallback? _onDone;

  @override
  Future<bool> start({
    required void Function(String text, bool isFinal) onText,
    required VoidCallback onDone,
  }) async {
    _onDone = onDone;
    try {
      final ok = await _speech.initialize(
        onError: (e) {
          AppLogger.info('voz: erro ${e.errorMsg}');
          _finish();
        },
        onStatus: (s) {
          if (s == SpeechToText.doneStatus ||
              s == SpeechToText.notListeningStatus) {
            _finish();
          }
        },
      );
      if (!ok) return false;
      await _speech.listen(
        onResult: (r) => onText(r.recognizedWords, r.finalResult),
        listenOptions: SpeechListenOptions(
          localeId: 'pt_BR',
          listenMode: ListenMode.dictation,
          partialResults: true,
          autoPunctuation: true,
          // Dá tempo de pensar entre uma frase e outra.
          pauseFor: const Duration(seconds: 5),
          listenFor: const Duration(minutes: 1),
        ),
      );
      return true;
    } catch (e, st) {
      AppLogger.error('voz', e, st);
      return false;
    }
  }

  void _finish() {
    final done = _onDone;
    _onDone = null;
    done?.call();
  }

  @override
  Future<void> stop() => _speech.stop();
}

/// Botão de microfone para um campo de texto: o que for falado entra no
/// fim do texto, sem apagar o que já estava. Tocar de novo para.
class VoiceButton extends ConsumerStatefulWidget {
  const VoiceButton({super.key, required this.controller, this.onChanged});

  final TextEditingController controller;
  final VoidCallback? onChanged;

  @override
  ConsumerState<VoiceButton> createState() => _VoiceButtonState();
}

class _VoiceButtonState extends ConsumerState<VoiceButton> {
  bool _listening = false;

  /// O texto do campo antes de começar a falar.
  String _before = '';

  Future<void> _toggle() async {
    final voice = ref.read(voiceInputProvider);
    if (_listening) {
      await voice.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    _before = widget.controller.text.trimRight();
    setState(() => _listening = true);
    final ok = await voice.start(
      onText: (text, _) {
        if (!mounted || text.trim().isEmpty) return;
        final sep = _before.isEmpty ? '' : (_before.endsWith('.') ? ' ' : '. ');
        final spoken = text.trim();
        final value =
            '$_before$sep${spoken[0].toUpperCase()}${spoken.substring(1)}';
        widget.controller.value = TextEditingValue(
          text: value,
          selection: TextSelection.collapsed(offset: value.length),
        );
        widget.onChanged?.call();
      },
      onDone: () {
        if (mounted) setState(() => _listening = false);
      },
    );
    if (!ok && mounted) {
      setState(() => _listening = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Não deu para usar o microfone. Confira a permissão do app.',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    if (_listening) ref.read(voiceInputProvider).stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: _listening ? 'Parar de ouvir' : 'Falar',
      onPressed: _toggle,
      style: _listening
          ? IconButton.styleFrom(
              backgroundColor: scheme.errorContainer,
              foregroundColor: scheme.onErrorContainer,
            )
          : null,
      icon: Icon(_listening ? Icons.stop : Icons.mic_none),
    );
  }
}
