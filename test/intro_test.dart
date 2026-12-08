import 'dart:math';

import 'package:agenda/features/agenda/data/sample_agenda_repository.dart';
import 'package:agenda/features/agenda/presentation/agenda_provider.dart';
import 'package:agenda/features/intro/domain/stoic_quotes.dart';
import 'package:agenda/features/intro/presentation/intro_splash.dart';
import 'package:agenda/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

final _now = DateTime(2026, 12, 8, 10, 15);

/// Abre o app com a abertura ligada e o sorteio fixo; devolve a frase que
/// vai aparecer.
Future<StoicQuote> _openApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        todayProvider.overrideWithValue(_now),
        agendaRepositoryProvider.overrideWithValue(
          SampleAgendaRepository(today: _now),
        ),
        introRandomProvider.overrideWithValue(Random(7)),
      ],
      child: const AgendaApp(),
    ),
  );
  await tester.pump();
  return pickQuotes(1, Random(7)).single;
}

final _intro = find.byKey(const ValueKey('intro'));
final _pular = find.byKey(const ValueKey('intro-pular'));

/// Toca em Pular e espera a saída (menos de 1,5 s).
Future<void> _skip(WidgetTester tester) async {
  await tester.tap(_pular);
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  group('banco de frases', () {
    test('pelo menos 50 frases, sem repetir, todas com autor e obra', () {
      expect(stoicQuotes.length, greaterThanOrEqualTo(50));
      expect(
        stoicQuotes.map((q) => q.text).toSet(),
        hasLength(stoicQuotes.length),
      );
      for (final q in stoicQuotes) {
        expect(q.text.trim(), isNotEmpty);
        expect(q.author.trim(), isNotEmpty);
        expect(q.source.trim(), isNotEmpty, reason: q.text);
      }
    });

    test('sorteio: uma frase por abertura, que muda de uma para outra', () {
      expect(pickQuotes(1, Random(1)), hasLength(1));
      final seen = {
        for (var seed = 0; seed < 30; seed++)
          pickQuotes(1, Random(seed)).single.text,
      };
      expect(seen.length, greaterThan(10));
    });
  });

  group('abertura', () {
    testWidgets('uma frase fixa, e a abertura não sai sozinha', (tester) async {
      final quote = await _openApp(tester);

      expect(_intro, findsOneWidget);
      expect(find.text(quote.text), findsOneWidget);
      expect(find.text('— ${quote.author}'), findsOneWidget);
      expect(find.text(quote.source), findsOneWidget);
      expect(_pular, findsOneWidget);

      // Um minuto depois: a mesma frase, ainda na abertura.
      await _wait(tester, 60);
      expect(_intro, findsOneWidget);
      expect(find.text(quote.text), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Text &&
              stoicQuotes.any((q) => q.text == w.data && q != quote),
        ),
        findsNothing,
      );
    });

    testWidgets('Pular entra na agenda na hora', (tester) async {
      await _openApp(tester);
      await tester.pump(const Duration(seconds: 3));

      await _skip(tester);

      expect(_intro, findsNothing);
      expect(find.text('Adicionar compromisso'), findsOneWidget);
      expect(find.text('Reunião de exemplo'), findsOneWidget);
    });

    testWidgets('a agenda não recebe toques durante a abertura', (
      tester,
    ) async {
      await _openApp(tester);

      await tester.tap(find.text('Adicionar compromisso'), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 500));
      await _skip(tester);

      expect(find.text('Novo compromisso'), findsNothing);
    });

    testWidgets('a frase mais longa cabe no celular deitado', (tester) async {
      final longest = stoicQuotes.reduce(
        (a, b) => a.text.length >= b.text.length ? a : b,
      );
      tester.view.physicalSize = const Size(2340, 1080);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: IntroSplash(quote: longest, onDone: () {}),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text(longest.text), findsOneWidget);
    });
  });
}

/// Passa [seconds] segundos, um quadro por segundo (como na tela).
Future<void> _wait(WidgetTester tester, int seconds) async {
  for (var i = 0; i < seconds; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
}
