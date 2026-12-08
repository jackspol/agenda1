import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/stoic_quotes.dart';

/// Mostrar a abertura ao abrir o app (desligada nos testes das outras
/// telas).
final showIntroProvider = Provider<bool>((ref) => true);

/// Sorteio das frases (trocável nos testes).
final introRandomProvider = Provider<Random>((ref) => Random());

/// Mostra a [IntroSplash] por cima de [child] ao abrir o app. A agenda já
/// vai carregando (e lendo a planilha) enquanto a abertura fica na tela.
class IntroGate extends ConsumerStatefulWidget {
  const IntroGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<IntroGate> createState() => _IntroGateState();
}

class _IntroGateState extends ConsumerState<IntroGate> {
  late bool _done = !ref.read(showIntroProvider);

  /// Uma frase sorteada por abertura.
  late final _quote = pickQuotes(1, ref.read(introRandomProvider)).single;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (!_done) ...[
          // Segura os toques: a agenda embaixo não reage durante a abertura.
          const Positioned.fill(child: AbsorbPointer()),
          Positioned.fill(
            child: IntroSplash(
              quote: _quote,
              onDone: () => setState(() => _done = true),
            ),
          ),
        ],
      ],
    );
  }
}

/// Abertura: uma frase de um pensador estoico, fixa na tela. Não sai
/// sozinha: o botão Pular leva para a agenda.
class IntroSplash extends StatefulWidget {
  const IntroSplash({super.key, required this.quote, required this.onDone});

  final StoicQuote quote;
  final VoidCallback onDone;

  /// A saída (some) ao tocar em Pular.
  static const exitDuration = Duration(milliseconds: 400);

  @override
  State<IntroSplash> createState() => _IntroSplashState();
}

class _IntroSplashState extends State<IntroSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _exit =
      AnimationController(vsync: this, duration: IntroSplash.exitDuration)
        ..addStatusListener((s) {
          if (s == AnimationStatus.completed) widget.onDone();
        });

  void _skip() {
    if (!_exit.isAnimating && !_exit.isCompleted) _exit.forward();
  }

  @override
  void dispose() {
    _exit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF00796B),
      brightness: Brightness.dark,
    );
    return FadeTransition(
      opacity: ReverseAnimation(_exit),
      child: Material(
        key: const ValueKey('intro'),
        color: scheme.surface,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 24, 28, 12),
                child: Column(
                  children: [
                    Text(
                      'Agenda',
                      style: TextStyle(
                        color: scheme.primary,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                    Expanded(child: _QuoteView(widget.quote, scheme)),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: const ValueKey('intro-pular'),
                        onPressed: _skip,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(56),
                          backgroundColor: scheme.primary,
                          foregroundColor: scheme.onPrimary,
                          textStyle: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        icon: const Icon(Icons.skip_next),
                        label: const Text('Pular'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuoteView extends StatelessWidget {
  const _QuoteView(this.quote, this.scheme);

  final StoicQuote quote;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    // Letra menor quando sobra pouca altura (celular deitado), para a
    // frase mais longa caber sem cortar.
    return LayoutBuilder(
      builder: (context, c) {
        final size = (c.maxHeight / 20).clamp(15.0, 24.0);
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.format_quote, size: size * 2, color: scheme.primary),
            SizedBox(height: size * 0.6),
            Text(
              quote.text,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: scheme.onSurface,
                fontSize: size,
                height: 1.35,
                fontStyle: FontStyle.italic,
              ),
            ),
            SizedBox(height: size),
            Text(
              '— ${quote.author}',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: scheme.primary,
                fontSize: size * 0.75,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (quote.source.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                quote.source,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: scheme.onSurfaceVariant,
                  fontSize: size * 0.55,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
